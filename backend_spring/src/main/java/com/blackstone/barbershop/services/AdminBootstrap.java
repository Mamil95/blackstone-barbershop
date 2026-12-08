package com.blackstone.barbershop.services;

import com.blackstone.barbershop.models.User;
import com.blackstone.barbershop.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.Objects;

@Component
@RequiredArgsConstructor
public class AdminBootstrap implements ApplicationRunner {
    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.bootstrap-admin.phone:}")
    private String phoneNumber;

    @Value("${app.bootstrap-admin.password:}")
    private String password;

    @Value("${app.bootstrap-admin.name:Blackstone Admin}")
    private String fullName;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (phoneNumber.isBlank() && password.isBlank()) {
            return;
        }
        if (phoneNumber.isBlank() || password.length() < 12) {
            throw new IllegalStateException(
                    "Set both BOOTSTRAP_ADMIN_PHONE and BOOTSTRAP_ADMIN_PASSWORD (minimum 12 characters)."
            );
        }

        var existingAccount = userRepository.findByPhoneNumber(phoneNumber);
        if (existingAccount.isPresent()) {
            if (existingAccount.get().getRole() != User.Role.ROLE_ADMIN) {
                throw new IllegalStateException("Bootstrap phone number is already assigned to a non-admin account.");
            }
            return;
        }
        userRepository.save(Objects.requireNonNull(User.builder()
                .fullName(fullName)
                .phoneNumber(phoneNumber)
                .email(null)
                .passwordHash(passwordEncoder.encode(password))
                .role(User.Role.ROLE_ADMIN)
                .membershipTier("PREMIUM")
                .isActive(true)
                .build()));
    }
}
