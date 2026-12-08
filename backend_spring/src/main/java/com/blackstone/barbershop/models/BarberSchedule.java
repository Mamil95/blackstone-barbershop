package com.blackstone.barbershop.models;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import java.time.LocalTime;

@Entity
@Table(name = "barber_schedules")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class BarberSchedule {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "barber_id", nullable = false)
    private Barber barber;

    @Column(name = "schedule_date", nullable = false)
    private LocalDate scheduleDate;

    @Column(name = "start_time", nullable = false)
    private LocalTime startTime;

    @Column(name = "end_time", nullable = false)
    private LocalTime endTime;

    @Enumerated(EnumType.STRING)
    @Column(name = "service_type", length = 30)
    @Builder.Default
    private ServiceType serviceType = ServiceType.BOTH;

    @Enumerated(EnumType.STRING)
    @Column(length = 30)
    @Builder.Default
    private SlotStatus status = SlotStatus.AVAILABLE;

    public enum ServiceType {
        HOME_SERVICE,
        IN_STORE,
        BOTH
    }

    public enum SlotStatus {
        AVAILABLE,
        BOOKED,
        BLOCKED,
        REST
    }
}
