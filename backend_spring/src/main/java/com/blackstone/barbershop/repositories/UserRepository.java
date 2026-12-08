package com.blackstone.barbershop.repositories;

import com.blackstone.barbershop.models.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.Collection;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByPhoneNumber(String phoneNumber);
    Optional<User> findFirstByPhoneNumberIn(Collection<String> phoneNumbers);
    Optional<User> findByEmail(String email);
}
