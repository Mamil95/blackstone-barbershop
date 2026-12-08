package com.blackstone.barbershop.dto;

import lombok.*;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CreateOrderRequest {
    private Long customerId;
    private Long barberId;
    private String serviceType; // HOME_SERVICE or IN_STORE
    private LocalDate bookingDate;
    private LocalTime bookingTime;
    
    // Delivery address
    private String deliveryAddressTitle;
    private String deliveryAddressDetails;
    private BigDecimal deliveryLatitude;
    private BigDecimal deliveryLongitude;

    // AI Style match details
    private String aiDetectedFaceShape;
    private String aiSelectedStyleName;
    private Integer aiMatchPercentage;
    private String aiStyleNotes;

    // List of selected service IDs
    private List<Long> serviceIds;

    // Payment choice
    private String paymentMethod; // QRIS, BANK_TRANSFER_VA, CASH
}
