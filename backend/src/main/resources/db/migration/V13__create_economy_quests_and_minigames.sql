-- V13: Holyy Coin Economy, Lesson Unlocking, Daily Quests & Minigames (Fishing + Archery)

ALTER TABLE users ADD COLUMN IF NOT EXISTS coins INT NOT NULL DEFAULT 60;
ALTER TABLE users ADD COLUMN IF NOT EXISTS fishing_bait INT NOT NULL DEFAULT 3;

CREATE TABLE IF NOT EXISTS user_unlocked_lessons (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    lesson_id BIGINT NOT NULL REFERENCES lessons(id) ON DELETE CASCADE,
    cost_coins INT NOT NULL DEFAULT 100,
    unlocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, lesson_id)
);

CREATE TABLE IF NOT EXISTS user_daily_quests (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    quest_date DATE NOT NULL,
    quest_code VARCHAR(40) NOT NULL,
    progress INT NOT NULL DEFAULT 0,
    target INT NOT NULL,
    reward_coins INT NOT NULL,
    claimed BOOLEAN NOT NULL DEFAULT FALSE,
    claimed_at TIMESTAMPTZ,
    UNIQUE (user_id, quest_date, quest_code)
);

CREATE TABLE IF NOT EXISTS user_fishing_inventory (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    fish_code VARCHAR(50) NOT NULL,
    quantity INT NOT NULL DEFAULT 0,
    total_caught INT NOT NULL DEFAULT 0,
    first_caught_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_caught_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, fish_code)
);

CREATE TABLE IF NOT EXISTS coin_transactions (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    delta INT NOT NULL,
    reason VARCHAR(60) NOT NULL,
    note VARCHAR(255),
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_unlocked_user_lesson ON user_unlocked_lessons(user_id, lesson_id);
CREATE INDEX IF NOT EXISTS idx_quests_user_date ON user_daily_quests(user_id, quest_date);
CREATE INDEX IF NOT EXISTS idx_fishing_inv_user ON user_fishing_inventory(user_id);
CREATE INDEX IF NOT EXISTS idx_coin_tx_user_created ON coin_transactions(user_id, created_at DESC);
