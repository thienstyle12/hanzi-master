CREATE TABLE user_mail (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    code VARCHAR(60) NOT NULL,
    title VARCHAR(120) NOT NULL,
    body VARCHAR(500) NOT NULL,
    sent_date DATE NOT NULL,
    reward_coins INTEGER NOT NULL CHECK (reward_coins > 0),
    expires_at TIMESTAMPTZ NOT NULL,
    claimed_at TIMESTAMPTZ,
    UNIQUE (user_id, code)
);

-- Include earlier sign-ins only while the gift is still available.
-- DAILY_LOGIN is recorded on authenticated visits, independently of claiming the quest.
INSERT INTO user_mail (user_id, code, title, body, sent_date, reward_coins, expires_at)
SELECT u.id, 'LOGIN_20261228', 'Quà đăng nhập 28/12',
       'Cảm ơn bạn đã ghé Holyy ngày 28/12/2026. Chúc bạn học thật vui!',
       DATE '2026-12-28', 10000, TIMESTAMPTZ '2026-12-29 00:00:00+07'
FROM users u
WHERE NOW() < TIMESTAMPTZ '2026-12-29 00:00:00+07' AND (EXISTS (
    SELECT 1 FROM user_daily_quests q
    WHERE q.user_id = u.id AND q.quest_date = DATE '2026-12-28'
      AND q.quest_code = 'DAILY_LOGIN' AND q.progress >= 1
) OR (u.auth_provider = 'GOOGLE'
      AND u.created_at >= TIMESTAMPTZ '2026-12-28 00:00:00+07'
      AND u.created_at < TIMESTAMPTZ '2026-12-29 00:00:00+07'));
