-- Deliver to existing accounts, including those with an active session before deployment.
INSERT INTO user_mail (user_id, code, title, body, sent_date, reward_coins, expires_at)
SELECT u.id, 'NEW_YEAR_2027', 'Chúc mừng năm mới 2027!',
       'Holyy chúc bạn năm mới nhiều niềm vui, học thêm thật nhiều chữ Hán và tự tin nói tiếng Trung mỗi ngày!',
       DATE '2027-01-01', 1000, TIMESTAMPTZ '2027-01-04 00:00:00+07'
FROM users u
WHERE NOW() < TIMESTAMPTZ '2027-01-04 00:00:00+07'
ON CONFLICT (user_id, code) DO NOTHING;
