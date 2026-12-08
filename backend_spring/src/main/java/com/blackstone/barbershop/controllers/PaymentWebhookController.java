package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.dto.MidtransWebhookRequest;
import com.blackstone.barbershop.services.PaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/payments")
@RequiredArgsConstructor
@Slf4j
public class PaymentWebhookController {

    private final PaymentService paymentService;

    /**
     * Webhook endpoint untuk menerima notifikasi status pembayaran dari Midtrans/Xendit Core API.
     * Mengupdate status pesanan secara otomatis di MySQL.
     */
    @PostMapping("/midtrans/webhook")
    public ResponseEntity<ApiResponse<String>> handleMidtransWebhook(@RequestBody MidtransWebhookRequest webhook) {
        log.info("Received Midtrans Webhook: order_id={}, status={}", webhook.getOrderId(), webhook.getTransactionStatus());
        boolean processed = paymentService.processPaymentWebhook(webhook);
        if (processed) {
            return ResponseEntity.ok(ApiResponse.ok("Notifikasi pembayaran berhasil diproses", "SUCCESS"));
        } else {
            return ResponseEntity.badRequest().body(ApiResponse.error("Gagal memproses notifikasi"));
        }
    }
}
