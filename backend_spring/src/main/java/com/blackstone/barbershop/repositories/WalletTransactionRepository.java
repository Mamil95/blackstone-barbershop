package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.WalletTransaction;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface WalletTransactionRepository extends JpaRepository<WalletTransaction, Long> {
    List<WalletTransaction> findByBarberIdOrderByCreatedAtDesc(Long barberId);
}
