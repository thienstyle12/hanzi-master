-- V14: Weekly 7-Day Check-in Streak & Daily Quest Milestone Chests

ALTER TABLE users ADD COLUMN IF NOT EXISTS weekly_checkin_day INT NOT NULL DEFAULT 0;
ALTER TABLE users ADD COLUMN IF NOT EXISTS last_weekly_checkin_date DATE;

CREATE TABLE IF NOT EXISTS user_daily_milestones (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    milestone_date DATE NOT NULL,
    milestone_code VARCHAR(30) NOT NULL,
    reward_coins INT NOT NULL DEFAULT 0,
    reward_bait INT NOT NULL DEFAULT 0,
    claimed_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE (user_id, milestone_date, milestone_code)
);

CREATE INDEX IF NOT EXISTS idx_daily_milestones_user_date ON user_daily_milestones(user_id, milestone_date);
