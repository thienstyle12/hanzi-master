package com.hanzimaster.social;

import com.hanzimaster.economy.UserFishingInventory;
import com.hanzimaster.economy.UserFishingInventoryRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class AquariumInventoryService {
    private record Variant(String code, boolean shiny) {}

    private final UserAquariumSlotRepository slotRepository;
    private final UserFishingInventoryRepository inventoryRepository;

    // Slots are supplied in slot order, so earlier placements are kept first.
    static List<UserAquariumSlot> ownedSlots(List<UserAquariumSlot> slots, List<UserFishingInventory> inventory) {
        Map<Variant, Integer> remaining = new HashMap<>();
        for (UserFishingInventory row : inventory) {
            remaining.put(new Variant(row.getFishCode(), false), row.getQuantity());
            remaining.put(new Variant(row.getFishCode(), true), row.getShinyQuantity());
        }
        List<UserAquariumSlot> owned = new ArrayList<>();
        for (UserAquariumSlot slot : slots) {
            Variant key = new Variant(slot.getFishCode(), slot.isShiny());
            int count = remaining.getOrDefault(key, 0);
            if (count > 0) {
                owned.add(slot);
                remaining.put(key, count - 1);
            }
        }
        return owned;
    }

    public void removeUnownedSlots(Long userId) {
        List<UserAquariumSlot> slots = slotRepository.findByUserIdOrderBySlotTypeAscSlotIndexAsc(userId);
        List<UserAquariumSlot> owned = ownedSlots(slots, inventoryRepository.findByUserIdOrderByFishCodeAsc(userId));
        var retained = new HashSet<>(owned);
        slotRepository.deleteAll(slots.stream().filter(slot -> !retained.contains(slot)).toList());
    }

    public void removeSoldCatches(List<Long> catchIds) {
        if (!catchIds.isEmpty()) {
            slotRepository.deleteAll(slotRepository.findByFishingCatchIdIn(catchIds));
            slotRepository.flush();
        }
    }
}
