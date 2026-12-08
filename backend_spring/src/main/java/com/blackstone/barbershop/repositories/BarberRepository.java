package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.Barber;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;
import java.util.List;

@Repository
public interface BarberRepository extends JpaRepository<Barber, Long> {
    Optional<Barber> findByUserId(Long userId);
    List<Barber> findByIsOnlineTrue();
}
