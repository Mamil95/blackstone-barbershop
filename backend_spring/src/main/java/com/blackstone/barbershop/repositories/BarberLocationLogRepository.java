package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.BarberLocationLog;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface BarberLocationLogRepository extends JpaRepository<BarberLocationLog, Long> {
    @Query("SELECT l FROM BarberLocationLog l WHERE l.order.id = :orderId ORDER BY l.createdAt DESC LIMIT 1")
    Optional<BarberLocationLog> findLatestByOrderId(@Param("orderId") Long orderId);
}
