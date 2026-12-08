package com.blackstone.barbershop.models;

import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "orders")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Order {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "order_code", unique = true, nullable = false, length = 50)
    private String orderCode;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "customer_id", nullable = false)
    private User customer;

    @ManyToOne(fetch = FetchType.EAGER)
    @JoinColumn(name = "barber_id", nullable = false)
    private Barber barber;

    @Enumerated(EnumType.STRING)
    @Column(name = "service_type", length = 30)
    @Builder.Default
    private ServiceType serviceType = ServiceType.HOME_SERVICE;

    @Column(name = "booking_date", nullable = false)
    private LocalDate bookingDate;

    @Column(name = "booking_time", nullable = false)
    private LocalTime bookingTime;

    @Column(name = "delivery_address_title", length = 150)
    private String deliveryAddressTitle;

    @Column(name = "delivery_address_details", columnDefinition = "TEXT")
    private String deliveryAddressDetails;

    @Column(name = "delivery_latitude", precision = 10, scale = 8)
    private BigDecimal deliveryLatitude;

    @Column(name = "delivery_longitude", precision = 11, scale = 8)
    private BigDecimal deliveryLongitude;

    // AI Style attributes
    @Column(name = "ai_detected_face_shape", length = 50)
    private String aiDetectedFaceShape;

    @Column(name = "ai_selected_style_name", length = 100)
    private String aiSelectedStyleName;

    @Column(name = "ai_match_percentage")
    private Integer aiMatchPercentage;

    @Column(name = "ai_style_notes", columnDefinition = "TEXT")
    private String aiStyleNotes;

    // Financial breakdown
    @Column(name = "service_subtotal", nullable = false, precision = 12, scale = 2)
    private BigDecimal serviceSubtotal;

    @Column(name = "transport_fee", nullable = false, precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal transportFee = new BigDecimal("25000.00");

    @Column(name = "platform_fee", nullable = false, precision = 12, scale = 2)
    @Builder.Default
    private BigDecimal platformFee = new BigDecimal("2000.00");

    @Column(name = "total_amount", nullable = false, precision = 12, scale = 2)
    private BigDecimal totalAmount;

    // Statuses
    @Enumerated(EnumType.STRING)
    @Column(name = "order_status", length = 30)
    @Builder.Default
    private OrderStatus orderStatus = OrderStatus.PENDING_PAYMENT;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_method", length = 30)
    @Builder.Default
    private PaymentMethod paymentMethod = PaymentMethod.QRIS;

    @Enumerated(EnumType.STRING)
    @Column(name = "payment_status", length = 30)
    @Builder.Default
    private PaymentStatus paymentStatus = PaymentStatus.UNPAID;

    @Column(name = "payment_reference", length = 100)
    private String paymentReference;

    @Column(name = "qris_url", columnDefinition = "TEXT")
    private String qrisUrl;

    @Column(name = "virtual_account_number", length = 50)
    private String virtualAccountNumber;

    // Live Tracking & Navigation
    @Column(name = "travel_distance_km", precision = 5, scale = 2)
    @Builder.Default
    private BigDecimal travelDistanceKm = BigDecimal.ZERO;

    @Column(name = "travel_duration_minutes")
    @Builder.Default
    private Integer travelDurationMinutes = 0;

    @Column(name = "navigation_started_at")
    private LocalDateTime navigationStartedAt;

    @Column(name = "arrived_at")
    private LocalDateTime arrivedAt;

    @Column(name = "completed_at")
    private LocalDateTime completedAt;

    @OneToMany(mappedBy = "order", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<OrderItem> orderItems = new ArrayList<>();

    @Column(name = "created_at", updatable = false)
    private LocalDateTime createdAt;

    @Column(name = "updated_at")
    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        updatedAt = LocalDateTime.now();
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    public enum ServiceType {
        HOME_SERVICE,
        IN_STORE
    }

    public enum OrderStatus {
        PENDING_PAYMENT,
        PAID,
        BARBER_ASSIGNED,
        ON_THE_WAY,
        ARRIVED,
        IN_PROGRESS,
        COMPLETED,
        CANCELLED
    }

    public enum PaymentMethod {
        QRIS,
        BANK_TRANSFER_VA,
        EWALLET,
        CASH,
        COD
    }

    public enum PaymentStatus {
        UNPAID,
        PAID,
        EXPIRED,
        FAILED,
        REFUNDED
    }
}
