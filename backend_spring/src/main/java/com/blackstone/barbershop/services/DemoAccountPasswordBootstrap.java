package com.blackstone.barbershop.services;

import com.blackstone.barbershop.models.User;
import com.blackstone.barbershop.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.dao.DataAccessException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * Membuat kata sandi asli untuk akun demo hasil {@code seed_data.sql}.
 *
 * <p>File seed menyimpan placeholder {@code $2a$10$...samplehash} yang bukan hash BCrypt
 * valid, sehingga login selalu gagal dan terlihat seperti "database error". Saat demo mode
 * aktif, runner ini mengganti placeholder tersebut dengan hash BCrypt dari
 * {@code app.auth.demo-password} sehingga seluruh akun demo dapat login.</p>
 */
@Component
@RequiredArgsConstructor
@Slf4j
public class DemoAccountPasswordBootstrap implements ApplicationRunner {
    private static final String PLACEHOLDER_MARKER = "samplehash";

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.auth.demo-mode:false}")
    private boolean demoMode;

    @Value("${app.auth.demo-password:Blackstone123}")
    private String demoPassword;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!demoMode) {
            return;
        }
        if (demoPassword == null || demoPassword.length() < 8) {
            log.warn("APP_AUTH_DEMO_PASSWORD is shorter than 8 characters; demo accounts were not repaired.");
            return;
        }

        try {
            List<User> users = userRepository.findAll();
            int repaired = 0;
            for (User user : users) {
                String passwordHash = user.getPasswordHash();
                if (passwordHash == null || !passwordHash.contains(PLACEHOLDER_MARKER)) {
                    continue;
                }
                user.setPasswordHash(passwordEncoder.encode(demoPassword));
                userRepository.save(user);
                repaired++;
            }
            if (repaired > 0) {
                log.info("Repaired {} demo account password(s) from seed placeholders.", repaired);
            }
        } catch (DataAccessException ex) {
            // Aplikasi tetap harus berjalan walaupun database belum siap.
            log.warn("Skipped demo password bootstrap: database is unavailable ({}).", ex.getMostSpecificCause().getMessage());
        }
    }
}