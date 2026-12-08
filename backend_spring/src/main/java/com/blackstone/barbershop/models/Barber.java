package com.blackstone.barbershop.models;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "barbers")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Barber {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "user_id", nullable = false, unique = true)
    private User user;

    @Column(length = 100)
    @Builder.Default
    private String title = "Senior Stylist";

    @Column(name = "experience_years")
    @Builder.Default
    private Integer experienceYears = 5;

    @Column(precision = 3, scale = 2)
    @Builder.Default
    private BigDecimal rating = new BigDecimal("5.00");

    @Column(name = "total_reviews")
    @Builder.Default
    private Integer totalReviews = 0;

    @Column(name = "total_jobs_completed")
    @Builder.Default
    private Integer totalJobsCompleted = 0;

    @Column(name = "is_online")
    @Builder.Default
    private Boolean isOnline = true;

    @Column(name = "is_home_service_ready")
    @Builder.Default
    private Boolean isHomeServiceReady = true;

    @Column(name = "transport_fee_base", precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal transportFeeBase = new BigDecimal("25000.00");

    @Column(name = "current_latitude", precision = 10, scale = 8)
    private BigDecimal currentLatitude;

    @Column(name = "current_longitude", precision = 11, scale = 8)
    private BigDecimal currentLongitude;

    @Column(name = "last_location_updated_at")
    private LocalDateTime lastLocationUpdatedAt;
}
