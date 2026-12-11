package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface UserFishingInventoryRepository extends JpaRepository<UserFishingInventory, Long> {
    List<UserFishingInventory> findByUserIdOrderByFishCodeAsc(Long userId);
    Optional<UserFishingInventory> findByUserIdAndFishCode(Long userId, String fishCode);
}
