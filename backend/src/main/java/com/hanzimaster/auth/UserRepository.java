package com.hanzimaster.auth;

import org.springframework.data.jpa.repository.JpaRepository;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import java.util.List;
import java.util.Optional;

public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmailIgnoreCase(String email);
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<User> findLockedByEmailIgnoreCase(String email);
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<User> findLockedById(Long id);

    boolean existsByEmailIgnoreCase(String email);
    Optional<User> findByGoogleSub(String googleSub);
    List<User> findTop20ByDisplayNameContainingIgnoreCaseOrEmailContainingIgnoreCase(String displayName, String email);
}
