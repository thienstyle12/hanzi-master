-- V10: HSK 1 ver 3.0 Capstone Mock Exams (40 questions x 8 parts per exam, 200 points max, pass >= 120)
-- Exam 1: Đề thi thử HSK 1 Chuẩn 3.0 — Đề số 01 (Tổng kết 300 từ)
-- Exam 2: Đề thi thử HSK 1 Chuẩn 3.0 — Đề số 02 (Tăng tốc phản xạ Nghe–Đọc)

CREATE TABLE IF NOT EXISTS mock_exams (
    id BIGSERIAL PRIMARY KEY,
    code VARCHAR(60) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    hsk_level VARCHAR(20) NOT NULL DEFAULT 'HSK1_V3',
    description TEXT,
    listening_duration_sec INT NOT NULL DEFAULT 720,
    reading_duration_sec INT NOT NULL DEFAULT 1080,
    total_questions INT NOT NULL DEFAULT 40,
    pass_score INT NOT NULL DEFAULT 120,
    order_index INT NOT NULL DEFAULT 1,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS mock_exam_questions (
    id BIGSERIAL PRIMARY KEY,
    exam_id BIGINT NOT NULL REFERENCES mock_exams(id) ON DELETE CASCADE,
    question_number INT NOT NULL,
    section VARCHAR(20) NOT NULL CHECK (section IN ('LISTENING', 'READING')),
    part_number INT NOT NULL,
    part_title VARCHAR(200) NOT NULL,
    question_type VARCHAR(30) NOT NULL CHECK (question_type IN ('TRUE_FALSE', 'MULTIPLE_CHOICE', 'STAR_QA', 'CLOZE')),
    audio_script_zh TEXT,
    audio_script_pinyin TEXT,
    prompt_zh TEXT,
    prompt_pinyin TEXT,
    visual_scene_json JSONB,
    options_json JSONB NOT NULL DEFAULT '[]'::jsonb,
    correct_answer VARCHAR(40) NOT NULL,
    explanation_vi TEXT NOT NULL,
    points INT NOT NULL DEFAULT 5,
    UNIQUE (exam_id, question_number)
);

CREATE TABLE IF NOT EXISTS mock_exam_attempts (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT REFERENCES users(id) ON DELETE CASCADE,
    exam_id BIGINT NOT NULL REFERENCES mock_exams(id) ON DELETE CASCADE,
    listening_score INT NOT NULL,
    reading_score INT NOT NULL,
    total_score INT NOT NULL,
    passed BOOLEAN NOT NULL,
    correct_count INT NOT NULL,
    total_questions INT NOT NULL,
    duration_seconds INT NOT NULL DEFAULT 0,
    answers_json JSONB NOT NULL DEFAULT '{}'::jsonb,
    submitted_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_mock_exam_attempts_user_exam
    ON mock_exam_attempts (user_id, exam_id, submitted_at DESC);

-- Upsert 2 official-format HSK 1 ver 3.0 Mock Exams
INSERT INTO mock_exams (code, title, hsk_level, description, listening_duration_sec, reading_duration_sec, total_questions, pass_score, order_index)
VALUES
    ('HSK1_V3_MOCK_01',
     'Đề thi thử HSK 1 Chuẩn 3.0 — Đề số 01 (Tổng kết 300 từ)',
     'HSK1_V3',
     'Đề chuẩn 40 câu đầy đủ 8 dạng bài HSK 1 phiên bản 3.0 (Nghe 20 câu / 12 phút đọc 2 lần + Đọc 20 câu / 18 phút gồm dạng nghe câu hỏi chọn đáp án & đọc hiểu có dấu ★), phủ trọn từ vựng 3.0 như 超市, 火车, 包子, 牛奶, 起床, 上班, 看病.',
     720, 1080, 40, 120, 1),
    ('HSK1_V3_MOCK_02',
     'Đề thi thử HSK 1 Chuẩn 3.0 — Đề số 02 (Tăng tốc phản xạ Nghe–Đọc)',
     'HSK1_V3',
     'Bộ đề thứ 2 kiểm tra toàn diện phản xạ nghe hội thoại, đọc hiểu đời sống, thời gian biểu, mua sắm, trường học (小学/中学/大学) và thời tiết (下雪/下雨) theo chuẩn 200 điểm HSK 1 ver 3.0.',
     720, 1080, 40, 120, 2)
ON CONFLICT (code) DO UPDATE SET
    title = EXCLUDED.title,
    hsk_level = EXCLUDED.hsk_level,
    description = EXCLUDED.description,
    listening_duration_sec = EXCLUDED.listening_duration_sec,
    reading_duration_sec = EXCLUDED.reading_duration_sec,
    total_questions = EXCLUDED.total_questions,
    pass_score = EXCLUDED.pass_score,
    order_index = EXCLUDED.order_index;

-- Clear prior questions for idempotency
DELETE FROM mock_exam_questions
WHERE exam_id IN (SELECT id FROM mock_exams WHERE code IN ('HSK1_V3_MOCK_01', 'HSK1_V3_MOCK_02'));

-- ============================================================================
-- EXAM 1 QUESTIONS (HSK1_V3_MOCK_01: Questions 1..40)
-- ============================================================================
INSERT INTO mock_exam_questions (
    exam_id, question_number, section, part_number, part_title, question_type,
    audio_script_zh, audio_script_pinyin, prompt_zh, prompt_pinyin,
    visual_scene_json, options_json, correct_answer, explanation_vi, points
)
VALUES
    -- LISTENING PART 1 (Q1-5: TRUE_FALSE)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 1, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '男：哥哥每天早上七点起床吃早饭。', 'Nán: Gēge měitiān zǎoshang qī diǎn qǐchuáng chī zǎofàn.', NULL, NULL,
     '{"emoji":"🛏️⏰🌅","captionVi":"Anh trai thức dậy trên giường lúc 7 giờ sáng","tagZh":"7:00 早上"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', 'Câu nghe nói "哥哥早上七点起床吃早饭" (Anh trai 7 giờ sáng thức dậy ăn sáng), khớp hoàn toàn với hình minh họa lúc 7:00 sáng thức dậy → chọn Đúng (TRUE).', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 2, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '女：今天外边下大雨了，不能去外边玩了。', 'Nǚ: Jīntiān wàibian xià dà yǔ le, bù néng qù wàibian wán le.', NULL, NULL,
     '{"emoji":"❄️☃️🧣","captionVi":"Tuyết rơi trắng ngoài trời, người đi đường mặc áo dày","tagZh":"下雪"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'FALSE', 'Audio nhắc tới "下大雨" (mưa to), còn hình minh họa là cảnh "下雪" (tuyết rơi) → không khớp → chọn Sai (FALSE).', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 3, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '男：桌子上有一个杯子和两本汉语书。', 'Nán: Zhuōzi shàng yǒu yí gè bēizi hé liǎng běn Hànyǔ shū.', NULL, NULL,
     '{"emoji":"☕📚📚","captionVi":"Trên bàn có 1 chiếc cốc và 2 quyển sách tiếng Hán","tagZh":"桌子"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', 'Từ khóa "桌子上有杯子和两本书" (trên bàn có cốc và 2 quyển sách) khớp hoàn toàn với hình → chọn Đúng (TRUE).', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 4, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '女：他生病了，医生说要多喝水，在家休息。', 'Nǚ: Tā shēngbìng le, yīshēng shuō yào duō hē shuǐ, zài jiā xiūxi.', NULL, NULL,
     '{"emoji":"🩺🏥💊","captionVi":"Bác sĩ đang khám bệnh tại bệnh viện","tagZh":"看病"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', 'Audio nhắc "生病", "医生" (bị ốm, bác sĩ khám và dặn uống nước nghỉ ngơi), khớp với cảnh khám bệnh → chọn Đúng (TRUE).', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 5, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '男：姐姐上午坐飞机去北京了。', 'Nán: Jiějie shàngwǔ zuò fēijī qù Běijīng le.', NULL, NULL,
     '{"emoji":"🚆🛤️🏔️","captionVi":"Đoàn tàu hỏa đang chạy tới nhà ga","tagZh":"火车"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'FALSE', 'Audio nói đi bằng "坐飞机" (máy bay), còn hình là "火车" (tàu hỏa) → chọn Sai (FALSE).', 5),

    -- LISTENING PART 2 (Q6-10: MULTIPLE_CHOICE A/B/C)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 6, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '女：早上我喜欢吃一个鸡蛋，喝一杯热牛奶。', 'Nǚ: Zǎoshang wǒ xǐhuan chī yí gè jīdàn, hē yì bēi rè niúnǎi.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🥚🥛","labelVi":"Trứng gà và cốc sữa bò nóng","labelZh":"鸡蛋和牛奶"},{"key":"B","emoji":"🥟🍵","labelVi":"Đĩa sủi cảo và ấm trà","labelZh":"饺子和茶"},{"key":"C","emoji":"🍎🍌","labelVi":"Đĩa táo và hoa quả","labelZh":"水果"}]'::jsonb,
     'A', 'Chú ý hai từ vựng HSK 1 3.0 trọng tâm: "鸡蛋" (trứng gà) và "牛奶" (sữa bò) → đáp án A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 7, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '男：妹妹正在房间里唱歌呢！', 'Nán: Mèimei zhèngzài fángjiān lǐ chànggē ne!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"📺🛋️","labelVi":"Đang xem tivi ở phòng khách","labelZh":"看电视"},{"key":"B","emoji":"🎤🎶","labelVi":"Em gái đang hát trong phòng","labelZh":"唱歌"},{"key":"C","emoji":"📖🏫","labelVi":"Đang đọc sách ở thư viện","labelZh":"看书"}]'::jsonb,
     'B', '"正在...唱歌呢" nghĩa là đang hát bài hát → đáp án B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 8, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '女：昨天我在商店买了一件非常漂亮的衣服。', 'Nǚ: Zuótiān wǒ zài shāngdiàn mǎi le yí jiàn fēicháng piàoliang de yīfu.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"💻🖱️","labelVi":"Máy tính trên bàn làm việc","labelZh":"电脑"},{"key":"B","emoji":"📱📞","labelVi":"Gọi điện thoại di động","labelZh":"打电话"},{"key":"C","emoji":"👗🛍️","labelVi":"Chiếc áo/váy mới đẹp vừa mua","labelZh":"漂亮衣服"}]'::jsonb,
     'C', 'Từ khóa "买了一件...漂亮的衣服" (mua một chiếc quần áo đẹp) → đáp án C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 9, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '男：下午两点我开车去超市买水果和面包。', 'Nán: Xiàwǔ liǎng diǎn wǒ kāichē qù chāoshì mǎi shuǐguǒ hé miànbāo.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"📚🏪","labelVi":"Hiệu sách học sinh","labelZh":"书店"},{"key":"B","emoji":"🚗🛒","labelVi":"Lái xe đi siêu thị mua sắm","labelZh":"开车去超市"},{"key":"C","emoji":"🎬🍿","labelVi":"Rạp chiếu phim cuối tuần","labelZh":"电影院"}]'::jsonb,
     'B', 'Cụm "开车去超市" nghĩa là lái xe đi siêu thị → đáp án B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 10, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '女：我家有一只小猫和一只小狗，它们都在椅子下面。', 'Nǚ: Wǒ jiā yǒu yì zhī xiǎo māo hé yì zhī xiǎo gǒu, tāmen dōu zài yǐzi xiàmiàn.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🐱🐶🪑","labelVi":"Mèo nhỏ và chó nhỏ ở dưới ghế","labelZh":"猫和狗"},{"key":"B","emoji":"🚕🛣️","labelVi":"Xe taxi trên đường","labelZh":"出租车"},{"key":"C","emoji":"🍚🥣","labelVi":"Bát cơm nóng trên bàn","labelZh":"米饭"}]'::jsonb,
     'A', '"小猫" (mèo nhỏ), "小狗" (chó nhỏ) ở dưới ghế "椅子下面" → đáp án A.', 5),

    -- LISTENING PART 3 (Q11-15: Short Dialogue -> MULTIPLE_CHOICE A/B/C/D)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 11, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '男：请问，这个大包子多少钱？\n女：两块钱一个，很便宜！', 'Nán: Qǐngwèn, zhège dà bāozi duōshao qián? Nǚ: Liǎng kuài qián yí gè, hěn piányi!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🥟2️⃣","labelVi":"Bánh bao 2 tệ một cái","labelZh":"包子 2元"},{"key":"B","emoji":"🍜🔟","labelVi":"Mì sợi 10 tệ một bát","labelZh":"面条儿 10元"},{"key":"C","emoji":"🍎5️⃣","labelVi":"Táo 5 tệ một cân","labelZh":"苹果 5元"}]'::jsonb,
     'A', 'Người nam hỏi giá "大包子" (bánh bao to), người nữ trả lời "两块钱一个" (2 tệ một cái) → đáp án A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 12, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '女：我们几点去电影院看电影？\n男：现在六点半了，七点一刻见吧！', 'Nǚ: Wǒmen jǐ diǎn qù diànyǐngyuàn kàn diànyǐng? Nán: Xiànzài liù diǎn bàn le, qī diǎn yí kè jiàn ba!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🕕","labelVi":"6:30 gặp ở rạp","labelZh":"6:30"},{"key":"B","emoji":"🕖","labelVi":"7:15 gặp ở rạp chiếu phim","labelZh":"7:15"},{"key":"C","emoji":"🕗","labelVi":"8:00 mới bắt đầu","labelZh":"8:00"}]'::jsonb,
     'B', 'Cẩn thận bẫy giờ: 6 giờ rưỡi là hiện tại ("现在六点半"), còn giờ hẹn gặp là "七点一刻" (7 giờ 15 phút) → đáp án B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 13, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '男：你是小学生还是中学生？\n女：我十岁，是小学生！', 'Nán: Nǐ shì xiǎoxuéshēng hái shì zhōngxuéshēng? Nǚ: Wǒ shí suì, wǒ shì xiǎoxuéshēng!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🎒🧒","labelVi":"Học sinh tiểu học (10 tuổi)","labelZh":"小学生"},{"key":"B","emoji":"📖🧑‍🎓","labelVi":"Học sinh trung học","labelZh":"中学生"},{"key":"C","emoji":"🎓🏛️","labelVi":"Sinh viên đại học","labelZh":"大学生"}]'::jsonb,
     'A', 'Người nữ nói rõ "十岁，我是小学生" (10 tuổi, em là học sinh tiểu học) → đáp án A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 14, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '女：喂，你好！请问张先生在公司吗？\n男：他下午去医院看病了，不在公司。', 'Nǚ: Wèi, nǐ hǎo! Qǐngwèn Zhāng xiānsheng zài gōngsī ma? Nán: Tā xiàwǔ qù yīyuàn kànbìng le, bú zài gōngsī.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🏢💼","labelVi":"Đang làm việc ở công ty","labelZh":"在公司"},{"key":"B","emoji":"🏥🩺","labelVi":"Đang đi bệnh viện khám bệnh","labelZh":"在医院看病"},{"key":"C","emoji":"🏡🍲","labelVi":"Đang nấu cơm ở nhà","labelZh":"在家做饭"}]'::jsonb,
     'B', 'Người nam giải thích "他下午去医院看病了，不在公司" (ông ấy đi bệnh viện khám bệnh rồi, không ở công ty) → đáp án B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 15, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '男：你弟弟的房间里有什么？\n女：有一张小桌子和很多中文书，没有电视。', 'Nán: Nǐ dìdi de fángjiān lǐ yǒu shénme? Nǚ: Yǒu yí gè xiǎo zhuōzi hé hěn duō Zhōngwén shū, méiyǒu diànshì.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"📺🛋️","labelVi":"Chỉ có tivi lớn","labelZh":"只有电视"},{"key":"B","emoji":"📚🪑","labelVi":"Có bàn nhỏ và nhiều sách tiếng Trung","labelZh":"小桌子和中文书"},{"key":"C","emoji":"🚕📦","labelVi":"Có nhiều đồ mua sắm","labelZh":"很多东西"}]'::jsonb,
     'B', 'Trong phòng em trai có "小桌子" (bàn nhỏ) và "很多中文书" (nhiều sách tiếng Trung), không có tivi → đáp án B.', 5),

    -- LISTENING PART 4 (Q16-20: NEW HSK 1 3.0 FORMAT - Hear Dialogue + Question -> Choose Spoken Answer)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 16, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：书店在超市前面还是后面？\n女：书店在超市前面。\n问：超市在哪里？', 'Nán: Shūdiàn zài chāoshì qiánmiàn hái shì hòumiàn? Nǚ: Shūdiàn zài chāoshì qiánmiàn. Wèn: Chāoshì zài nǎlǐ?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"在书店后面","labelVi":"zài shūdiàn hòumiàn"},{"key":"B","labelZh":"在书店前面","labelVi":"zài shūdiàn qiánmiàn"},{"key":"C","labelZh":"在学校里面","labelVi":"zài xuéxiào lǐmiàn"}]'::jsonb,
     'A', 'Hiệu sách ở phía trước siêu thị (书店在超市前面), suy ra ngược lại **siêu thị ở phía sau hiệu sách** (在书店后面) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 17, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '女：老师，明天上午九点我们有汉语课吗？\n男：明天上午没有，明天下午两点上课。\n问：明天几点有汉语课？', 'Nǚ: Lǎoshī, míngtiān shàngwǔ jiǔ diǎn wǒmen yǒu Hànyǔ kè ma? Nán: Míngtiān shàngwǔ méiyǒu, míngtiān xiàwǔ liǎng diǎn shàngkè. Wèn: Míngtiān jǐ diǎn yǒu Hànyǔ kè?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"上午九点","labelVi":"shàngwǔ jiǔ diǎn"},{"key":"B","labelZh":"下午两点","labelVi":"xiàwǔ liǎng diǎn"},{"key":"C","labelZh":"晚上七点","labelVi":"wǎnshang qī diǎn"}]'::jsonb,
     'B', 'Thầy giáo nói buổi sáng mai không có tiết ("上午没有"), chiều mai 2 giờ mới vào học ("下午两点上课") → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 18, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：今天怎么有点儿冷？\n女：对呀，今天九度，你多穿一件衣服吧。\n问：今天天气怎么样？', 'Nán: Jīntiān zěnme yǒudiǎnr lěng? Nǚ: Duì ya, jīntiān jiǔ dù, nǐ duō chuān yí jiàn yīfu ba. Wèn: Jīntiān tiānqì zěnmeyàng?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"很热","labelVi":"hěn rè (rất nóng)"},{"key":"B","labelZh":"下雨了","labelVi":"xià yǔ le (mưa rồi)"},{"key":"C","labelZh":"有点儿冷","labelVi":"yǒudiǎnr lěng (hơi lạnh)"}]'::jsonb,
     'C', 'Câu mở đầu nhắc "有点儿冷" và khuyên mặc thêm 1 chiếc áo ("多穿一件衣服") → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 19, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '女：我家有五口人：爸爸、妈妈、哥哥、妹妹和我。\n问：她家有几口人？', 'Nǚ: Wǒ jiā yǒu wǔ kǒu rén: bàba, māma, gēge, mèimei hé wǒ. Wèn: Tā jiā yǒu jǐ kǒu rén?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"四口人","labelVi":"sì kǒu rén (4 người)"},{"key":"B","labelZh":"五口人","labelVi":"wǔ kǒu rén (5 người)"},{"key":"C","labelZh":"六口人","labelVi":"liù kǒu rén (6 người)"}]'::jsonb,
     'B', 'Cô ấy nói rõ "我家有五口人" (nhà tôi có 5 người) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 20, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：我的手机在哪里？你看见了吗？\n女：在桌子边上呢。\n问：男的在找什么？', 'Nán: Wǒ de shǒujī zài nǎlǐ? Nǐ kànjiàn le ma? Nǚ: Zài zhuōzi biān shàng ne. Wèn: Nán de zài zhǎo shénme?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"手机","labelVi":"shǒujī (điện thoại)"},{"key":"B","labelZh":"杯子","labelVi":"bēizi (cái cốc)"},{"key":"C","labelZh":"椅子","labelVi":"yǐzi (cái ghế)"}]'::jsonb,
     'A', 'Người nam hỏi "我的手机在哪里？" → anh ấy đang tìm điện thoại (手机) → A.', 5),

    -- READING PART 1 (Q21-25: TRUE_FALSE)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 21, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '面条儿', 'miàntiáor',
     '{"emoji":"🍜🥢","captionVi":"Tô mì sợi nóng bốc khói kèm đũa","tagZh":"Đồ ăn"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"面条儿" (miàntiáor) là mì sợi — khớp chính xác với hình minh họa → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 22, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '面包', 'miànbāo',
     '{"emoji":"🥟🥣","captionVi":"Đĩa sủi cảo luộc","tagZh":"Đồ ăn"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'FALSE', '"面包" (miànbāo) là bánh mì, nhưng hình là sủi cảo (饺子) → FALSE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 23, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '下雨', 'xià yǔ',
     '{"emoji":"🌧️☔","captionVi":"Trời đang đổ mưa rào, người cầm ô","tagZh":"Thời tiết"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"下雨" (xià yǔ) nghĩa là trời mưa — đúng với hình ảnh → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 24, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '医院', 'yīyuàn',
     '{"emoji":"🏫🎒","captionVi":"Ngôi trường học sinh tiểu học mang cặp tới lớp","tagZh":"Địa điểm"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'FALSE', '"医院" (yīyuàn) là bệnh viện, còn hình là trường học (学校/小学) → FALSE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 25, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '火车', 'huǒchē',
     '{"emoji":"🚆🚅","captionVi":"Tàu hỏa đang chạy trên đường ray","tagZh":"Phương tiện"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"火车" (huǒchē) là tàu hỏa — khớp với hình ảnh → TRUE.', 5),

    -- READING PART 2 (Q26-30: Read Sentence -> Match Scene A/B/C)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 26, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '晚上八点半，爸爸下班回家吃饭。', 'Wǎnshang bā diǎn bàn, bàba xiàbān huí jiā chī fàn.', NULL,
     '[{"key":"A","emoji":"🏢➡️🏡🍚","labelVi":"Bố tan làm 8:30 tối về nhà ăn cơm","labelZh":"下班回家"},{"key":"B","emoji":"🌅🛏️","labelVi":"Buổi sáng thức dậy đi học","labelZh":"早上起床"},{"key":"C","emoji":"🏥🤒","labelVi":"Đi bệnh viện khám bệnh","labelZh":"去医院"}]'::jsonb,
     'A', '"下班" là tan làm, "回家吃饭" là về nhà ăn cơm → tình huống A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 27, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '这些大苹果非常便宜，十元四个！', 'Zhèxiē dà píngguǒ fēicháng piányi, shí yuán sì gè!', NULL,
     '[{"key":"A","emoji":"🍎💰","labelVi":"Mua táo giá rẻ 10 tệ 4 quả","labelZh":"便宜苹果"},{"key":"B","emoji":"🐶🐱","labelVi":"Nuôi chó mèo trong nhà","labelZh":"小狗和小猫"},{"key":"C","emoji":"✈️☁️","labelVi":"Ngồi máy bay đi du lịch","labelZh":"坐飞机"}]'::jsonb,
     'A', 'Câu có "苹果" (táo), "便宜" (rẻ), "十元四个" (10 tệ 4 quả) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 28, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '这个小朋友今年七岁，喜欢读汉语书。', 'Zhège xiǎopéngyǒu jīnnián qī suì, xǐhuan dú Hànyǔ shū.', NULL,
     '[{"key":"A","emoji":"🎤🎶","labelVi":"Thanh niên đang hát trên sân khấu","labelZh":"唱歌"},{"key":"B","emoji":"👧📖","labelVi":"Bạn nhỏ 7 tuổi thích đọc sách tiếng Hán","labelZh":"看书的小朋友"},{"key":"C","emoji":"🚗🛒","labelVi":"Lái xe tới siêu thị lớn","labelZh":"去超市"}]'::jsonb,
     'B', '"小朋友" (bạn nhỏ), "七岁" (7 tuổi), "读汉语书" (đọc sách tiếng Hán) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 29, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '老师，您喝点儿热茶吧，休息一下！', 'Lǎoshī, nín hē diǎnr rè chá ba, xiūxi yíxià!', NULL,
     '[{"key":"A","emoji":"🍵🪑","labelVi":"Mời thầy/cô uống trà nóng nghỉ ngơi","labelZh":"喝茶休息"},{"key":"B","emoji":"❄️☃️","labelVi":"Trời tuyết rơi rất lạnh","labelZh":"下雪"},{"key":"C","emoji":"🍔🥤","labelVi":"Ăn bánh mì ở cửa hàng","labelZh":"吃面包"}]'::jsonb,
     'A', '"喝点儿热茶" (uống chút trà nóng) + "休息一下" (nghỉ ngơi một lát) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 30, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '今天中午爸爸做饭，他做了包子和鸡蛋。', 'Jīntiān zhōngwǔ bàba zuòfàn, tā zuò le bāozi hé jīdàn.', NULL,
     '[{"key":"A","emoji":"👨‍🍳🥟🥚","labelVi":"Bố trổ tài nấu bánh bao và trứng gà","labelZh":"做饭"},{"key":"B","emoji":"🎬💺","labelVi":"Xem phim ở rạp chiếu phim","labelZh":"电影院"},{"key":"C","emoji":"💻⌨️","labelVi":"Làm việc bằng máy tính","labelZh":"看电脑"}]'::jsonb,
     'A', 'Từ khóa "做饭" (nấu cơm), "包子" (bánh bao), "鸡蛋" (trứng gà) → A.', 5),

    -- READING PART 3 (Q31-35: Sentence Matching Q -> A)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 31, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '谢谢你的帮忙！', 'Xièxie nǐ de bāngmáng!', NULL,
     '[{"key":"A","labelZh":"对不起，我不知道。","labelVi":"Xin lỗi, tôi không biết."},{"key":"B","labelZh":"不客气！","labelVi":"Đừng khách sáo!"},{"key":"C","labelZh":"我在公司上班。","labelVi":"Tôi đi làm ở công ty."},{"key":"D","labelZh":"明天星期天。","labelVi":"Ngày mai là Chủ nhật."}]'::jsonb,
     'B', 'Lời cảm ơn "谢谢..." luôn được đáp lại bằng "不客气！" (Đừng khách khí / Không có gì) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 32, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '请问，你的汉语老师姓什么？', 'Qǐngwèn, nǐ de Hànyǔ lǎoshī xìng shénme?', NULL,
     '[{"key":"A","labelZh":"他今年三十岁。","labelVi":"Thầy ấy năm nay 30 tuổi."},{"key":"B","labelZh":"他在北京。","labelVi":"Thầy ấy ở Bắc Kinh."},{"key":"C","labelZh":"她姓王，叫王丽。","labelVi":"Cô ấy họ Vương, tên Vương Lệ."},{"key":"D","labelZh":"我有两本中文书。","labelVi":"Tôi có hai quyển sách tiếng Trung."}]'::jsonb,
     'C', 'Câu hỏi hỏi họ ("姓什么"), câu trả lời phải chứa họ ("姓王") → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 33, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '对不起，我今天有点儿事，不能和你去看电影了。', 'Duìbuqǐ, wǒ jīntiān yǒudiǎnr shì, bù néng hé nǐ qù kàn diànyǐng le.', NULL,
     '[{"key":"A","labelZh":"没事，我们明天再去吧！","labelVi":"Không sao đâu, mai chúng ta đi cũng được!"},{"key":"B","labelZh":"这件衣服三百元。","labelVi":"Chiếc áo này 300 tệ."},{"key":"C","labelZh":"非常好吃！","labelVi":"Vô cùng ngon!"},{"key":"D","labelZh":"我是大学生。","labelVi":"Tôi là sinh viên đại học."}]'::jsonb,
     'A', 'Khi bạn xin lỗi vì bận việc đột xuất ("对不起，我有点儿事"), đáp lại lịch sự bằng "没事..." (Không sao đâu) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 34, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '那只可爱的小狗是谁的？', 'Nà zhī kě''ài de xiǎo gǒu shì shéi de?', NULL,
     '[{"key":"A","labelZh":"它很喜欢吃水果。","labelVi":"Nó rất thích ăn hoa quả."},{"key":"B","labelZh":"现在五点半了。","labelVi":"Bây giờ là 5 giờ rưỡi."},{"key":"C","labelZh":"是左边那个女同学的。","labelVi":"Là của bạn học nữ bên trái kia."},{"key":"D","labelZh":"不要买太贵的。","labelVi":"Đừng mua cái đắt quá."}]'::jsonb,
     'C', 'Câu hỏi sở hữu với "谁的" (của ai?) → câu trả lời cũng kết thúc bằng cấu trúc sở hữu "是...同学的" → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 35, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '那个超市的东西贵不贵？', 'Nàge chāoshì de dōngxi guì bu guì?', NULL,
     '[{"key":"A","labelZh":"八点上课。","labelVi":"8 giờ vào lớp."},{"key":"B","labelZh":"不贵，那里非常便宜！","labelVi":"Không đắt, ở đó vô cùng rẻ!"},{"key":"C","labelZh":"他正在写汉字呢。","labelVi":"Anh ấy đang viết chữ Hán."},{"key":"D","labelZh":"早上好！","labelVi":"Chào buổi sáng!"}]'::jsonb,
     'B', 'Câu hỏi chính phản "贵不贵？" (đắt không?) → trả lời trực tiếp "不贵，非常便宜" → B.', 5),

    -- READING PART 4 (Q36-40: NEW HSK 1 3.0 STAR_QA & CLOZE)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 36, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '我弟弟早上七点去小学上课，我十点去大学图书馆读书。\n★ 谁在大学图书馆读书？', 'Wǒ dìdi zǎoshang qī diǎn qù xiǎoxué shàngkè, wǒ shí diǎn qù dàxué túshūguǎn dúshū.\n★ Shéi zài dàxué túshūguǎn dúshū?', NULL,
     '[{"key":"A","labelZh":"我","labelVi":"Tôi"},{"key":"B","labelZh":"弟弟","labelVi":"Em trai"},{"key":"C","labelZh":"老师","labelVi":"Thầy cô"}]'::jsonb,
     'A', 'Câu văn nói rõ "弟弟...去小学", còn "我十点去大学图书馆读书" → người đọc sách ở thư viện đại học là "我" (A).', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 37, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '去年九月她坐火车来北京住了一个月，明年她还要再来。\n★ 她去年是怎么来北京的？', 'Qùnián jiǔ yuè tā zuò huǒchē lái Běijīng zhù le yí gè yuè, míngnián tā hái yào zài lái.\n★ Tā qùnián shì zěnme lái Běijīng de?', NULL,
     '[{"key":"A","labelZh":"开车","labelVi":"Lái xe"},{"key":"B","labelZh":"坐飞机","labelVi":"Đi máy bay"},{"key":"C","labelZh":"坐火车","labelVi":"Đi tàu hỏa"}]'::jsonb,
     'C', 'Câu hỏi ★ "怎么来北京的" hỏi phương tiện di chuyển → đoạn văn nêu rõ "坐火车" → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 38, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '这些菜有的很好吃，有的有点儿贵。我们吃饺子和面条儿吧，只要三十元。\n★ 他们想吃什么？', 'Zhèxiē cài yǒude hǎochī, yǒude yǒudiǎnr guì. Wǒmen chī jiǎozi hé miàntiáor ba, zhǐyào sānshí yuán.\n★ Tāmen xiǎng chī shénme?', NULL,
     '[{"key":"A","labelZh":"包子和鸡蛋","labelVi":"Bánh bao và trứng gà"},{"key":"B","labelZh":"饺子和面条儿","labelVi":"Sủi cảo và mì sợi"},{"key":"C","labelZh":"面包和牛奶","labelVi":"Bánh mì và sữa bò"}]'::jsonb,
     'B', 'Câu thứ hai nói "我们吃饺子和面条儿吧" (chúng ta ăn sủi cảo và mì sợi nhé) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 39, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'CLOZE',
     NULL, NULL, '同学们，大家有什么____吗？可以问我！', 'Tóngxuémen, dàjiā yǒu shénme ____ ma? Kěyǐ wèn wǒ!', NULL,
     '[{"key":"A","labelZh":"问题","labelVi":"wèntí (câu hỏi / vấn đề)"},{"key":"B","labelZh":"小时","labelVi":"xiǎoshí (tiếng đồng hồ)"},{"key":"C","labelZh":"天气","labelVi":"tiānqì (thời tiết)"},{"key":"D","labelZh":"火车","labelVi":"huǒchē (tàu hỏa)"}]'::jsonb,
     'A', 'Cụm cố định trong lớp học "有什么问题吗？" (Có câu hỏi gì không? Có thể hỏi thầy/cô) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_01'), 40, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'CLOZE',
     NULL, NULL, '外边风很大，今天天气____冷，多穿一点儿衣服！', 'Wàibian fēng hěn dà, jīntiān tiānqì ____ lěng, duō chuān yìdiǎnr yīfu!', NULL,
     '[{"key":"A","labelZh":"一下","labelVi":"yíxià (một chút - sau động từ)"},{"key":"B","labelZh":"有点儿","labelVi":"yǒudiǎnr (hơi - trước tính từ)"},{"key":"C","labelZh":"一半","labelVi":"yíbàn (một nửa)"},{"key":"D","labelZh":"一些","labelVi":"yìxiē (một vài - trước danh từ)"}]'::jsonb,
     'B', 'Đứng trước tính từ "冷" (lạnh) để chỉ mức độ hơi/một chút phải dùng phó từ "有点儿" → B.', 5),


