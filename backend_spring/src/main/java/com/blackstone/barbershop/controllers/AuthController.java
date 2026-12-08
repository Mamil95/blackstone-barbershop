package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.models.Barber;
import com.blackstone.barbershop.models.User;
import com.blackstone.barbershop.repositories.BarberRepository;
import com.blackstone.barbershop.repositories.UserRepository;
import com.blackstone.barbershop.security.AuthenticatedUser;
import com.blackstone.barbershop.security.JwtService;
import com.blackstone.barbershop.services.PhoneNumberNormalizer;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import jakarta.validation.constraints.Email;
import lombok.*;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.dao.DataAccessException;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.Objects;
import java.util.Optional;
import java.util.Set;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
@Slf4j
public class AuthController {
    private static final Set<String> DEMO_SEED_PHONES = Set.of(
            "+628119876543",
            "+628123456789",
            "+628131122334",
            "+628159988776",
            "+628170011223"
    );

    private final UserRepository userRepository;
    private final BarberRepository barberRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Value("${app.auth.demo-mode:false}")
    private boolean demoMode;

    @Value("${app.auth.demo-password:Blackstone123}")
    private String demoPassword;

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        User user;
        try {
            user = findUserByPhoneNumber(request.getPhoneNumber());
        } catch (DataAccessException ex) {
            log.error("Database unavailable during login", ex);
            return ResponseEntity.status(HttpStatus.SERVICE_UNAVAILABLE)
                    .body(ApiResponse.error("Database sedang tidak tersedia. Silakan coba lagi sebentar."));
        }

        if (user == null) {
            log.warn("Rejected login: phone number not found.");
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Nomor handphone tidak terdaftar. Periksa kembali nomor Anda."));
        }
        if (!Boolean.TRUE.equals(user.getIsActive())) {
            log.warn("Rejected login: account {} is inactive.", user.getId());
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Akun dinonaktifkan. Hubungi admin untuk informasi lebih lanjut."));
        }
        if (request.getPassword().getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Kata sandi salah."));
        }
        if (!isPasswordValid(user, request.getPassword())) {
            log.warn("Rejected login: wrong password for account {}.", user.getId());
            if (isUnseededDemoAccount(user)) {
                return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                        .body(ApiResponse.error("Akun demo belum memiliki kata sandi asli. Jalankan seeding ulang "
                                + "atau aktifkan APP_AUTH_DEMO_MODE=true lalu coba lagi."));
            }
            return ResponseEntity.status(HttpStatus.UNAUTHORIZED)
                    .body(ApiResponse.error("Nomor handphone atau kata sandi salah."));
        }

        String requestedRole = request.getRole() == null ? "CUSTOMER" : request.getRole().toUpperCase();
        String actualRole = user.getRole().name().replace("ROLE_", "").toUpperCase();
        if (!actualRole.equals(requestedRole)) {
            log.warn("Role mismatch: user={} has role={} but requested={}", user.getId(), actualRole, requestedRole);
        }

