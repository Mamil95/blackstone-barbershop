package com.blackstone.barbershop.services;

import com.blackstone.barbershop.models.*;
import com.blackstone.barbershop.repositories.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.core.annotation.Order;
import org.springframework.dao.DataAccessException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

/**
 * Mengisi data awal secara otomatis ketika database cloud (TiDB/Aiven/MySQL) masih kosong.
 * Aktifkan dengan APP_SEED_DEMO_DATA=true.
 */
@Component
@Order(1)
@RequiredArgsConstructor
@Slf4j
public class SeedDataBootstrap implements ApplicationRunner {

    private final UserRepository userRepository;
    private final BarberRepository barberRepository;
    private final ServiceItemRepository serviceItemRepository;
    private final BarberScheduleRepository scheduleRepository;
    private final OrderRepository orderRepository;
    private final BarberWalletRepository walletRepository;
    private final WalletTransactionRepository transactionRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${app.seed.demo-data:false}")
    private boolean seedDemoData;

    @Value("${app.auth.demo-password:Blackstone123}")
    private String demoPassword;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!seedDemoData) {
            return;
        }
        try {
            if (userRepository.count() > 0) {
                return;
            }

            String encodedPass = passwordEncoder.encode(demoPassword);

            User marcoUser = userRepository.save(User.builder()
                    .fullName("Marco Veratti")
                    .email("marco.veratti@blackstone.com")
                    .phoneNumber("+628119876543")
                    .passwordHash(encodedPass)
                    .role(User.Role.ROLE_BARBER)
                    .profileImageUrl("https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&w=400&q=80")
                    .membershipTier("PREMIUM")
                    .isActive(true)
                    .build());

            User siska = userRepository.save(User.builder()
                    .fullName("Siska Amelia")
                    .email("siska.amelia@gmail.com")
                    .phoneNumber("+628123456789")
                    .passwordHash(encodedPass)
                    .role(User.Role.ROLE_CUSTOMER)
                    .profileImageUrl("https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80")
                    .membershipTier("PREMIUM")
                    .isActive(true)
                    .build());

            userRepository.saveAll(List.of(
                    User.builder()
                            .fullName("Budi Santoso")
                            .email("budi.santoso@yahoo.com")
                            .phoneNumber("+628131122334")
                            .passwordHash(encodedPass)
                            .role(User.Role.ROLE_CUSTOMER)
                            .membershipTier("REGULAR")
                            .isActive(true)
                            .build(),
                    User.builder()
                            .fullName("Kevin Wijaya")
                            .email("kevin.wijaya@outlook.com")
                            .phoneNumber("+628159988776")
                            .passwordHash(encodedPass)
                            .role(User.Role.ROLE_CUSTOMER)
                            .membershipTier("GOLD")
                            .isActive(true)
                            .build(),
                    User.builder()
                            .fullName("Ahmad Fauzi")
                            .email("ahmad.fauzi@gmail.com")
                            .phoneNumber("+628170011223")
                            .passwordHash(encodedPass)
                            .role(User.Role.ROLE_CUSTOMER)
                            .membershipTier("SILVER")
                            .isActive(true)
                            .build()
            ));

            Barber marco = barberRepository.save(Barber.builder()
                    .user(marcoUser)
                    .title("Senior Stylist")
                    .experienceYears(8)
                    .rating(new BigDecimal("4.90"))
                    .totalReviews(450)
                    .totalJobsCompleted(680)
                    .isOnline(true)
                    .isHomeServiceReady(true)
                    .transportFeeBase(new BigDecimal("25000.00"))
                    .currentLatitude(new BigDecimal("-6.21500000"))
                    .currentLongitude(new BigDecimal("106.82000000"))
                    .build());

            ServiceItem cut = serviceItemRepository.save(ServiceItem.builder()
                    .name("Gentleman Cut")
                    .description("Premium cut, hair wash, scalp massage & hot towel")
                    .category(ServiceItem.Category.HAIRCUT)
                    .price(new BigDecimal("150000.00"))
                    .estimatedDurationMinutes(45)
                    .isHomeServiceAvailable(true)
                    .iconUrl("content_cut")
                    .isActive(true)
                    .build());

            ServiceItem beard = serviceItemRepository.save(ServiceItem.builder()
                    .name("Beard Trim & Shape")
                    .description("Beard trimming, shaping, razor sharp finish & beard balm")
                    .category(ServiceItem.Category.SHAVING)
                    .price(new BigDecimal("50000.00"))
                    .estimatedDurationMinutes(20)
                    .isHomeServiceAvailable(true)
                    .iconUrl("face")
                    .isActive(true)
                    .build());

            ServiceItem styling = serviceItemRepository.save(ServiceItem.builder()
                    .name("Pompadour Styling")
                    .description("Professional styling tailored to face shape using premium pomade")
                    .category(ServiceItem.Category.TREATMENT)
                    .price(new BigDecimal("35000.00"))
                    .estimatedDurationMinutes(15)
                    .isHomeServiceAvailable(true)
                    .iconUrl("auto_fix_high")
                    .isActive(true)
                    .build());

            serviceItemRepository.saveAll(List.of(
                    ServiceItem.builder()
                            .name("Hair Coloring")
                            .description("Organic ammonia-free hair coloring with custom toners")
                            .category(ServiceItem.Category.COLORING)
                            .price(new BigDecimal("180000.00"))
                            .estimatedDurationMinutes(60)
                            .isHomeServiceAvailable(true)
                            .iconUrl("palette")
                            .isActive(true)
                            .build(),
                    ServiceItem.builder()
                            .name("Full Grooming Package")
                            .description("Complete gentleman haircut, beard styling, facial mask & ear candle")
                            .category(ServiceItem.Category.PACKAGE)
                            .price(new BigDecimal("225000.00"))
                            .estimatedDurationMinutes(75)
                            .isHomeServiceAvailable(true)
                            .iconUrl("spa")
                            .isActive(true)
                            .build()
            ));

            LocalDate today = LocalDate.now();
            scheduleRepository.saveAll(List.of(
                    slot(marco, today, 9, 0, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE),
                    slot(marco, today, 10, 30, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE),
                    slot(marco, today, 12, 0, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE),
                    slot(marco, today, 14, 0, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.BOOKED),
                    slot(marco, today.plusDays(1), 10, 30, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE),
                    slot(marco, today.plusDays(1), 14, 30, BarberSchedule.ServiceType.IN_STORE, BarberSchedule.SlotStatus.BOOKED),
                    slot(marco, today.plusDays(1), 16, 0, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.BOOKED),
                    slot(marco, today.plusDays(2), 9, 0, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE),
                    slot(marco, today.plusDays(3), 10, 30, BarberSchedule.ServiceType.HOME_SERVICE, BarberSchedule.SlotStatus.AVAILABLE)
            ));

            com.blackstone.barbershop.models.Order demoOrder = com.blackstone.barbershop.models.Order.builder()
                    .orderCode("BS-DEMO-0001")
                    .customer(siska)
                    .barber(marco)
                    .serviceType(com.blackstone.barbershop.models.Order.ServiceType.HOME_SERVICE)
                    .bookingDate(today)
                    .bookingTime(LocalTime.of(10, 30))
                    .deliveryAddressTitle("Apartemen Sudirman Tower")
                    .deliveryAddressDetails("Lantai 12, Unit 4B, Jl. Jend Sudirman No. 12, Jakarta Selatan")
                    .deliveryLatitude(new BigDecimal("-6.22050000"))
                    .deliveryLongitude(new BigDecimal("106.82200000"))
                    .aiDetectedFaceShape("Oval")
                    .aiSelectedStyleName("Pompadour")
                    .aiMatchPercentage(92)
                    .aiStyleNotes("Sesuaikan dengan bentuk wajah oval, berikan sedikit tekstur pada bagian atas.")
                    .serviceSubtotal(new BigDecimal("150000.00"))
                    .transportFee(new BigDecimal("25000.00"))
                    .platformFee(new BigDecimal("2000.00"))
                    .totalAmount(new BigDecimal("177000.00"))
                    .orderStatus(com.blackstone.barbershop.models.Order.OrderStatus.ON_THE_WAY)
                    .paymentMethod(com.blackstone.barbershop.models.Order.PaymentMethod.QRIS)
                    .paymentStatus(com.blackstone.barbershop.models.Order.PaymentStatus.PAID)
                    .paymentReference("MID-QRIS-99281312")
                    .travelDistanceKm(new BigDecimal("1.20"))
                    .travelDurationMinutes(8)
                    .build();

            demoOrder.getOrderItems().add(OrderItem.builder()
                    .order(demoOrder)
                    .service(cut)
                    .serviceName(cut.getName())
                    .price(cut.getPrice())
                    .quantity(1)
                    .isAiRecommended(false)
                    .build());
            demoOrder.getOrderItems().add(OrderItem.builder()
                    .order(demoOrder)
                    .service(styling)
                    .serviceName(styling.getName())
                    .price(BigDecimal.ZERO)
                    .quantity(1)
                    .isAiRecommended(true)
                    .build());

            com.blackstone.barbershop.models.Order savedOrder = orderRepository.save(demoOrder);

            walletRepository.save(BarberWallet.builder()
                    .barber(marco)
                    .balance(new BigDecimal("4850000.00"))
                    .todayEarnings(new BigDecimal("845000.00"))
                    .monthlyEarnings(new BigDecimal("12400000.00"))
                    .totalWithdrawn(new BigDecimal("7550000.00"))
                    .build());

            transactionRepository.saveAll(List.of(
                    WalletTransaction.builder()
                            .barber(marco)
                            .transactionType(WalletTransaction.TransactionType.EARNING)
                            .amount(new BigDecimal("150000.00"))
                            .status(WalletTransaction.Status.COMPLETED)
                            .customerName("Ahmad Fauzi")
                            .description("Gentleman Cut • 10:30")
                            .build(),
                    WalletTransaction.builder()
                            .barber(marco)
                            .orderId(savedOrder.getId())
                            .transactionType(WalletTransaction.TransactionType.EARNING)
                            .amount(new BigDecimal("200000.00"))
                            .status(WalletTransaction.Status.PENDING)
                            .customerName("Siska Amelia")
                            .description("Home Service Booking • Ongoing")
                            .build()
            ));

            log.info("Seeded initial demo users, barber Marco Veratti, 5 services ({}), schedules, and order BS-DEMO-0001.", beard.getId());
        } catch (DataAccessException ex) {
            log.warn("Skipped automatic demo seeding: {}", ex.getMostSpecificCause().getMessage());
        }
    }

    private BarberSchedule slot(
            Barber barber,
            LocalDate date,
            int hour,
            int minute,
            BarberSchedule.ServiceType serviceType,
            BarberSchedule.SlotStatus status
    ) {
        return BarberSchedule.builder()
                .barber(barber)
                .scheduleDate(date)
                .startTime(LocalTime.of(hour, minute))
                .endTime(LocalTime.of(hour, minute).plusMinutes(60))
                .serviceType(serviceType)
                .status(status)
                .build();
    }
}
