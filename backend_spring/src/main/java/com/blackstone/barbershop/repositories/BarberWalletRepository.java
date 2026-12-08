package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.BarberWallet;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Optional;

@Repository
public interface BarberWalletRepository extends JpaRepository<BarberWallet, Long> {
    Optional<BarberWallet> findByBarberId(Long barberId);
}
