package com.hanzimaster.social;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface UserSkinRepository extends JpaRepository<UserSkin, Long> {
    List<UserSkin> findByUserId(Long userId);
    Optional<UserSkin> findByUserIdAndSkinCode(Long userId, String skinCode);
}
