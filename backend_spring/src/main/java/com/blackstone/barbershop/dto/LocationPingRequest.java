package com.blackstone.barbershop.dto;

import lombok.*;
import java.math.BigDecimal;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class LocationPingRequest {
    private Long orderId;
    private Long barberId;
    private BigDecimal latitude;
    private BigDecimal longitude;
    private BigDecimal heading;
    private BigDecimal speedKph;
}
