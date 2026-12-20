package com.hanzimaster.economy;

import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class FishingCatchInventory {
    private final UserFishingCatchRepository repository;

    // Older rows and imported inventories may only have aggregate quantities.
    public List<UserFishingCatch> ensureCatches(UserFishingInventory inventory) {
        List<UserFishingCatch> catches = new ArrayList<>(repository.findByInventoryIdOrderByIdAsc(inventory.getId()));
        for (boolean shiny : List.of(false, true)) {
            long existing = catches.stream().filter(c -> c.isShiny() == shiny).count();
            int expected = shiny ? inventory.getShinyQuantity() : inventory.getQuantity();
            for (long n = existing; n < expected; n++) {
                UserFishingCatch legacy = new UserFishingCatch();
                legacy.setInventory(inventory);
                legacy.setShiny(shiny);
                catches.add(repository.save(legacy));
            }
        }
        return catches;
    }

    public void updateLengthRange(UserFishingInventory inventory, List<UserFishingCatch> remaining) {
        if (remaining.isEmpty()) {
            inventory.setMinLengthCm(0);
            inventory.setMaxLengthCm(0);
            return;
        }
        // Legacy catches have no individual length. Preserve the historical range while any remain.
        boolean hasUnknown = remaining.stream().anyMatch(c -> c.getLengthCm() == null);
        int min = remaining.stream().map(UserFishingCatch::getLengthCm).filter(n -> n != null && n > 0)
                .mapToInt(Integer::intValue).min().orElse(0);
        int max = remaining.stream().map(UserFishingCatch::getLengthCm).filter(n -> n != null && n > 0)
                .mapToInt(Integer::intValue).max().orElse(0);
        if (hasUnknown) {
            min = min == 0 ? inventory.getMinLengthCm() : Math.min(min, inventory.getMinLengthCm() > 0 ? inventory.getMinLengthCm() : min);
            max = Math.max(max, inventory.getMaxLengthCm());
        }
        inventory.setMinLengthCm(min);
        inventory.setMaxLengthCm(max);
    }
}
