package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UserFishingCatchRepository extends JpaRepository<UserFishingCatch, Long> {
    List<UserFishingCatch> findByInventoryIdOrderByIdAsc(Long inventoryId);
}
