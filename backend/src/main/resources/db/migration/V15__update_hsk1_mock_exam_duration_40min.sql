-- Update HSK 1 ver 3.0 Mock Exam duration to official 40 minutes:
-- Listening: 15 minutes (900s) + Reading: 25 minutes (1500s) = 40 minutes (2400s)

ALTER TABLE mock_exams
    ALTER COLUMN listening_duration_sec SET DEFAULT 900,
    ALTER COLUMN reading_duration_sec SET DEFAULT 1500;

UPDATE mock_exams
SET listening_duration_sec = 900,
    reading_duration_sec = 1500
WHERE hsk_level = 'HSK1_V3';

UPDATE mock_exams
SET description = 'Đề chuẩn 40 câu đầy đủ 8 dạng bài HSK 1 phiên bản 3.0 (tổng 40 phút: Nghe 20 câu / 15 phút đọc 2 lần + Đọc 20 câu / 25 phút gồm dạng nghe câu hỏi chọn đáp án & đọc hiểu có dấu ★), phủ trọn từ vựng 3.0 như 超市, 火车, 包子, 牛奶, 起床, 上班, 看病.'
WHERE code = 'HSK1_V3_MOCK_01';
