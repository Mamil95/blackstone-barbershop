package com.blackstone.barbershop.security;

import com.fasterxml.jackson.core.JsonProcessingException;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.blackstone.barbershop.models.User;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.time.Instant;
import java.util.Base64;
import java.util.Map;
import java.util.Optional;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class JwtService {
    private static final String ALGORITHM = "HmacSHA256";
    private static final long TOKEN_LIFETIME_SECONDS = 60 * 60 * 12;
    private static final Set<String> VALID_ROLES = Set.of("ROLE_CUSTOMER", "ROLE_BARBER", "ROLE_ADMIN");

    private final ObjectMapper objectMapper;

    @Value("${app.jwt.secret:}")
    private String secret;

    private SecretKeySpec signingKey;
    private ThreadLocal<Mac> threadLocalMac;

    @PostConstruct
    void validateConfiguration() {
        if (secret == null || secret.getBytes(StandardCharsets.UTF_8).length < 32) {
            throw new IllegalStateException("JWT_SECRET must contain at least 32 characters.");
        }
        signingKey = new SecretKeySpec(secret.getBytes(StandardCharsets.UTF_8), ALGORITHM);
        threadLocalMac = ThreadLocal.withInitial(() -> {
            try {
                Mac mac = Mac.getInstance(ALGORITHM);
                mac.init(signingKey);
                return mac;
            } catch (java.security.GeneralSecurityException ex) {
                throw new IllegalStateException("Unable to initialize HmacSHA256.", ex);
            }
        });
    }

    public String issueToken(User user) {
        try {
            String header = encode(objectMapper.writeValueAsBytes(Map.of("alg", "HS256", "typ", "JWT")));
            String payload = encode(objectMapper.writeValueAsBytes(Map.of(
                    "sub", user.getId().toString(),
                    "role", user.getRole().name(),
                    "exp", Instant.now().getEpochSecond() + TOKEN_LIFETIME_SECONDS
            )));
            String unsignedToken = header + "." + payload;
            return unsignedToken + "." + Base64.getUrlEncoder().withoutPadding()
                    .encodeToString(sign(unsignedToken));
        } catch (JsonProcessingException ex) {
            throw new IllegalStateException("Unable to create access token.", ex);
        }
    }

    public Optional<AuthenticatedUser> verifyToken(String token) {
        String[] parts = token.split("\\.", -1);
        if (parts.length != 3) {
            return Optional.empty();
        }

        try {
            byte[] headerBytes = Base64.getUrlDecoder().decode(parts[0]);
            Map<?, ?> header = objectMapper.readValue(headerBytes, Map.class);
            if (!"HS256".equals(header.get("alg"))) {
                return Optional.empty();
            }

            String unsignedToken = parts[0] + "." + parts[1];
            byte[] providedSignature = Base64.getUrlDecoder().decode(parts[2]);
            if (!MessageDigest.isEqual(sign(unsignedToken), providedSignature)) {
                return Optional.empty();
            }

            byte[] payloadBytes = Base64.getUrlDecoder().decode(parts[1]);
            Map<?, ?> payload = objectMapper.readValue(payloadBytes, Map.class);
            long expiresAt = ((Number) payload.get("exp")).longValue();
            if (expiresAt <= Instant.now().getEpochSecond()) {
                return Optional.empty();
            }

            Long userId = Long.valueOf((String) payload.get("sub"));
            String role = (String) payload.get("role");
            if (role == null || !VALID_ROLES.contains(role)) {
                return Optional.empty();
            }
            return Optional.of(new AuthenticatedUser(userId, role));
        } catch (IllegalArgumentException | IOException | ClassCastException ex) {
            return Optional.empty();
        }
    }

    private byte[] sign(String value) {
        return threadLocalMac.get().doFinal(value.getBytes(StandardCharsets.US_ASCII));
    }

    private String encode(byte[] value) {
        return Base64.getUrlEncoder().withoutPadding().encodeToString(value);
    }
}
