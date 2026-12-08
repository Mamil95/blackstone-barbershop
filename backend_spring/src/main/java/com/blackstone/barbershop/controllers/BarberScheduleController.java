package com.blackstone.barbershop.controllers;

import com.blackstone.barbershop.dto.ApiResponse;
import com.blackstone.barbershop.dto.BarberScheduleResponse;
import com.blackstone.barbershop.services.BarberScheduleService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;

@RestController
@RequestMapping("/api/barbers")
@RequiredArgsConstructor
@Slf4j
public class BarberScheduleController {

    private final BarberScheduleService barberScheduleService;

    /**
     * TUGAS KEDUA (2/2): REST API GetBarberSchedule (mengambil slot waktu kosong tukang cukur)
     * Mengambil daftar slot waktu kosong dan terisi untuk barber tertentu pada tanggal terpilih
     * (e.g. 12 Oct: 09:00, 10:30, 12:00, 14:00 seperti pada tampilan Home Service Booking)
     */
    @GetMapping("/{barberId}/schedule")
    public ResponseEntity<ApiResponse<BarberScheduleResponse>> getBarberSchedule(
            @PathVariable Long barberId,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {

        LocalDate targetDate = (date != null) ? date : LocalDate.now();
        log.info("Fetching schedule for barberId: {} on date: {}", barberId, targetDate);

        try {
            BarberScheduleResponse schedule = barberScheduleService.getBarberSchedule(barberId, targetDate);
            return ResponseEntity.ok(ApiResponse.ok("Jadwal ketersediaan tukang cukur berhasil dimuat", schedule));
        } catch (Exception ex) {
            log.error("Error retrieving barber schedule: {}", ex.getMessage());
            return ResponseEntity.badRequest()
                    .body(ApiResponse.error("Gagal mengambil jadwal tukang cukur: " + ex.getMessage()));
        }
    }
}
