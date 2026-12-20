CREATE TABLE user_fishing_catches (
    id BIGSERIAL PRIMARY KEY,
    inventory_id BIGINT NOT NULL REFERENCES user_fishing_inventory(id) ON DELETE CASCADE,
    length_cm INT,
    is_shiny BOOLEAN NOT NULL DEFAULT FALSE,
    caught_at TIMESTAMPTZ
);

CREATE INDEX idx_fishing_catches_inventory ON user_fishing_catches(inventory_id, is_shiny, id);

-- Older inventory rows only recorded a historical range, so individual lengths are unknown.
INSERT INTO user_fishing_catches (inventory_id, is_shiny)
SELECT i.id, FALSE FROM user_fishing_inventory i
CROSS JOIN LATERAL generate_series(1, i.quantity) AS n;
INSERT INTO user_fishing_catches (inventory_id, is_shiny)
SELECT i.id, TRUE FROM user_fishing_inventory i
CROSS JOIN LATERAL generate_series(1, i.shiny_quantity) AS n;

ALTER TABLE user_aquarium_slots ADD COLUMN fishing_catch_id BIGINT
    REFERENCES user_fishing_catches(id) ON DELETE SET NULL;

WITH numbered_slots AS (
    SELECT s.id, s.user_id, s.fish_code, s.is_shiny,
           row_number() OVER (PARTITION BY s.user_id, s.fish_code, s.is_shiny ORDER BY s.slot_type, s.slot_index) AS n
    FROM user_aquarium_slots s
), numbered_catches AS (
    SELECT c.id, i.user_id, i.fish_code, c.is_shiny,
           row_number() OVER (PARTITION BY i.user_id, i.fish_code, c.is_shiny ORDER BY c.id) AS n
    FROM user_fishing_catches c JOIN user_fishing_inventory i ON i.id = c.inventory_id
)
UPDATE user_aquarium_slots s SET fishing_catch_id = c.id
FROM numbered_slots ns JOIN numbered_catches c
  ON c.user_id = ns.user_id AND c.fish_code = ns.fish_code AND c.is_shiny = ns.is_shiny AND c.n = ns.n
WHERE s.id = ns.id;

CREATE UNIQUE INDEX idx_aquarium_fishing_catch ON user_aquarium_slots(fishing_catch_id)
    WHERE fishing_catch_id IS NOT NULL;
