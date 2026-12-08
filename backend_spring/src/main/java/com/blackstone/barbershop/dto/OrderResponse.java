package com.blackstone.barbershop.dto;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class OrderResponse {
    private Long orderId;
    private String orderCode;
    private String customerName;
    private String customerPhone;
    private String customerAvatar;
    private String barberName;
    private String barberAvatar;
    private String barberPhone;
    private String serviceType;
    private LocalDate bookingDate;
    private LocalTime bookingTime;

    private String deliveryAddressTitle;
    private String deliveryAddressDetails;
    private BigDecimal deliveryLatitude;
    private BigDecimal deliveryLongitude;

    private String aiDetectedFaceShape;
    private String aiSelectedStyleName;
    private Integer aiMatchPercentage;
    private String aiStyleNotes;

    private BigDecimal serviceSubtotal;
    private BigDecimal transportFee;
    private BigDecimal platformFee;
    private BigDecimal totalAmount;

    private String orderStatus;
    private String paymentMethod;
    private String paymentStatus;
    private String paymentUrl;
    private String qrisUrl;
    private String virtualAccountNumber;

    private BigDecimal travelDistanceKm;
    private Integer travelDurationMinutes;
    private LocalDateTime navigationStartedAt;

    private List<OrderItemDto> items;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class OrderItemDto {
        private Long serviceId;
        private String serviceName;
        private BigDecimal price;
        private Integer quantity;
        private Boolean isAiRecommended;
    }
}
