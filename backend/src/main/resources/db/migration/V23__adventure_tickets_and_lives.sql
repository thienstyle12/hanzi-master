ALTER TABLE users ADD COLUMN dungeon_tickets integer NOT NULL DEFAULT 0 CHECK (dungeon_tickets >= 0);
ALTER TABLE dungeon_sessions ADD COLUMN guest_hearts integer NOT NULL DEFAULT 3;
UPDATE dungeon_sessions SET guest_hearts = hearts;
UPDATE dungeon_sessions
SET host_energy = CASE WHEN mode = 'SOLO' THEN 300 ELSE host_energy + (300 - max_energy) END,
    guest_energy = guest_energy + (300 - max_energy), max_energy = 300
WHERE status IN ('IN_PROGRESS', 'WAITING');
