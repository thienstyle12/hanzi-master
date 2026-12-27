-- Keep inventory and individual catch IDs intact, including placed decorations.
-- total_caught already includes both variants.
WITH items AS (
    UPDATE user_fishing_inventory
    SET quantity = quantity + shiny_quantity,
        shiny_quantity = 0, shiny_total_caught = 0,
        min_length_cm = 0, max_length_cm = 0
    WHERE fish_code IN (
            'SEAWEED', 'EMPTY_SHELL', 'OLD_SANDAL', 'WHITE_CLAM', 'JADE_ABALONE',
            'MOON_PEARL', 'NINE_TAIL_ORB', 'HOLYY_PEARL',
            'RUBBER_DUCK', 'CATTAIL_REED', 'SUNSET_CRYSTAL_CLAM',
            'H2_MOSS_BRANCH', 'H2_RIVER_PEBBLE', 'H2_DRIFT_LEAF', 'H2_RIVER_MUSSEL',
            'H2_EMERALD_PEARL', 'H2_HOLYY_JADE_SEAL',
            'H2_RAIN_BOOT', 'H2_WOODEN_CUP', 'H2_MOSS_AMMONITE',
            'H3_KELP_RIBBON', 'H3_CORAL_SHARD', 'H3_CONCH_EMPTY', 'H3_ANCHOR_RUSTY',
            'H3_PEARL_OYSTER', 'H3_TRIDENT_PEARL', 'H3_HOLYY_OCEAN_CROWN',
            'H3_SHIP_WHEEL', 'H3_SUNKEN_BARREL', 'H3_SNORKEL_MASK', 'H3_DIVING_HELMET'
    )
    RETURNING id
)
UPDATE user_fishing_catches
SET length_cm = NULL, is_shiny = FALSE
WHERE inventory_id IN (SELECT id FROM items);

-- Aquarium lengths are non-null. Zero represents a decoration.
UPDATE user_aquarium_slots SET length_cm = 0, is_shiny = FALSE
WHERE slot_type = 'ITEM';
