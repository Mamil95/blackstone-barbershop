package com.blackstone.barbershop.dto;

import lombok.*;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BarberScheduleResponse {
    private Long barberId;
    private String barberName;
    private LocalDate scheduleDate;
    private List<TimeSlotDto> availableSlots;
    private List<TimeSlotDto> bookedSlots;

    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class TimeSlotDto {
        private Long slotId;
        private LocalTime startTime;
        private LocalTime endTime;
        private String serviceType;
        private String status; // AVAILABLE, BOOKED, BLOCKED
        private String customerName; // if booked
        private String serviceName;  // if booked
    }
}
