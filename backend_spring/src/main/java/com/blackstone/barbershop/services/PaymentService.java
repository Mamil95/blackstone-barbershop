package com.blackstone.barbershop.services;

import com.blackstone.barbershop.dto.MidtransWebhookRequest;
import com.blackstone.barbershop.models.Order;
import com.blackstone.barbershop.models.User;
import com.blackstone.barbershop.repositories.OrderRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestClient;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;
import java.util.Map;
import java.util.Objects;

@Service
@RequiredArgsConstructor
@Slf4j
public class PaymentService {
    private final OrderRepository orderRepository;
    private final PushNotificationService pushNotificationService;
    private final BarberScheduleService barberScheduleService;
    private final RestClient.Builder restClientBuilder;

    @Value("${midtrans.server.key:}")
    private String serverKey;

    @Value("${midtrans.is.production:false}")
    private boolean production;

    public String createSnapPayment(Order order, User customer) {
        if (serverKey == null || serverKey.isBlank()) {
            throw new IllegalStateException("MIDTRANS_SERVER_KEY must be configured before accepting bookings.");
        }

        Map<String, Object> transactionDetails = Map.of(
                "order_id", order.getOrderCode(),
                "gross_amount", order.getTotalAmount().longValueExact()
        );
        Map<String, Object> customerDetails = customer.getEmail() == null || customer.getEmail().isBlank()
                ? Map.of("first_name", customer.getFullName(), "phone", customer.getPhoneNumber())
                : Map.of("first_name", customer.getFullName(), "phone", customer.getPhoneNumber(), "email", customer.getEmail());
        List<String> enabledPayments = order.getPaymentMethod() == Order.PaymentMethod.QRIS
                ? List.of("qris")
                : List.of("bca_va", "bni_va", "bri_va", "permata_va");
        Map<String, Object> payload = Map.of(
                "transaction_details", transactionDetails,
                "customer_details", customerDetails,
                "enabled_payments", enabledPayments,
                "item_details", List.of(Map.of(
                        "id", order.getOrderCode(),
                        "price", order.getTotalAmount().longValueExact(),
                        "quantity", 1,
                        "name", "Blackstone Barbershop booking"
                ))
        );

        String encodedCredentials = Base64.getEncoder()
                .encodeToString((serverKey + ":").getBytes(StandardCharsets.UTF_8));
        String endpoint = production
                ? "https://app.midtrans.com/snap/v1/transactions"
                : "https://app.sandbox.midtrans.com/snap/v1/transactions";
        Map<?, ?> response = restClientBuilder.build()
                .post()
                .uri(endpoint)
                .contentType(Objects.requireNonNull(MediaType.APPLICATION_JSON))
                .header("Authorization", "Basic " + encodedCredentials)
                .body(Objects.requireNonNull(payload))
                .retrieve()
                .body(Map.class);
        Object redirectUrl = response == null ? null : response.get("redirect_url");
        if (!(redirectUrl instanceof String url) || url.isBlank()
                || !(url.startsWith("https://app.sandbox.midtrans.com/") || url.startsWith("https://app.midtrans.com/"))) {
            throw new IllegalStateException("Midtrans did not return a valid hosted checkout URL.");
        }
        return url;
    }

    @Transactional
    public boolean processPaymentWebhook(MidtransWebhookRequest webhook) {
        if (!isValidSignature(webhook)) {
            log.warn("Rejected Midtrans notification with an invalid signature for order {}", webhook.getOrderId());
            return false;
        }

        Order order = orderRepository.findByOrderCodeForUpdate(webhook.getOrderId()).orElse(null);
        if (order == null || !amountMatches(order.getTotalAmount(), webhook.getGrossAmount())) {
            log.warn("Rejected Midtrans notification with unknown order or amount mismatch: {}", webhook.getOrderId());
            return false;
        }

        String status = webhook.getTransactionStatus();
        if ("settlement".equalsIgnoreCase(status) || "capture".equalsIgnoreCase(status)) {
            if ("capture".equalsIgnoreCase(status) && !"accept".equalsIgnoreCase(webhook.getFraudStatus())) {
                log.warn("Midtrans capture is not accepted by fraud check for order {}", order.getOrderCode());
                return false;
            }
            if (order.getPaymentStatus() == Order.PaymentStatus.PAID) {
                return true;
            }
            order.setPaymentStatus(Order.PaymentStatus.PAID);
            order.setOrderStatus(Order.OrderStatus.BARBER_ASSIGNED);
            order.setPaymentReference(webhook.getTransactionId());
            orderRepository.save(order);

            String barberToken = order.getBarber().getUser().getFcmToken();
            if (barberToken != null && !barberToken.isBlank()) {
                pushNotificationService.sendPushNotification(
                        barberToken,
                        "Pesanan baru masuk!",
                        "Pelanggan " + order.getCustomer().getFullName() + " telah membayar pesanan.",
                        Map.of("orderId", String.valueOf(order.getId()), "orderCode", order.getOrderCode())
                );
            }
            return true;
        }

        if ("deny".equalsIgnoreCase(status) || "expire".equalsIgnoreCase(status)
                || "cancel".equalsIgnoreCase(status)) {
            if (order.getPaymentStatus() == Order.PaymentStatus.PAID) {
                return true;
            }
            order.setPaymentStatus("deny".equalsIgnoreCase(status)
                    ? Order.PaymentStatus.FAILED : Order.PaymentStatus.EXPIRED);
            order.setOrderStatus(Order.OrderStatus.CANCELLED);
            orderRepository.save(order);
            barberScheduleService.releaseSlot(
                    order.getBarber().getId(), order.getBookingDate(), order.getBookingTime());
            return true;
        }

        return "pending".equalsIgnoreCase(status);
    }

    private boolean isValidSignature(MidtransWebhookRequest webhook) {
        if (serverKey == null || serverKey.isBlank()
                || webhook.getOrderId() == null
                || webhook.getStatusCode() == null
                || webhook.getGrossAmount() == null
                || webhook.getSignatureKey() == null) {
            return false;
        }
        try {
            String value = webhook.getOrderId() + webhook.getStatusCode()
                    + webhook.getGrossAmount() + serverKey;
            byte[] digest = MessageDigest.getInstance("SHA-512")
                    .digest(value.getBytes(StandardCharsets.UTF_8));
            String expected = HexFormat.of().formatHex(digest);
            return MessageDigest.isEqual(
                    expected.getBytes(StandardCharsets.US_ASCII),
                    webhook.getSignatureKey().toLowerCase().getBytes(StandardCharsets.US_ASCII)
            );
        } catch (NoSuchAlgorithmException ex) {
            throw new IllegalStateException("SHA-512 is not available on this runtime.", ex);
        }
    }

    private boolean amountMatches(BigDecimal expected, String actual) {
        try {
            return expected.compareTo(new BigDecimal(actual)) == 0;
        } catch (NumberFormatException | NullPointerException ex) {
            return false;
        }
    }
}
