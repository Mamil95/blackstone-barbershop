package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.ServiceItem;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.List;

@Repository
public interface ServiceItemRepository extends JpaRepository<ServiceItem, Long> {
    List<ServiceItem> findByIsActiveTrue();
    List<ServiceItem> findByIsHomeServiceAvailableTrueAndIsActiveTrue();
}
