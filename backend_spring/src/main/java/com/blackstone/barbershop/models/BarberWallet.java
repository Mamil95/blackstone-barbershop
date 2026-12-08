package com.blackstone.barbershop.models;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

@Entity
@Table(name = "barber_wallets")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BarberWallet {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @OneToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "barber_id", nullable = false, unique = true)
    private Barber barber;

    @Column(precision = 14, scale = 2)
    @Builder.Default
    private BigDecimal balance = BigDecimal.ZERO;

    @Column(name = "today_earnings", precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal todayEarnings = BigDecimal.ZERO;

    @Column(name = "monthly_earnings", precision = 14, scale = 2)
    @Builder.Default
    private BigDecimal monthlyEarnings = BigDecimal.ZERO;

    @Column(name = "total_withdrawn", precision = 14, scale = 2)
    @Builder.Default
    private BigDecimal totalWithdrawn = BigDecimal.ZERO;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
