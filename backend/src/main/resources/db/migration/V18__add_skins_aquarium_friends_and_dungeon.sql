-- Migration V18: CS:GO-style Skin Roulette, Custom Avatars, Dynamic Aquarium (1m/3m/5m), Friends & Dungeon Co-op

ALTER TABLE users
    ADD COLUMN IF NOT EXISTS skin_keys INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS premium_bait INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS equipped_skin_code VARCHAR(64),
    ADD COLUMN IF NOT EXISTS aquarium_tier VARCHAR(20) NOT NULL DEFAULT 'SMALL';

ALTER TABLE user_fishing_inventory
    ADD COLUMN IF NOT EXISTS min_length_cm INT NOT NULL DEFAULT 0,
    ADD COLUMN IF NOT EXISTS max_length_cm INT NOT NULL DEFAULT 0;

CREATE TABLE IF NOT EXISTS user_skins (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    skin_code VARCHAR(64) NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    obtained_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, skin_code)
);

CREATE INDEX IF NOT EXISTS idx_user_skins_user_id ON user_skins (user_id);

CREATE TABLE IF NOT EXISTS user_aquarium_slots (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    slot_type VARCHAR(20) NOT NULL,
    slot_index INT NOT NULL,
    fish_code VARCHAR(50) NOT NULL,
    length_cm INT NOT NULL DEFAULT 30,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, slot_type, slot_index)
);

CREATE INDEX IF NOT EXISTS idx_user_aquarium_user_id ON user_aquarium_slots (user_id);

CREATE TABLE IF NOT EXISTS friendships (
    id BIGSERIAL PRIMARY KEY,
    requester_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    addressee_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (requester_id, addressee_id)
);

CREATE INDEX IF NOT EXISTS idx_friendships_requester ON friendships (requester_id);
CREATE INDEX IF NOT EXISTS idx_friendships_addressee ON friendships (addressee_id);

CREATE TABLE IF NOT EXISTS dungeon_sessions (
    id BIGSERIAL PRIMARY KEY,
    room_code VARCHAR(16) NOT NULL UNIQUE,
    mode VARCHAR(16) NOT NULL,
    hsk_level VARCHAR(16) NOT NULL,
    status VARCHAR(24) NOT NULL,
    rows_count INT NOT NULL,
    cols_count INT NOT NULL,
    host_user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    guest_user_id BIGINT REFERENCES users(id) ON DELETE SET NULL,
    hearts INT NOT NULL DEFAULT 3,
    max_hearts INT NOT NULL DEFAULT 3,
    host_energy INT NOT NULL DEFAULT 0,
    guest_energy INT NOT NULL DEFAULT 0,
    max_energy INT NOT NULL DEFAULT 200,
    host_row INT NOT NULL DEFAULT 0,
    host_col INT NOT NULL DEFAULT 0,
    guest_row INT NOT NULL DEFAULT 0,
    guest_col INT NOT NULL DEFAULT 0,
    state_json TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_dungeon_sessions_host ON dungeon_sessions (host_user_id);
CREATE INDEX IF NOT EXISTS idx_dungeon_sessions_guest ON dungeon_sessions (guest_user_id);
