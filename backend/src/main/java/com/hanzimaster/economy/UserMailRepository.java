package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

public interface UserMailRepository extends JpaRepository<UserMail, Long> {
    boolean existsByUserIdAndCode(Long userId, String code);
    List<UserMail> findByUserIdOrderByIdDesc(Long userId);
    Optional<UserMail> findByIdAndUserId(Long id, Long userId);
}
