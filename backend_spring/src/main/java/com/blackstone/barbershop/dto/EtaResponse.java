package com.blackstone.barbershop.dto;

import lombok.*;
import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EtaResponse {
    private Long orderId;
    private BigDecimal currentLatitude;
    private BigDecimal currentLongitude;
    private BigDecimal destinationLatitude;
    private BigDecimal destinationLongitude;
    private Double distanceKm;
    private Integer remainingDistanceMeters;
    private Integer estimatedDurationMinutes;
    private String nextTurnInstruction;
    private Integer nextTurnDistanceMeters;
    private String statusText; // e.g. "Barber sedang menuju lokasi", "Estimasi tiba dalam 8 Menit"
    private Boolean isArrived;
}
