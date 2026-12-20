package com.hanzimaster.social;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface UserAquariumSlotRepository extends JpaRepository<UserAquariumSlot, Long> {
    List<UserAquariumSlot> findByUserIdOrderBySlotTypeAscSlotIndexAsc(Long userId);
    Optional<UserAquariumSlot> findByUserIdAndSlotTypeAndSlotIndex(Long userId, String slotType, int slotIndex);
    List<UserAquariumSlot> findByFishingCatchIdIn(List<Long> fishingCatchIds);
}
