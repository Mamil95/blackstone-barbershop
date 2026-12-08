package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.dto.CreateOrderRequest;
import com.blackstone.barbershop.dto.OrderResponse;
import com.blackstone.barbershop.security.AuthenticatedUser;
import com.blackstone.barbershop.services.OrderService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/orders")
@RequiredArgsConstructor
@Slf4j
public class OrderController {

    private final OrderService orderService;

    /**
     * TUGAS KEDUA (1/2): REST API CreateOrder (menerima data booking)
     * Mengatur pembuatan order, kalkulasi biaya servis + transport + platform fee,
     * lock slot jadwal tukang cukur, serta generate QRIS & VA.
     */
    @PostMapping("/create")
    public ResponseEntity<ApiResponse<OrderResponse>> createOrder(
            @RequestBody CreateOrderRequest request,
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        log.info("Received create-order request for barberId: {}", request.getBarberId());
        try {
            OrderResponse response = orderService.createOrder(request, principal);
            return ResponseEntity.status(HttpStatus.CREATED)
                    .body(ApiResponse.ok("Pesanan berhasil dibuat.", response));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(ApiResponse.error(ex.getMessage()));
        } catch (RuntimeException ex) {
            log.error("Order creation failed.", ex);
            return ResponseEntity.internalServerError()
                    .body(ApiResponse.error("Pesanan gagal dibuat. Periksa ketersediaan jadwal dan layanan."));
        }
    }

    /**
     * Mengambil detail pesanan berdasarkan ID
     */
    @GetMapping("/{id}")
    public ResponseEntity<ApiResponse<OrderResponse>> getOrderById(
            @PathVariable Long id,
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        try {
            OrderResponse response = orderService.getOrderById(id, principal);
            return ResponseEntity.ok(ApiResponse.ok("Detail pesanan ditemukan", response));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(ApiResponse.error("Akses ke pesanan ditolak."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error("Pesanan tidak ditemukan."));
        }
    }

    @PostMapping("/{id}/confirm-cash-payment")
    public ResponseEntity<ApiResponse<OrderResponse>> confirmCashPayment(
            @PathVariable Long id,
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        try {
            OrderResponse response = orderService.confirmCashPayment(id, principal);
            return ResponseEntity.ok(ApiResponse.ok("Pembayaran tunai berhasil dikonfirmasi.", response));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(ApiResponse.error("Hanya barber yang ditugaskan dapat mengonfirmasi pembayaran ini."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(ApiResponse.error(ex.getMessage()));
        }
    }

    @GetMapping("/barber/me/active")
    public ResponseEntity<ApiResponse<List<OrderResponse>>> getCurrentBarberActiveOrders(
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        try {
            List<OrderResponse> orders = orderService.getActiveOrdersForCurrentBarber(principal);
            return ResponseEntity.ok(ApiResponse.ok("Daftar pesanan aktif barber", orders));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN)
                    .body(ApiResponse.error("Akses ke pesanan barber ditolak."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.status(HttpStatus.NOT_FOUND)
                    .body(ApiResponse.error("Profil barber tidak ditemukan."));
        }
    }

    /**
     * Mengambil pesanan aktif untuk Barber Partner Dashboard
     */
    @GetMapping("/barber/{barberId}/active")
    public ResponseEntity<ApiResponse<List<OrderResponse>>> getActiveOrdersForBarber(
            @PathVariable Long barberId,
            @AuthenticationPrincipal AuthenticatedUser principal
    ) {
        try {
            List<OrderResponse> orders = orderService.getActiveOrdersForBarber(barberId, principal);
            return ResponseEntity.ok(ApiResponse.ok("Daftar pesanan aktif barber", orders));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(HttpStatus.FORBIDDEN).body(ApiResponse.error("Akses ke pesanan ditolak."));
        }
    }
}
