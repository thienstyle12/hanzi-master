CREATE TABLE dungeon_hidden_invites (
    session_id BIGINT NOT NULL REFERENCES dungeon_sessions(id) ON DELETE CASCADE,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    PRIMARY KEY (session_id, user_id)
);

-- Preserve the energy each player has already spent.
UPDATE dungeon_sessions
SET host_energy = host_energy + 150, guest_energy = guest_energy + 150, max_energy = 450
WHERE mode = 'COOP' AND status IN ('WAITING', 'IN_PROGRESS') AND max_energy = 300;
