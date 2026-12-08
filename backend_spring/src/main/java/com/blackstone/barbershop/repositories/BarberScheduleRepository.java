package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.BarberSchedule;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.Optional;

@Repository
public interface BarberScheduleRepository extends JpaRepository<BarberSchedule, Long> {
    List<BarberSchedule> findByBarberIdAndScheduleDateOrderByStartTimeAsc(Long barberId, LocalDate scheduleDate);

    List<BarberSchedule> findByBarberIdAndScheduleDateAndStatusOrderByStartTimeAsc(
        Long barberId, 
        LocalDate scheduleDate, 
        BarberSchedule.SlotStatus status
    );

    @Query("SELECT s FROM BarberSchedule s WHERE s.barber.id = :barberId AND s.scheduleDate = :scheduleDate AND s.startTime = :startTime")
    Optional<BarberSchedule> findSlot(
        @Param("barberId") Long barberId,
        @Param("scheduleDate") LocalDate scheduleDate,
        @Param("startTime") LocalTime startTime
    );

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT s FROM BarberSchedule s WHERE s.barber.id = :barberId AND s.scheduleDate = :scheduleDate AND s.startTime = :startTime")
    Optional<BarberSchedule> findSlotForUpdate(
        @Param("barberId") Long barberId,
        @Param("scheduleDate") LocalDate scheduleDate,
        @Param("startTime") LocalTime startTime
    );
}
