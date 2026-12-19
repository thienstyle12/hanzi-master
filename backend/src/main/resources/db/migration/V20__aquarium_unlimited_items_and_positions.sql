-- Migration V20: Unlimited aquarium decorative items with free 2D drag-and-drop coordinates

ALTER TABLE user_aquarium_slots
    ADD COLUMN IF NOT EXISTS pos_x DOUBLE PRECISION,
    ADD COLUMN IF NOT EXISTS pos_y DOUBLE PRECISION;
