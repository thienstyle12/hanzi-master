-- Migration V19: Shiny Fish variants (1%) and Lucky Wheel Luck Potion (2x SUPER_RARE & MYTHIC for 5 min)

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS luck_potions INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS luck_buff_expires_at TIMESTAMPTZ;

ALTER TABLE user_fishing_inventory
    ADD COLUMN IF NOT EXISTS shiny_quantity INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS shiny_total_caught INT NOT NULL DEFAULT 0;

ALTER TABLE user_aquarium_slots
    ADD COLUMN IF NOT EXISTS is_shiny BOOLEAN NOT NULL DEFAULT FALSE;