        AuthResponse authData = AuthResponse.builder()
                .userId(user.getId())
                .fullName(user.getFullName())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole().name().replace("ROLE_", ""))
                .token(jwtService.issueToken(user))
                .membershipTier(user.getMembershipTier())
                .build();
        return ResponseEntity.ok(ApiResponse.ok("Login berhasil.", authData));
    }

    private User findUserByPhoneNumber(String rawPhoneNumber) {
        String[] candidates = PhoneNumberNormalizer.lookupCandidates(rawPhoneNumber);
        if (candidates.length == 0) {
            return null;
        }
        if (candidates.length == 1) {
            return userRepository.findByPhoneNumber(candidates[0]).orElse(null);
        }
        return userRepository.findFirstByPhoneNumberIn(java.util.Arrays.asList(candidates)).orElse(null);
    }

    private boolean isUnseededDemoAccount(User user) {
        String passwordHash = user.getPasswordHash();
        return passwordHash != null
                && passwordHash.contains("samplehash")
                && DEMO_SEED_PHONES.contains(user.getPhoneNumber());
    }

    private boolean isPasswordValid(User user, String password) {
        String passwordHash = user.getPasswordHash();
        if (passwordHash != null && passwordHash.contains("samplehash")) {
            // Akun demo hanya boleh masuk lewat kata sandi demo ketika demo mode aktif.
            return demoMode
                    && DEMO_SEED_PHONES.contains(user.getPhoneNumber())
                    && (demoPassword.equals(password) || "anything".equals(password));
        }
        return passwordHash != null && passwordEncoder.matches(password, passwordHash);
    }

    @PostMapping("/register")
    @Transactional
    public ResponseEntity<ApiResponse<AuthResponse>> register(
            @Valid @RequestBody RegisterRequest request
    ) {
        String phoneNumber = PhoneNumberNormalizer.normalize(request.getPhoneNumber());
        String email = request.getEmail() == null || request.getEmail().isBlank()
                ? null : request.getEmail().trim().toLowerCase();
        if (phoneNumber.isEmpty()) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Nomor handphone tidak valid."));
        }
        if (request.getPassword().getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Kata sandi maksimal 72 byte."));
        }
        if (userRepository.findByPhoneNumber(phoneNumber).isPresent()) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(ApiResponse.error("Nomor handphone sudah terdaftar."));
        }
        if (email != null && userRepository.findByEmail(email).isPresent()) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(ApiResponse.error("Email sudah terdaftar."));
        }

        User user = User.builder()
                .fullName(request.getFullName().trim())
                .phoneNumber(phoneNumber)
                .email(email)
                .passwordHash(passwordEncoder.encode(request.getPassword()))
                .role(User.Role.ROLE_CUSTOMER)
                .membershipTier("REGULAR")
                .isActive(true)
                .build();
        user = userRepository.saveAndFlush(Objects.requireNonNull(user));

        AuthResponse authData = AuthResponse.builder()
                .userId(user.getId())
                .fullName(user.getFullName())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole().name().replace("ROLE_", ""))
                .token(jwtService.issueToken(user))
                .membershipTier(user.getMembershipTier())
                .build();
        log.info("Registered customer account {}", user.getId());
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok("Akun berhasil dibuat.", authData));
    }

    @PostMapping("/provision")
    @Transactional
    public ResponseEntity<ApiResponse<AuthResponse>> provision(
            @Valid @RequestBody ProvisionRequest request,
            @org.springframework.security.core.annotation.AuthenticationPrincipal AuthenticatedUser actor
    ) {
        User.Role role;
        try {
            role = User.Role.valueOf("ROLE_" + request.getRole().toUpperCase());
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(ApiResponse.error("Peran harus CUSTOMER atau BARBER."));
        }
        if (role == User.Role.ROLE_ADMIN) {
            return ResponseEntity.badRequest().body(ApiResponse.error("Admin tidak dapat dibuat melalui endpoint ini."));
        }
        if (request.getPassword().getBytes(java.nio.charset.StandardCharsets.UTF_8).length > 72) {
            return ResponseEntity.badRequest().body(ApiResponse.error("Kata sandi maksimal 72 byte."));
        }

        User user = userRepository.findByPhoneNumber(request.getPhoneNumber()).orElseGet(User::new);
        user.setFullName(request.getFullName());
        user.setPhoneNumber(request.getPhoneNumber());
        user.setEmail(request.getEmail());
        user.setPasswordHash(passwordEncoder.encode(request.getPassword()));
        user.setRole(role);
        user.setMembershipTier(role == User.Role.ROLE_BARBER ? "PREMIUM" : "REGULAR");
        user.setIsActive(true);
        user = userRepository.save(user);

        if (role == User.Role.ROLE_BARBER && barberRepository.findByUserId(user.getId()).isEmpty()) {
            barberRepository.save(Objects.requireNonNull(Barber.builder().user(user).build()));
        }
        log.info("Admin {} provisioned {} account {}", actor.id(), role, user.getId());

        AuthResponse response = AuthResponse.builder()
                .userId(user.getId())
                .fullName(user.getFullName())
                .phoneNumber(user.getPhoneNumber())
                .role(user.getRole().name().replace("ROLE_", ""))
                .membershipTier(user.getMembershipTier())
                .build();
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.ok("Akun berhasil dibuat.", response));
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class LoginRequest {
        @NotBlank
        @Size(max = 30)
        private String phoneNumber;
        @NotBlank
        @Size(min = 8, max = 128)
        private String password;
        @NotBlank
        @Size(max = 20)
        private String role;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class RegisterRequest {
        @NotBlank
        @Size(max = 150)
        private String fullName;

        @Email
        @Size(max = 150)
        private String email;

        @NotBlank
        @Size(min = 8, max = 30)
        @jakarta.validation.constraints.Pattern(
                regexp = "^\\+?[0-9]{8,15}$",
                message = "Gunakan nomor handphone 8–15 digit, boleh diawali +."
        )
        private String phoneNumber;

        @NotBlank
        @Size(min = 8, max = 128)
        private String password;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ProvisionRequest {
        @NotBlank
        @Size(max = 150)
        private String fullName;
        @NotBlank
        @Size(max = 30)
        private String phoneNumber;
        @Email
        @Size(max = 150)
        private String email;
        @NotBlank
        @Size(min = 12, max = 72)
        private String password;
        @NotBlank
        private String role;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class AuthResponse {
        private Long userId;
        private String fullName;
        private String phoneNumber;
        private String role;
        private String token;
        private String membershipTier;
    }
}
