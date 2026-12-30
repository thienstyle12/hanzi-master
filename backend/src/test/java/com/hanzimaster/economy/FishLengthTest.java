package com.hanzimaster.economy;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.*;

class FishLengthTest {
    @Test
    void catchesAcrossAllMapsRespectRarityAndItemsHaveNoLength() {
        for (var spec : FishCatalog.all()) {
            if (FishCatalog.isItem(spec.code())) {
                assertNull(FishCatalog.rollLengthCm(spec), spec.code());
                continue;
            }
            for (int i = 0; i < 100; i++) {
                int cm = FishCatalog.rollLengthCm(spec);
                boolean valid = switch (spec.rarity()) {
                    case JUNK -> cm >= 15 && cm <= 55;
                    case COMMON -> cm >= 30 && cm <= 80;
                    case RARE -> cm >= 50 && cm <= 150;
                    case SUPER_RARE, MYTHIC -> cm >= 25 && cm <= 360;
                };
                assertTrue(valid, () -> spec.code() + " " + cm + "cm");
            }
        }
    }
}
