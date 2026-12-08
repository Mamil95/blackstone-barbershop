package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.models.Barber;
import com.blackstone.barbershop.models.User;
import com.blackstone.barbershop.repositories.BarberRepository;
import com.blackstone.barbershop.repositories.UserRepository;
import com.blackstone.barbershop.security.AuthenticatedUser;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Objects;

@RestController
@RequestMapping("/api/barbers/me/profile")
@RequiredArgsConstructor
public class BarberProfileController {
    private final BarberRepository barberRepository;
    private final UserRepository userRepository;

    @GetMapping
    @Transactional(readOnly = true)
    public ResponseEntity<ApiResponse<ProfileResponse>> getProfile(
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        Barber barber = findCurrentBarber(principal);
        return ResponseEntity.ok(ApiResponse.ok("Profil barber ditemukan.", toResponse(barber)));
    }

    @PatchMapping
    @Transactional
    public ResponseEntity<ApiResponse<ProfileResponse>> updateProfile(
            @Valid @RequestBody UpdateProfileRequest request,
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        Barber barber = findCurrentBarber(principal);
        User user = barber.getUser();
        String fullName = trimToNull(request.getFullName());
        String email = trimToNull(request.getEmail());
        String phoneNumber = trimToNull(request.getPhoneNumber());
        String title = trimToNull(request.getTitle());

        if (fullName != null) user.setFullName(fullName);
        if (email != null || request.getEmail() != null) {
            if (email != null && userRepository.findByEmail(email)
                    .filter(existing -> !existing.getId().equals(user.getId())).isPresent()) {
                return ResponseEntity.status(HttpStatus.CONFLICT)
                        .body(ApiResponse.error("Email sudah digunakan akun lain."));
            }
            user.setEmail(email);
        }
        if (phoneNumber != null && !phoneNumber.equals(user.getPhoneNumber())
                && userRepository.findByPhoneNumber(phoneNumber).isPresent()) {
            return ResponseEntity.status(HttpStatus.CONFLICT)
                    .body(ApiResponse.error("Nomor handphone sudah digunakan akun lain."));
        }
        if (phoneNumber != null) user.setPhoneNumber(phoneNumber);
        if (title != null) barber.setTitle(title);
        if (request.getExperienceYears() != null) {
            barber.setExperienceYears(request.getExperienceYears());
        }
        if (request.getHomeServiceReady() != null) {
            barber.setIsHomeServiceReady(request.getHomeServiceReady());
        }

        userRepository.save(Objects.requireNonNull(user));
        Barber saved = barberRepository.save(Objects.requireNonNull(barber));
        return ResponseEntity.ok(ApiResponse.ok("Profil barber berhasil diperbarui.", toResponse(saved)));
    }

    private Barber findCurrentBarber(AuthenticatedUser principal) {
        if (principal == null || !"ROLE_BARBER".equals(principal.role())) {
            throw new AccessDeniedException("Profil ini hanya tersedia untuk akun barber.");
        }
        return barberRepository.findByUserId(Objects.requireNonNull(principal.id()))
                .orElseThrow(() -> new IllegalArgumentException("Profil barber tidak ditemukan."));
    }

    private ProfileResponse toResponse(Barber barber) {
        User user = barber.getUser();
        return ProfileResponse.builder()
                .userId(user.getId())
                .barberId(barber.getId())
                .fullName(user.getFullName())
                .email(user.getEmail())
                .phoneNumber(user.getPhoneNumber())
                .title(barber.getTitle())
                .experienceYears(barber.getExperienceYears())
                .rating(barber.getRating())
                .totalReviews(barber.getTotalReviews())
                .totalJobsCompleted(barber.getTotalJobsCompleted())
                .isOnline(barber.getIsOnline())
                .homeServiceReady(barber.getIsHomeServiceReady())
                .build();
    }

    private String trimToNull(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    @Data
    @NoArgsConstructor
    @AllArgsConstructor
    public static class UpdateProfileRequest {
        @Size(max = 150)
        private String fullName;

        @Email
        @Size(max = 150)
        private String email;

        @Pattern(regexp = "^\\+?[0-9]{8,15}$")
        private String phoneNumber;

        @Size(max = 100)
        private String title;

        @Min(0)
        @Max(60)
        private Integer experienceYears;

        private Boolean homeServiceReady;
    }

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ProfileResponse {
        private Long userId;
        private Long barberId;
        private String fullName;
        private String email;
        private String phoneNumber;
        private String title;
        private Integer experienceYears;
        private java.math.BigDecimal rating;
        private Integer totalReviews;
        private Integer totalJobsCompleted;
        private Boolean isOnline;
        private Boolean homeServiceReady;
    }
}
