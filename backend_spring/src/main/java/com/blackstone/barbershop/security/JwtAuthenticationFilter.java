package com.blackstone.barbershop.security;

import com.blackstone.barbershop.repositories.UserRepository;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.lang.NonNull;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

@Component
@RequiredArgsConstructor
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    private static final long AUTH_CACHE_TTL_MS = 30_000L;
    private static final int MAX_AUTH_CACHE_SIZE = 10_000;

    private record CachedAuthState(boolean active, String role, long expiresAtMs) {}

    private final JwtService jwtService;
    private final UserRepository userRepository;
    private final ConcurrentHashMap<Long, CachedAuthState> authCache = new ConcurrentHashMap<>();

    public void evictUserCache(Long userId) {
        if (userId != null) {
            authCache.remove(userId);
        }
    }

    @Override
    protected void doFilterInternal(
            @NonNull HttpServletRequest request,
            @NonNull HttpServletResponse response,
            @NonNull FilterChain filterChain
    ) throws ServletException, IOException {
        String authorization = request.getHeader("Authorization");
        if (authorization != null && authorization.startsWith("Bearer ")) {
            jwtService.verifyToken(authorization.substring(7))
                    .flatMap(this::resolveActivePrincipal)
                    .ifPresent(principal -> {
                        var authentication = new UsernamePasswordAuthenticationToken(
                                principal,
                                null,
                                List.of(new SimpleGrantedAuthority(principal.role()))
                        );
                        SecurityContextHolder.getContext().setAuthentication(authentication);
                    });
        }
        filterChain.doFilter(request, response);
    }

    private Optional<AuthenticatedUser> resolveActivePrincipal(AuthenticatedUser tokenUser) {
        long now = System.currentTimeMillis();
        CachedAuthState cached = authCache.get(tokenUser.id());
        if (cached != null && cached.expiresAtMs() > now) {
            if (cached.active() && cached.role().equals(tokenUser.role())) {
                return Optional.of(tokenUser);
            }
            return Optional.empty();
        }

        return userRepository.findById(Objects.requireNonNull(tokenUser.id()))
                .map(user -> {
                    boolean active = Boolean.TRUE.equals(user.getIsActive());
                    String role = user.getRole().name();
                    if (authCache.size() >= MAX_AUTH_CACHE_SIZE) {
                        authCache.clear();
                    }
                    authCache.put(user.getId(), new CachedAuthState(active, role, now + AUTH_CACHE_TTL_MS));
                    return (active && role.equals(tokenUser.role())) ? tokenUser : null;
                });
    }
}
