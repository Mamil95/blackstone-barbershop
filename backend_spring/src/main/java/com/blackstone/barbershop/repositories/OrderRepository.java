package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.Order;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.stereotype.Repository;
import java.util.List;
import java.util.Optional;

@Repository
public interface OrderRepository extends JpaRepository<Order, Long> {
    Optional<Order> findByOrderCode(String orderCode);

    @EntityGraph(attributePaths = {"customer", "barber", "barber.user", "orderItems", "orderItems.service"})
    Optional<Order> findWithDetailsById(Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM Order o WHERE o.orderCode = :orderCode")
    Optional<Order> findByOrderCodeForUpdate(@Param("orderCode") String orderCode);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("SELECT o FROM Order o WHERE o.id = :id")
    Optional<Order> findByIdForUpdate(@Param("id") Long id);

    List<Order> findByCustomerIdOrderByCreatedAtDesc(Long customerId);

    List<Order> findByBarberIdOrderByCreatedAtDesc(Long barberId);

    @EntityGraph(attributePaths = {"customer", "barber", "barber.user", "orderItems", "orderItems.service"})
    @Query("SELECT o FROM Order o WHERE o.barber.id = :barberId AND o.orderStatus IN ('BARBER_ASSIGNED', 'ON_THE_WAY', 'ARRIVED', 'IN_PROGRESS') ORDER BY o.createdAt DESC")
    List<Order> findActiveOrdersForBarber(@Param("barberId") Long barberId);

    @Query("SELECT o FROM Order o WHERE o.customer.id = :customerId AND o.orderStatus IN ('PENDING_PAYMENT', 'PAID', 'BARBER_ASSIGNED', 'ON_THE_WAY', 'ARRIVED', 'IN_PROGRESS') ORDER BY o.createdAt DESC")
    List<Order> findActiveOrdersForCustomer(@Param("customerId") Long customerId);
}
