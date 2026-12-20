package com.hanzimaster.social;

import com.hanzimaster.economy.UserFishingInventory;
import org.junit.jupiter.api.Test;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;

class AquariumInventoryServiceTest {
    @Test
    void keepsOnlyCurrentlyOwnedCopiesOfEachVariant() {
        UserFishingInventory shell = new UserFishingInventory();
        shell.setFishCode("EMPTY_SHELL");
        shell.setQuantity(1);
        shell.setShinyQuantity(1);
        shell.setTotalCaught(10);

        UserFishingInventory sold = new UserFishingInventory();
        sold.setFishCode("RIVER_CARP");
        sold.setTotalCaught(3);

        UserAquariumSlot first = slot("EMPTY_SHELL", false);
        UserAquariumSlot extra = slot("EMPTY_SHELL", false);
        UserAquariumSlot shiny = slot("EMPTY_SHELL", true);
        UserAquariumSlot soldFish = slot("RIVER_CARP", false);

        assertEquals(List.of(first, shiny), AquariumInventoryService.ownedSlots(
                List.of(first, extra, shiny, soldFish), List.of(shell, sold)));
    }

    private static UserAquariumSlot slot(String code, boolean shiny) {
        UserAquariumSlot slot = new UserAquariumSlot();
        slot.setFishCode(code);
        slot.setShiny(shiny);
        return slot;
    }
}
