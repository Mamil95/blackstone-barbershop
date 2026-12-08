package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.dto.EtaResponse;
import com.blackstone.barbershop.dto.LocationPingRequest;
import com.blackstone.barbershop.services.TrackingService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/tracking")
@RequiredArgsConstructor
@Slf4j
public class TrackingController {

    private final TrackingService trackingService;

    /**
     * Memulai navigasi saat tombol "Mulai Navigasi" ditekan pada aplikasi Barber
     */
    @PostMapping("/order/{orderId}/start-nav")
    @PreAuthorize("hasRole('BARBER')")
    public ResponseEntity<ApiResponse<String>> startNavigation(
            @PathVariable Long orderId,
            @AuthenticationPrincipal com.blackstone.barbershop.security.AuthenticatedUser principal
    ) {
        log.info("Barber started navigation for order ID: {}", orderId);
        try {
            trackingService.startNavigation(orderId, principal);
            return ResponseEntity.ok(ApiResponse.ok("Navigasi berhasil dimulai.", "NAVIGATING"));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(403).body(ApiResponse.error("Akses pesanan ditolak."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest().body(ApiResponse.error(ex.getMessage()));
        }
    }

    /**
     * Menerima ping koordinat barber setiap 10 detik saat navigasi berlangsung.
     * Mengembalikan estimasi jarak dan ETA (Estimasi Waktu Tiba) dinamis.
     */
    @PostMapping("/ping")
    @PreAuthorize("hasRole('BARBER')")
    public ResponseEntity<ApiResponse<EtaResponse>> recordLocationPing(
            @RequestBody LocationPingRequest ping,
            @AuthenticationPrincipal com.blackstone.barbershop.security.AuthenticatedUser principal
    ) {
        try {
            EtaResponse eta = trackingService.recordLocationPing(ping, principal);
            return ResponseEntity.ok(ApiResponse.ok("Koordinat tercatat & ETA diperbarui", eta));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(403).body(ApiResponse.error("Akses lokasi pesanan ditolak."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error(ex.getMessage()));
        }
    }

    /**
     * Polling lokasi live barber untuk ditampilkan di dark map aplikasi Customer
     */
    @GetMapping("/order/{orderId}")
    public ResponseEntity<ApiResponse<EtaResponse>> getLiveTracking(
            @PathVariable Long orderId,
            @AuthenticationPrincipal com.blackstone.barbershop.security.AuthenticatedUser principal
    ) {
        try {
            EtaResponse eta = trackingService.getLiveTracking(orderId, principal);
            return ResponseEntity.ok(ApiResponse.ok("Live tracking barber aktif", eta));
        } catch (AccessDeniedException ex) {
            return ResponseEntity.status(403).body(ApiResponse.error("Akses tracking ditolak."));
        } catch (IllegalArgumentException ex) {
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Pesanan tidak ditemukan."));
        }
    }
}