-- ============================================================================
-- EXAM 2 QUESTIONS (HSK1_V3_MOCK_02: Questions 1..40)
-- ============================================================================
    -- LISTENING PART 1 (Q1-5: TRUE_FALSE)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 1, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '女：周末我和男朋友一起去电影院看新电影。', 'Nǚ: Zhōumò wǒ hé nánpéngyou yìqǐ qù diànyǐngyuàn kàn xīn diànyǐng.', NULL, NULL,
     '{"emoji":"💑🎬🍿","captionVi":"Đôi bạn trẻ đi rạp chiếu phim cuối tuần","tagZh":"电影院"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', 'Khớp hoàn toàn với cảnh đôi bạn đi xem phim ở "电影院" (rạp chiếu phim) → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 2, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '男：现在太晚了，十二点半了，快睡觉吧！', 'Nán: Xiànzài tài wǎn le, shí''èr diǎn bàn le, kuài shuìjiào ba!', NULL, NULL,
     '{"emoji":"🌞🏃‍♂️🌅","captionVi":"Trời sáng rực lúc 7 giờ sáng, đang chạy bộ ngoài trời","tagZh":"早上"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'FALSE', 'Audio nói trời đã tối muộn 12 giờ rưỡi đêm đi ngủ, ngược với cảnh ban sáng 7 giờ mặt trời mọc → FALSE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 3, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '女：这家书店里有很多中文书和英文书。', 'Nǚ: Zhè jiā shūdiàn lǐ yǒu hěn duō Zhōngwén shū hé Yīngwén shū.', NULL, NULL,
     '{"emoji":"📚🏬📖","captionVi":"Giá sách đầy ắp sách trong hiệu sách","tagZh":"书店"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', '"书店" (hiệu sách) có nhiều sách — khớp với hình ảnh → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 4, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '男：中午十二点我们在饭店吃午饭。', 'Nán: Zhōngwǔ shí''èr diǎn wǒmen zài fàndiàn chī wǔfàn.', NULL, NULL,
     '{"emoji":"🍽️🍲🕛","captionVi":"Đồng hồ chỉ 12:00 trưa, mọi người ăn cơm tại nhà hàng","tagZh":"午饭"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'TRUE', '"中午十二点", "饭店", "吃午饭" đều khớp với ảnh minh họa → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 5, 'LISTENING', 1, 'Nghe Phần 1 · Phán đoán Đúng / Sai', 'TRUE_FALSE',
     '女：我的姐姐在医院工作，她是医生。', 'Nǚ: Wǒ de jiějie zài yīyuàn gōngzuò, tā shì yīshēng.', NULL, NULL,
     '{"emoji":"👩‍🏫📝🏫","captionVi":"Cô giáo đang viết chữ Hán trên bảng lớp học","tagZh":"老师"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng với tình huống"},{"key":"FALSE","labelVi":"Sai với tình huống"}]'::jsonb,
     'FALSE', 'Audio nói chị gái là bác sĩ (医生) ở bệnh viện, còn hình là cô giáo (老师) trên lớp → FALSE.', 5),

    -- LISTENING PART 2 (Q6-10)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 6, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '男：昨天北京下雪了，外边白白的真好看！', 'Nán: Zuótiān Běijīng xià xuě le, wàibian bái bái de zhēn hǎokàn!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"☀️🏖️","labelVi":"Trời nắng nóng gay gắt","labelZh":"热"},{"key":"B","emoji":"❄️☃️","labelVi":"Tuyết rơi trắng xóa rất đẹp","labelZh":"下雪"},{"key":"C","emoji":"💨🍂","labelVi":"Gió thổi ngoài đường","labelZh":"风"}]'::jsonb,
     'B', '"下雪了" (có tuyết rơi rồi) → đáp án B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 7, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '女：爸爸上午八点开车去公司上班。', 'Nǚ: Bàba shàngwǔ bā diǎn kāichē qù gōngsī shàngbān.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🚗🏢","labelVi":"Lái xe tới công ty đi làm lúc 8 giờ","labelZh":"去公司上班"},{"key":"B","emoji":"🛏️😴","labelVi":"Ngủ nướng trên giường","labelZh":"睡觉"},{"key":"C","emoji":"🛒🥖","labelVi":"Mua bánh mì ở siêu thị","labelZh":"买面包"}]'::jsonb,
     'A', '"开车去公司上班" nghĩa là lái xe đến công ty đi làm → đáp án A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 8, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '男：今天上午十点我给中国同学打电话。', 'Nán: Jīntiān shàngwǔ shí diǎn wǒ gěi Zhōngguó tóngxué dǎ diànhuà.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"✍️📄","labelVi":"Ngồi viết chữ Hán","labelZh":"写汉字"},{"key":"B","emoji":"📞🗣️","labelVi":"Đang gọi điện thoại cho bạn học","labelZh":"打电话"},{"key":"C","emoji":"🍵🪑","labelVi":"Ngồi uống trà trên ghế","labelZh":"喝茶"}]'::jsonb,
     'B', '"给...打电话" nghĩa là gọi điện thoại cho ai → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 9, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '女：哥哥和小朋友一起吃好吃的饺子。', 'Nǚ: Gēge hé xiǎopéngyǒu yìqǐ chī hǎochī de jiǎozi.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🥟😊","labelVi":"Ăn bánh sủi cảo ngon cùng bạn nhỏ","labelZh":"吃饺子"},{"key":"B","emoji":"💻📊","labelVi":"Làm việc trên máy tính","labelZh":"用电脑"},{"key":"C","emoji":"🚆🎫","labelVi":"Đi tàu hỏa về quê","labelZh":"坐火车"}]'::jsonb,
     'A', 'Từ khóa "吃...饺子" (ăn sủi cảo) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 10, 'LISTENING', 2, 'Nghe Phần 2 · Nghe câu chọn hình/tình huống', 'MULTIPLE_CHOICE',
     '男：妈妈在超市买了一些苹果和水果，只要三十元。', 'Nán: Māma zài chāoshì mǎi le yìxiē píngguǒ hé shuǐguǒ, zhǐyào sānshí yuán.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🍎🍌🛍️","labelVi":"Mua một ít táo và hoa quả hết 30 tệ","labelZh":"买水果"},{"key":"B","emoji":"👕👚","labelVi":"Mua hai chiếc áo khoác","labelZh":"买衣服"},{"key":"C","emoji":"📺🛋️","labelVi":"Xem tivi ở nhà","labelZh":"看电视"}]'::jsonb,
     'A', 'Audio nói "买了一些苹果和水果" (mua một ít táo và hoa quả) → A.', 5),

    -- LISTENING PART 3 (Q11-15)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 11, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '女：这个电脑多少钱？\n男：九百元。你买吗？', 'Nǚ: Zhège diànnǎo duōshao qián? Nán: Jiǔbǎi yuán. Nǐ mǎi ma?', NULL, NULL, NULL,
     '[{"key":"A","emoji":"💻9️⃣0️⃣0️⃣","labelVi":"Chiếc máy tính giá 900 tệ","labelZh":"900元"},{"key":"B","emoji":"💻9️⃣0️⃣","labelVi":"Chiếc máy tính giá 90 tệ","labelZh":"90元"},{"key":"C","emoji":"📱6️⃣0️⃣0️⃣","labelVi":"Điện thoại giá 600 tệ","labelZh":"600元"}]'::jsonb,
     'A', '"九百元" là chín trăm tệ (900 tệ) → đáp án A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 12, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '男：你听见外边谁在唱歌吗？\n女：是我妹妹，她每天晚上都在房间里唱歌。', 'Nán: Nǐ tīngjiàn wàibian shéi zài chànggē ma? Nǚ: Shì wǒ mèimei, tā měitiān wǎnshang dōu zài fángjiān lǐ chànggē.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🎤👧","labelVi":"Em gái đang hát trong phòng","labelZh":"妹妹唱歌"},{"key":"B","emoji":"📖👦","labelVi":"Em trai đang đọc sách","labelZh":"弟弟读书"},{"key":"C","emoji":"👨‍🍳👨","labelVi":"Bố đang nấu cơm","labelZh":"爸爸做饭"}]'::jsonb,
     'A', 'Người nữ trả lời "是我妹妹...在房间里唱歌" (là em gái đang hát trong phòng) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 13, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '女：先生，您好！请问您想喝茶还是喝水？\n男：请给我一杯热茶，谢谢！', 'Nǚ: Xiānsheng, nín hǎo! Qǐngwèn nín xiǎng hē chá hái shì hē shuǐ? Nán: Qǐng gěi wǒ yì bēi rè chá, xièxie!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"💧🥛","labelVi":"Uống nước lọc hoặc sữa bò","labelZh":"水 / 牛奶"},{"key":"B","emoji":"🍵🔥","labelVi":"Uống một cốc trà nóng","labelZh":"热茶"},{"key":"C","emoji":"🍜🥟","labelVi":"Ăn mì sợi và bánh bao","labelZh":"面条儿"}]'::jsonb,
     'B', 'Người nam gọi "请给我一杯热茶" (cho tôi một cốc trà nóng) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 14, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '男：星期日你有时间吗？我们去书店买中文书吧！\n女：星期日我上午有课，下午三点我去！', 'Nán: Xīngqīrì nǐ yǒu shíjiān ma? Wǒmen qù shūdiàn mǎi Zhōngwén shū ba! Nǚ: Xīngqīrì shàngwǔ wǒ yǒu kè, xiàwǔ sān diǎn wǒ qù!', NULL, NULL, NULL,
     '[{"key":"A","emoji":"📚🕒","labelVi":"Chiều Chủ nhật 3 giờ đi hiệu sách","labelZh":"星期日下午三点"},{"key":"B","emoji":"📚🕘","labelVi":"Sáng Chủ nhật 9 giờ đi hiệu sách","labelZh":"星期日上午九点"},{"key":"C","emoji":"🏥🕙","labelVi":"Sáng Chủ nhật đi bệnh viện","labelZh":"去医院"}]'::jsonb,
     'A', 'Chủ nhật buổi sáng có tiết học ("上午有课"), buổi chiều 3 giờ mới đi ("下午三点我去") → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 15, 'LISTENING', 3, 'Nghe Phần 3 · Nghe hội thoại chọn đáp án', 'MULTIPLE_CHOICE',
     '女：哥哥是大学生吗？\n男：是的，他在北京大学学习，妹妹是中学生。', 'Nǚ: Gēge shì dàxuéshēng ma? Nán: Shì de, tā zài Běijīng dàxué xuéxí, mèimei shì zhōngxuéshēng.', NULL, NULL, NULL,
     '[{"key":"A","emoji":"🎒","labelVi":"Anh trai là học sinh tiểu học","labelZh":"小学生"},{"key":"B","emoji":"🎓","labelVi":"Anh trai là sinh viên Đại học Bắc Kinh","labelZh":"北京大学大学生"},{"key":"C","emoji":"🚕","labelVi":"Anh trai lái xe taxi","labelZh":"开出租车"}]'::jsonb,
     'B', 'Câu trả lời khẳng định "是的，他在北京大学学习" → anh trai là sinh viên đại học Bắc Kinh → B.', 5),

    -- LISTENING PART 4 (Q16-20: NEW HSK 1 3.0 Q&A)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 16, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：这个汉字怎么读？我不知道。\n女：这个字读 "mài"，卖东西的 "卖"。\n问：男的问了什么问题？', 'Nán: Zhège Hànzì zěnme dú? Wǒ bù zhīdào. Nǚ: Zhège zì dú mài, mài dōngxi de mài. Wèn: Nán de wèn le shénme wèntí?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"这个字怎么写","labelVi":"Chữ này viết thế nào"},{"key":"B","labelZh":"这个字怎么读","labelVi":"Chữ này đọc thế nào"},{"key":"C","labelZh":"这个字是什么意思","labelVi":"Chữ này nghĩa là gì"}]'::jsonb,
     'B', 'Người nam hỏi trực tiếp "这个汉字怎么读？" (chữ Hán này đọc thế nào) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 17, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '女：爸爸早上吃了一半面包，妈妈吃了一半。\n问：谁吃了另一半面包？', 'Nǚ: Bàba zǎoshang chī le yíbàn miànbāo, māma chī le yíbàn. Wèn: Shéi chī le lìng yíbàn miànbāo?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"妈妈","labelVi":"māma (Mẹ)"},{"key":"B","labelZh":"弟弟","labelVi":"dìdi (Em trai)"},{"key":"C","labelZh":"妹妹","labelVi":"mèimei (Em gái)"}]'::jsonb,
     'A', 'Bố ăn một nửa bánh mì, "妈妈吃了一半" (mẹ ăn nửa còn lại) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 18, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：今天下午五点半我们下班，我们去超市买东西吧！\n女：好，我在超市那儿等你。\n问：他们几点下班？', 'Nán: Jīntiān xiàwǔ wǔ diǎn bàn wǒmen xiàbān, wǒmen qù chāoshì mǎi dōngxi ba! Nǚ: Hǎo, wǒ zài chāoshì nàr děng nǐ. Wèn: Tāmen jǐ diǎn xiàbān?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"下午五点","labelVi":"5 giờ chiều"},{"key":"B","labelZh":"下午五点半","labelVi":"5 giờ rưỡi chiều"},{"key":"C","labelZh":"下午六点","labelVi":"6 giờ chiều"}]'::jsonb,
     'B', 'Người nam nói rõ "今天下午五点半我们下班" (5:30 chiều chúng ta tan làm) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 19, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '女：我去年在越南学了六个月汉语，今年在中国学习。\n问：她去年在哪里学汉语？', 'Nǚ: Wǒ qùnián zài Yuènán xué le liù gè yuè Hànyǔ, jīnnián zài Zhōngguó xuéxí. Wèn: Tā qùnián zài nǎlǐ xué Hànyǔ?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"在中国","labelVi":"Ở Trung Quốc"},{"key":"B","labelZh":"在北京","labelVi":"Ở Bắc Kinh"},{"key":"C","labelZh":"在越南","labelVi":"Ở Việt Nam"}]'::jsonb,
     'C', 'Phân biệt mốc thời gian: NĂM NAY ở Trung Quốc, còn NĂM NGOÁI ("去年") là "在越南" → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 20, 'LISTENING', 4, 'Nghe Phần 4 · Dạng mới HSK 3.0: Nghe câu hỏi chọn đáp án', 'MULTIPLE_CHOICE',
     '男：请问，火车几点到北京？\n女：现在下午两点，火车两个小时后到。\n问：火车几点到北京？', 'Nán: Qǐngwèn, huǒchē jǐ diǎn dào Běijīng? Nǚ: Xiànzài xiàwǔ liǎng diǎn, huǒchē liǎng gè xiǎoshí hòu dào. Wèn: Huǒchē jǐ diǎn dào Běijīng?', NULL, NULL, NULL,
     '[{"key":"A","labelZh":"下午两点","labelVi":"2 giờ chiều"},{"key":"B","labelZh":"下午三点","labelVi":"3 giờ chiều"},{"key":"C","labelZh":"下午四点","labelVi":"4 giờ chiều"}]'::jsonb,
     'C', 'Câu tính giờ: hiện tại 2 giờ chiều ("现在下午两点"), tàu tới sau 2 tiếng ("两个小时后到") → 2 + 2 = 4 giờ chiều (下午四点) → C.', 5),

    -- READING PART 1 (Q21-25)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 21, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '包子', 'bāozi',
     '{"emoji":"🥟♨️","captionVi":"Xửng bánh bao nóng hổi buổi sáng","tagZh":"Bữa sáng"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"包子" (bāozi) là bánh bao — khớp với hình → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 22, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '小猫', 'xiǎo māo',
     '{"emoji":"🐶🦴","captionVi":"Chú chó con đang vẫy đuôi","tagZh":"Động vật"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'FALSE', '"小猫" là con mèo, hình vẽ là con chó (小狗) → FALSE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 23, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '电话', 'diànhuà',
     '{"emoji":"📞📱","captionVi":"Điện thoại đang đổ chuông gọi đến","tagZh":"Liên lạc"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"电话" (diànhuà) là điện thoại — khớp với hình → TRUE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 24, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '衣服', 'yīfu',
     '{"emoji":"🍎🍐🍌","captionVi":"Giỏ hoa quả tươi gồm táo, lê và chuối","tagZh":"Hoa quả"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'FALSE', '"衣服" là quần áo, còn hình là hoa quả (水果) → FALSE.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 25, 'READING', 1, 'Đọc Phần 1 · Đối chiếu từ & hình minh họa', 'TRUE_FALSE',
     NULL, NULL, '起床', 'qǐchuáng',
     '{"emoji":"🛏️🥱⏰","captionVi":"Thức dậy rời khỏi giường lúc chuông reo","tagZh":"Sinh hoạt"}'::jsonb,
     '[{"key":"TRUE","labelVi":"Đúng nghĩa"},{"key":"FALSE","labelVi":"Sai nghĩa"}]'::jsonb,
     'TRUE', '"起床" (qǐchuáng) nghĩa là thức dậy — đúng với hình ảnh → TRUE.', 5),

    -- READING PART 2 (Q26-30)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 26, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '他们正在房间里学习中文。', 'Tāmen zhèngzài fángjiān lǐ xuéxí Zhōngwén.', NULL,
     '[{"key":"A","emoji":"📖✍️","labelVi":"Mọi người đang học tiếng Trung trong phòng","labelZh":"学习中文"},{"key":"B","emoji":"✈️☁️","labelVi":"Đang bay trên bầu trời","labelZh":"坐飞机"},{"key":"C","emoji":"🤒💊","labelVi":"Đang nằm nghỉ vì bị ốm","labelZh":"生病休息"}]'::jsonb,
     'A', '"正在...学习中文" (đang học tiếng Trung) → tình huống A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 27, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '这家商店卖漂亮衣服，不卖书。', 'Zhè jiā shāngdiàn mài piàoliang yīfu, bú mài shū.', NULL,
     '[{"key":"A","emoji":"📚👓","labelVi":"Hiệu sách chuyên bán sách","labelZh":"书店"},{"key":"B","emoji":"👗🛍️","labelVi":"Cửa hàng bán quần áo đẹp","labelZh":"卖衣服"},{"key":"C","emoji":"🏥🩺","labelVi":"Bệnh viện khám bệnh","labelZh":"医院"}]'::jsonb,
     'B', 'Chú ý động từ "卖" (bán): bán quần áo đẹp, không bán sách → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 28, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '女士们，先生们，欢迎大家来北京玩儿！', 'Nǚshìmen, xiānshengmen, dàjiā hǎo, Běijīng hěn hǎowánr!', NULL,
     '[{"key":"A","emoji":"🎤👥🏮","labelVi":"Phát biểu chào mừng quý bà quý ông tới Bắc Kinh","labelZh":"女士们先生们"},{"key":"B","emoji":"😴🌙","labelVi":"Buổi đêm đi ngủ","labelZh":"睡觉"},{"key":"C","emoji":"🌧️🏠","labelVi":"Trời mưa ở nhà xem tivi","labelZh":"下雨看电视"}]'::jsonb,
     'A', '"女士们，先生们" (Thưa quý bà, quý ông) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 29, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '外边下大雪了，很冷，不要去外边玩！', 'Wàibian xià dà xuě le, hěn lěng, búyào qù wàibian wán!', NULL,
     '[{"key":"A","emoji":"❄️🚫🏡","labelVi":"Bên ngoài tuyết rơi lớn, dặn không ra ngoài","labelZh":"下雪冷"},{"key":"B","emoji":"🚕💼","labelVi":"Đi taxi tới công ty","labelZh":"坐出租车"},{"key":"C","emoji":"🎂🎉","labelVi":"Tổ chức sinh nhật","labelZh":"高兴"}]'::jsonb,
     'A', 'Câu có "下大雪" (tuyết rơi to) + "不要去外边" (đừng ra ngoài) → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 30, 'READING', 2, 'Đọc Phần 2 · Đọc câu chọn tình huống phù hợp', 'MULTIPLE_CHOICE',
     NULL, NULL, '这个杯子二百元，太贵了，不要买，我们去超市吧。', 'Zhège bēizi èrbǎi yuán, tài guì le, búyào mǎi, wǒmen qù chāoshì ba.', NULL,
     '[{"key":"A","emoji":"🍵💬","labelVi":"Thấy giá cốc quá đắt nên rủ đi siêu thị khác","labelZh":"太贵了去超市"},{"key":"B","emoji":"🐶💤","labelVi":"Chú chó ngủ dưới ghế","labelZh":"小狗睡觉"},{"key":"C","emoji":"🏫🔔","labelVi":"Chuông reo tan học","labelZh":"下课"}]'::jsonb,
     'A', '"太贵了，不要买，去超市" (Đắt quá đừng mua, qua siêu thị đi) → A.', 5),

    -- READING PART 3 (Q31-35)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 31, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '请问，你的电话号码是多少？', 'Qǐngwèn, nǐ de diànhuà shì duōshao?', NULL,
     '[{"key":"A","labelZh":"是 138-0000-5678。","labelVi":"Là 138-0000-5678."},{"key":"B","labelZh":"我今年二十岁。","labelVi":"Tôi năm nay 20 tuổi."},{"key":"C","labelZh":"这件衣服很好看。","labelVi":"Bộ quần áo này đẹp lắm."},{"key":"D","labelZh":"我去医院看病。","labelVi":"Tôi đi bệnh viện khám bệnh."}]'::jsonb,
     'A', 'Câu hỏi "电话是多少" (số điện thoại là bao nhiêu?) → đáp án là dãy số điện thoại → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 32, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '老师唱的中国歌怎么样？', 'Lǎoshī chàng de Zhōngguó gē zěnmeyàng?', NULL,
     '[{"key":"A","labelZh":"明天上午八点上课。","labelVi":"8 giờ sáng mai vào lớp."},{"key":"B","labelZh":"非常好听！","labelVi":"Vô cùng hay (dễ nghe)!"},{"key":"C","labelZh":"这是我的朋友。","labelVi":"Đây là bạn của tôi."},{"key":"D","labelZh":"我买了一个面包。","labelVi":"Tôi đã mua một cái bánh mì."}]'::jsonb,
     'B', 'Hỏi nhận xét về bài hát ("歌怎么样？") → dùng tính từ chỉ âm thanh "好听" (hay/dễ nghe) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 33, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '她怎么没来上课？', 'Tā zěnme méi lái shàngkè?', NULL,
     '[{"key":"A","labelZh":"她生病了，在家休息呢。","labelVi":"Cô ấy bị ốm rồi, đang nghỉ ở nhà."},{"key":"B","labelZh":"桌子上有一杯牛奶。","labelVi":"Trên bàn có một cốc sữa bò."},{"key":"C","labelZh":"那家超市很便宜。","labelVi":"Siêu thị kia rẻ lắm."},{"key":"D","labelZh":"明年我们去北京。","labelVi":"Năm sau chúng tôi đi Bắc Kinh."}]'::jsonb,
     'A', 'Hỏi lý do không đến lớp ("怎么没来上课？") → trả lời lý do "她生病了，在家休息" → A.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 34, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '你上午什么时候去上班？', 'Nǐ shàngwǔ shénme shíhou qù shàngbān?', NULL,
     '[{"key":"A","labelZh":"坐火车去。","labelVi":"Đi bằng tàu hỏa."},{"key":"B","labelZh":"八点去公司。","labelVi":"8 giờ tới công ty."},{"key":"C","labelZh":"这是我弟弟。","labelVi":"Đây là em trai tôi."},{"key":"D","labelZh":"我吃了两个鸡蛋。","labelVi":"Tôi ăn hai quả trứng gà."}]'::jsonb,
     'B', '"什么时候" hỏi thời gian ("khi nào/lúc mấy giờ") → trả lời mốc giờ "八点去公司" → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 35, 'READING', 3, 'Đọc Phần 3 · Ghép cặp hội thoại hợp lý', 'MULTIPLE_CHOICE',
     NULL, NULL, '这些中国菜好吃吗？', 'Zhèxiē Zhōngguó cài hǎochī ma?', NULL,
     '[{"key":"A","labelZh":"非常好吃，我还要再来吃！","labelVi":"Vô cùng ngon, tôi sẽ còn tới ăn nữa!"},{"key":"B","labelZh":"电影院在那边。","labelVi":"Rạp chiếu phim ở đằng kia."},{"key":"C","labelZh":"我有两只小猫。","labelVi":"Tôi có hai chú mèo nhỏ."},{"key":"D","labelZh":"他正在睡觉。","labelVi":"Anh ấy đang ngủ."}]'::jsonb,
     'A', 'Hỏi về đồ ăn có ngon không ("好吃吗") → đáp "非常好吃" → A.', 5),

    -- READING PART 4 (Q36-40: NEW HSK 1 3.0 STAR_QA & CLOZE)
    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 36, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '今天星期天，王先生和家人一起去饭店吃晚饭。大家觉得这家饭店的面条儿很好吃。\n★ 他们去哪儿吃晚饭？', 'Jīntiān Xīngqītiān, Wáng xiānsheng hé jiārén yìqǐ qù fàndiàn chī wǎnfàn. Dàjiā juéde zhè jiā fàndiàn de miàntiáor hěn hǎochī.\n★ Tāmen qù nǎr chī wǎnfàn?', NULL,
     '[{"key":"A","labelZh":"超市","labelVi":"Siêu thị"},{"key":"B","labelZh":"饭店","labelVi":"Nhà hàng"},{"key":"C","labelZh":"学校","labelVi":"Trường học"}]'::jsonb,
     'B', 'Câu 1 nêu rõ "去饭店吃晚饭" → địa điểm ăn tối là nhà hàng (饭店) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 37, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '哥哥在中国公司工作，白天非常忙，只有星期日才有时间看电视。\n★ 哥哥星期几可以看电视？', 'Gēge zài Zhōngguó gōngsī gōngzuò, báitiān fēicháng máng, zhǐyǒu Xīngqīrì cái yǒu shíjiān kàn diànshì.\n★ Gēge xīngqījǐ kěyǐ kàn diànshì?', NULL,
     '[{"key":"A","labelZh":"星期一","labelVi":"Thứ Hai"},{"key":"B","labelZh":"星期五","labelVi":"Thứ Sáu"},{"key":"C","labelZh":"星期日","labelVi":"Chủ nhật"}]'::jsonb,
     'C', 'Câu văn nói "只有星期日才有时间看电视" (chỉ có Chủ nhật mới có thời gian xem tivi) → C.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 38, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'STAR_QA',
     NULL, NULL, '我找了二十分钟，在椅子下面看见了那只小猫，它正在睡觉呢！\n★ 小猫在哪里？', 'Wǒ zhǎo le èrshí fēnzhōng, zài yǐzi xiàmiàn kànjiàn le nà zhī xiǎo māo, tā zhèngzài shuìjiào ne!\n★ Xiǎo māo zài nǎlǐ?', NULL,
     '[{"key":"A","labelZh":"桌子上面","labelVi":"Trên mặt bàn"},{"key":"B","labelZh":"椅子下面","labelVi":"Dưới gầm ghế"},{"key":"C","labelZh":"房间外边","labelVi":"Bên ngoài phòng"}]'::jsonb,
     'B', 'Mắt nhìn thấy "在椅子下面看见了那只小猫" → vị trí mèo con là dưới ghế (椅子下面) → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 39, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'CLOZE',
     NULL, NULL, '老师，____好！请问这个汉字怎么写？', 'Lǎoshī, ____ hǎo! Qǐngwèn zhège Hànzì zěnme xiě?', NULL,
     '[{"key":"A","labelZh":"它","labelVi":"nó (vật)"},{"key":"B","labelZh":"您","labelVi":"ngài / thầy cô (kính ngữ)"},{"key":"C","labelZh":"们","labelVi":"hậu tố số nhiều"},{"key":"D","labelZh":"吧","labelVi":"trợ từ cuối câu"}]'::jsonb,
     'B', 'Chào hỏi kính trọng thầy cô, người lớn tuổi luôn dùng đại từ "您" → "老师，您好！" → B.', 5),

    ((SELECT id FROM mock_exams WHERE code = 'HSK1_V3_MOCK_02'), 40, 'READING', 4, 'Đọc Phần 4 · Dạng mới HSK 3.0: Trả lời câu hỏi ★ & Điền từ', 'CLOZE',
     NULL, NULL, '请给我看____你新买的那件衣服，真漂亮！', 'Qǐng gěi wǒ kàn ____ nǐ xīn mǎi de nà jiàn yīfu, zhēn piàoliang!', NULL,
     '[{"key":"A","labelZh":"一下","labelVi":"yíxià (một chút - sau động từ)"},{"key":"B","labelZh":"有点儿","labelVi":"yǒudiǎnr (hơi - trước tính từ)"},{"key":"C","labelZh":"小时","labelVi":"xiǎoshí (tiếng đồng hồ)"},{"key":"D","labelZh":"便宜","labelVi":"piányi (rẻ)"}]'::jsonb,
     'A', 'Cấu trúc "Động từ + 一下" (xem thử một chút: 看一下) → A.', 5);
