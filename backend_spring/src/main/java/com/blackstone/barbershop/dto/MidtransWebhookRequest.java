package com.blackstone.barbershop.dto;

import com.fasterxml.jackson.annotation.JsonProperty;
import lombok.*;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class MidtransWebhookRequest {
    @JsonProperty("order_id")
    private String orderId;

    @JsonProperty("transaction_id")
    private String transactionId;

    @JsonProperty("gross_amount")
    private String grossAmount;

    @JsonProperty("payment_type")
    private String paymentType;

    @JsonProperty("transaction_time")
    private String transactionTime;

    @JsonProperty("transaction_status")
    private String transactionStatus; // capture, settlement, pending, deny, expire, cancel

    @JsonProperty("fraud_status")
    private String fraudStatus;

    @JsonProperty("signature_key")
    private String signatureKey;

    @JsonProperty("status_code")
    private String statusCode;
}
