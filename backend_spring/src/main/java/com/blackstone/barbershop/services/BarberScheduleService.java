package com.blackstone.barbershop.services;

import com.blackstone.barbershop.dto.BarberScheduleResponse;
import com.blackstone.barbershop.models.Barber;
import com.blackstone.barbershop.models.BarberSchedule;
import com.blackstone.barbershop.repositories.BarberRepository;
import com.blackstone.barbershop.repositories.BarberScheduleRepository;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

@Service
@RequiredArgsConstructor
@Slf4j
public class BarberScheduleService {

    private static final long SCHEDULE_CACHE_TTL_MS = 60_000L;

    private record RawSlot(Long slotId, LocalTime startTime, LocalTime endTime, String serviceType, BarberSchedule.SlotStatus status) {}
    private record CachedSchedule(Long barberId, String barberName, List<RawSlot> slots, long expiresAtMs) {}

    private final BarberScheduleRepository scheduleRepository;
    private final BarberRepository barberRepository;
    private final ConcurrentHashMap<String, CachedSchedule> scheduleCache = new ConcurrentHashMap<>();

    private String cacheKey(Long barberId, LocalDate date) {
        return barberId + ":" + date;
    }

    /**
     * Get barber schedule for a specific date, separating available and booked slots
     */
    @Transactional
    public BarberScheduleResponse getBarberSchedule(Long barberId, LocalDate date) {
        String key = cacheKey(barberId, date);
        long nowMs = System.currentTimeMillis();
        CachedSchedule cached = scheduleCache.get(key);

        if (cached == null || cached.expiresAtMs() <= nowMs) {
            Barber barber = barberRepository.findWithUserById(Objects.requireNonNull(barberId))
                    .orElseThrow(() -> new RuntimeException("Barber not found with ID: " + barberId));

            List<BarberSchedule> allSlots = scheduleRepository.findByBarberIdAndScheduleDateOrderByStartTimeAsc(barberId, date);

            // If no pre-configured slots exist for this date, generate default operating hours slots (09:00 - 18:00)
            if (allSlots.isEmpty()) {
                allSlots = generateDefaultDailySlots(barber, date);
            }

            List<RawSlot> rawSlots = allSlots.stream()
                    .map(slot -> new RawSlot(
                            slot.getId(),
                            slot.getStartTime(),
                            slot.getEndTime(),
                            slot.getServiceType().name(),
                            slot.getStatus()))
                    .toList();
            cached = new CachedSchedule(barber.getId(), barber.getUser().getFullName(), rawSlots, nowMs + SCHEDULE_CACHE_TTL_MS);
            if (scheduleCache.size() >= 2000) {
                scheduleCache.clear();
            }
            scheduleCache.put(key, cached);
        }

        List<BarberScheduleResponse.TimeSlotDto> available = new ArrayList<>();
        List<BarberScheduleResponse.TimeSlotDto> booked = new ArrayList<>();
        boolean isToday = date.equals(LocalDate.now());
        LocalTime minCutoff = isToday ? LocalTime.now().plusMinutes(30) : null;

        for (RawSlot slot : cached.slots()) {
            if (slot.status() == BarberSchedule.SlotStatus.AVAILABLE
                    && isToday
                    && slot.startTime().isBefore(minCutoff)) {
                continue;
            }
            BarberScheduleResponse.TimeSlotDto dto = BarberScheduleResponse.TimeSlotDto.builder()
                    .slotId(slot.slotId())
                    .startTime(slot.startTime())
                    .endTime(slot.endTime())
                    .serviceType(slot.serviceType())
                    .status(slot.status().name())
                    .build();

            if (slot.status() == BarberSchedule.SlotStatus.AVAILABLE) {
                available.add(dto);
            } else {
                booked.add(dto);
            }
        }

        return BarberScheduleResponse.builder()
                .barberId(cached.barberId())
                .barberName(cached.barberName())
                .scheduleDate(date)
                .availableSlots(available)
                .bookedSlots(booked)
                .build();
    }

    private List<BarberSchedule> generateDefaultDailySlots(Barber barber, LocalDate date) {
        LocalTime[] slotTimes = {
                LocalTime.of(9, 0),
                LocalTime.of(10, 30),
                LocalTime.of(12, 0),
                LocalTime.of(14, 0),
                LocalTime.of(15, 30),
                LocalTime.of(17, 0)
        };

        List<BarberSchedule> defaultSlots = new ArrayList<>(slotTimes.length);
        for (LocalTime start : slotTimes) {
            defaultSlots.add(BarberSchedule.builder()
                    .barber(barber)
                    .scheduleDate(date)
                    .startTime(start)
                    .endTime(start.plusMinutes(60))
                    .serviceType(BarberSchedule.ServiceType.BOTH)
                    .status(BarberSchedule.SlotStatus.AVAILABLE)
                    .build());
        }

        return scheduleRepository.saveAll(defaultSlots);
    }

    /**
     * Reserve / Lock a slot when booking is created
     */
    @Transactional
    public boolean lockSlot(Long barberId, LocalDate date, LocalTime time) {
        if (date.isBefore(LocalDate.now())
                || (date.equals(LocalDate.now()) && !time.isAfter(LocalTime.now().plusMinutes(30)))) {
            throw new IllegalArgumentException("Waktu booking harus minimal 30 menit dari sekarang.");
        }
        getBarberSchedule(barberId, date);
        Optional<BarberSchedule> slotOpt = scheduleRepository.findSlotForUpdate(barberId, date, time);
        if (slotOpt.isEmpty()) {
            throw new IllegalArgumentException("Slot jadwal tidak tersedia.");
        }
        BarberSchedule slot = slotOpt.get();
        if (slot.getStatus() != BarberSchedule.SlotStatus.AVAILABLE) {
            throw new IllegalArgumentException("Slot jadwal sudah dipesan.");
        }
        slot.setStatus(BarberSchedule.SlotStatus.BOOKED);
        scheduleRepository.save(slot);
        scheduleCache.remove(cacheKey(barberId, date));
        return true;
    }

    @Transactional
    public void releaseSlot(Long barberId, LocalDate date, LocalTime time) {
        scheduleRepository.findSlotForUpdate(barberId, date, time).ifPresent(slot -> {
            if (slot.getStatus() == BarberSchedule.SlotStatus.BOOKED) {
                slot.setStatus(BarberSchedule.SlotStatus.AVAILABLE);
                scheduleRepository.save(slot);
                scheduleCache.remove(cacheKey(barberId, date));
            }
        });
    }
}
