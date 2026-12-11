-- V8: Complete 100% HSK 1 version 3.0 vocabulary & Hanzi coverage (Lessons 19-27)
-- Adds 54 new Hanzi characters (6 per lesson) and 126 missing HSK 1 ver 3.0 vocabularies (14 per lesson),
-- 18 Grammar Points (2 per lesson), 45 REORDER, 27 CLOZE, 27 TRANSLATION, 18 SENTENCE_WRITE, 9 ESSAY,
-- and 6 cumulative Reading-Translation Milestones (PASSAGE_TRANSLATION) at Lessons 21, 24, and 27.
-- Every example, grammar example, drill, and passage in Lesson N (19..27) strictly uses ONLY Hanzi from Lessons 1..N.

UPDATE courses
SET title = 'HSK 1 Chuẩn 3.0 — Trọn bộ 300 từ vựng (27 bài)',
    description = 'Lộ trình 27 bài phủ 100% trọn bộ 300 mục từ vựng HSK 1 phiên bản 3.0 (325 từ vựng tích lũy, 274 chữ Hán cốt lõi), kèm 9 cột mốc đọc hiểu dịch đoạn văn tổng hợp sau mỗi 3 bài (Bài 3, 6, 9, 12, 15, 18, 21, 24, 27).'
WHERE code = 'HANYU_1A';

-- Upsert Lessons 19-27 cleanly
INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 19, 19, '大家都在这边 (Đại từ đầy đủ, Kính ngữ & Phương vị)', 'STANDARD', '14 từ vựng hoàn thiện bảng đại từ nhân xưng (你们, 您, 他们, 她们, 它, 它们, 大家), phương vị (边, 这边, 那边, 外, 外边) và lượng từ 只, trợ từ 吧.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 20, 20, '这个、那个和哪里 (Chỉ định, Số thứ tự & Khẳng định)', 'STANDARD', '14 từ vựng hệ thống chỉ định đầy đủ (这个, 那个, 哪个, 这里, 哪里, 这儿, 那儿, 这些, 那些), số thứ tự 第, động từ 找, 知道 và phó từ 还, 非常.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 21, 21, '早上起床、白天与晚上 (Nhịp sinh học & Thời gian)', 'STANDARD', '14 từ vựng về các buổi và bữa ăn trong ngày (早饭, 早上, 起床, 白天, 午饭, 晚, 晚饭, 晚上), thời lượng 小时, 时间, Chủ nhật (星期日, 星期天) và 正在.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 22, 22, '我的家人和小朋友 (Gia đình mở rộng & Ngôn ngữ)', 'STANDARD', '14 từ vựng về người thân và giao tiếp (弟弟, 家人, 男, 女, 男朋友, 女朋友, 女士, 孩子, 小朋友, 口), căn phòng (房间), tiếng Trung (中文) và chào hỏi (你好, 天).'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 23, 23, '早饭吃包子、鸡蛋和牛奶 (Ẩm thực & Định lượng)', 'STANDARD', '14 từ vựng món ăn và thức uống quen thuộc (饭, 做饭, 包子, 面包, 面条儿, 鸡蛋, 牛奶, 好吃) cùng nhóm từ chỉ mức độ & số lượng (一半, 一些, 有点儿, 有的, 有些, 一下).'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 24, 24, '去超市买便宜东西 (Siêu thị, Giá cả & Thời gian)', 'STANDARD', '14 từ vựng mua sắm (超市, 店, 书店, 便宜, 贵, 百, 元), mốc thời gian (去年, 明年, 前, 后), vị trí/câu hỏi (那里, 哪些) và câu khuyên ngăn 不要.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 25, 25, '穿新衣服、唱歌和吃饺子 (Trang phục & Giải trí)', 'STANDARD', '14 từ vựng sinh hoạt vui chơi (卖, 穿, 件, 饺子, 唱, 歌, 好听, 好玩儿, 电影院, 听见, 见) và các từ bổ trợ giao tiếp (再, 对, 开车).'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 26, 26, '上课、上班与公司生活 (Giảng đường & Công sở)', 'STANDARD', '14 từ vựng học tập và làm việc (课, 上课, 下课, 问, 问题, 公司, 上班, 下班, 事, 没事, 大学, 大学生, 上学, 读书).'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 27, 27, '坐火车看雪与生病休息 (Du lịch, Sức khỏe & Cấp học)', 'STANDARD', '14 từ vựng cuối cùng phủ 100% HSK 1 ver 3.0 về sức khỏe (休息, 病, 生病, 看病), thời tiết (雪, 雨), tàu hỏa (火车, 到), liên lạc (电话) và bậc học (学, 小学, 小学生, 中学, 中学生).')
ON CONFLICT (course_id, lesson_number) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    title = EXCLUDED.title,
    lesson_type = EXCLUDED.lesson_type,
    summary = EXCLUDED.summary;

-- Clear prior child rows for Lessons 19-27 so migration is idempotent
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 19 AND 27
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 19 AND 27
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 19 AND 27
);

-- Upsert all 54 remaining HSK 1 ver 3.0 Hanzi characters (6 per lesson across Lessons 19-27)
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 19 (6 chars)
    ('您', 'nín', '心', 11, '⿱你心', 'ngài, ông, bà (kính trọng)', 'Đặt chữ 你 (bạn) ở trên chữ 心 (trái tim) → tôn trọng bạn từ tận đáy lòng.', '["你","念","想"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),
    ('它', 'tā', '宀', 5, '⿱宀匕', 'nó (đồ vật, con vật)', 'Mái nhà (宀) che chở cho con vật nhỏ (匕) ở dưới → dùng gọi con vật hoặc đồ vật.', '["他","她","字"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),
    ('吧', 'ba', '口', 7, '⿰口巴', 'nhé, nhỉ, đi (trợ từ cuối câu)', 'Bộ Khẩu (口 - miệng) + 巴 → mở miệng đề nghị nhẹ nhàng ở cuối câu.', '["把","爸","吗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),
    ('边', 'biān', '辶', 5, '⿺辶力', 'bên, phía, cạnh (这边, 那边)', 'Bộ Sước (辶 - bước đi) + 力 → đi men theo rìa, bên cạnh (这边: bên này).', '["这","远","办"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),
    ('外', 'wài', '夕', 5, '⿰夕卜', 'bên ngoài (外边)', 'Buổi tối (夕 - trăng khuyết) bước ra khỏi nhà xem bói (卜) → ở bên ngoài.', '["处","名","多"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),
    ('只', 'zhī', '口', 5, '⿱口八', 'chỉ / con (lượng từ động vật)', 'Cái miệng nhỏ (口) trên hai chân (八) → lượng từ đếm con mèo/chó (一只猫).', '["兄","口","识"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19)),

    -- Lesson 20 (6 chars)
    ('第', 'dì', '竹', 11, '⿱竹弔', 'thứ, thứ tự (第一)', 'Bộ Trúc (竹) khắc dấu thứ bậc trên thẻ tre thời xưa → biểu thị số thứ tự.', '["弟","简","笔"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),
    ('找', 'zhǎo', '扌', 7, '⿰扌戈', 'tìm kiếm', 'Bàn tay (扌) cầm cây kích (戈) lục tìm khắp nơi → tìm kiếm.', '["我","打","钱"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),
    ('知', 'zhī', '矢', 8, '⿰矢口', 'biết, tri thức (知道)', 'Mũi tên (矢) lao trúng đích nhanh như lời nói từ miệng (口) → hiểu biết ngay.', '["和","医","智"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),
    ('道', 'dào', '辶', 12, '⿺辶首', 'con đường / biết (知道)', 'Bộ Sước (辶 - bước đi) + 首 (cái đầu) → đi bằng cái đầu sáng suốt nên hiểu biết (知道).', '["这","边","导"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),
    ('还', 'hái', '辶', 7, '⿺辶不', 'vẫn, còn / trả lại', 'Bước đi (辶) nhưng chưa dừng lại (不) → vẫn còn tiếp tục (还是, 还有).', '["这","不","坏"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),
    ('非', 'fēi', '非', 8, '非', 'phi, không phải / rất (非常)', 'Hai cánh chim quay lưng vào nhau → trái ngược; ghép thành 非常 nghĩa là vô cùng, rất.', '["排","悲","菲"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20)),

    -- Lesson 21 (6 chars)
    ('早', 'zǎo', '日', 6, '⿱日十', 'sáng sớm (早上, 早饭)', 'Mặt trời (日) vừa nhô lên trên chữ thập (十 - ngọn cỏ) → buổi sáng sớm.', '["是","草","卓"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),
    ('床', 'chuáng', '广', 7, '⿸广木', 'cái giường (起床)', 'Mái nhà (广) che trên tấm ván gỗ (木) → chiếc giường ngủ; rời giường là 起床.', '["店","座","休"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),
    ('晚', 'wǎn', '日', 11, '⿰日免', 'buổi tối / muộn (晚上)', 'Mặt trời (日) khuất dần (免) xuống chân trời → buổi tối, muộn.', '["昨","明","早"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),
    ('间', 'jiān', '门', 7, '⿵门日', 'khoảng giữa / thời gian (时间)', 'Ánh nắng mặt trời (日) lọt qua khe cửa hai cánh (门) → khoảng không, thời gian.', '["问","门","闻"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),
    ('日', 'rì', '日', 4, '日', 'mặt trời / ngày (星期日)', 'Hình khối vuông bao quanh tia sáng ở giữa tượng trưng cho mặt trời, một ngày.', '["目","白","口"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),
    ('正', 'zhèng', '止', 5, '正', 'đúng, ngay thẳng / đang (正在)', 'Một nét ngang trên chữ 止 (dừng lại đúng vạch) → ngay ngắn, đúng lúc đang làm.', '["王","五","定"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21)),

    -- Lesson 22 (6 chars)
    ('弟', 'dì', '弓', 7, '弟', 'em trai (弟弟)', 'Hình cuộn dây quấn theo thứ tự từ anh đến em → người em trai (弟弟).', '["第","递","剃"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),
    ('男', 'nán', '田', 7, '⿱田力', 'nam giới, con trai', 'Trên là ruộng đồng (田), dưới là sức lực (力) → người đàn ông ra đồng làm việc.', '["女","思","别"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),
    ('孩', 'hái', '子', 9, '⿰子亥', 'trẻ em, con cái (孩子)', 'Bộ Tử (子 - đứa trẻ) + 亥 → em bé, trẻ con.', '["好","子","该"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),
    ('士', 'shì', '士', 3, '士', 'sĩ, quý cô/bà (女士)', 'Nét ngang trên dài hơn nét ngang dưới (ngược với chữ 土) → người có học thức, lịch sự.', '["土","干","王"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),
    ('房', 'fáng', '户', 8, '⿸户方', 'căn phòng, ngôi nhà (房间)', 'Bộ Hộ (户 - cánh cửa) + 方 → căn phòng vuông vắn sau cánh cửa.', '["方","放","旁"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),
    ('文', 'wén', '文', 4, '文', 'văn tự, chữ viết, tiếng (中文)', 'Hình nét vẽ đan chéo tượng trưng cho văn hoa, chữ viết (中文: tiếng Trung).', '["父","友","交"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22)),

    -- Lesson 23 (6 chars)
    ('包', 'bāo', '勹', 5, '包', 'gói, cái bánh (包子, 面包)', 'Nét bao ngoài (勹) ôm lấy phôi thai bên trong → bọc lại thành chiếc bánh bao (包子).', '["句","跑","泡"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),
    ('鸡', 'jī', '鸟', 7, '⿰又鸟', 'con gà (鸡蛋)', 'Tay (又) bắt con chim/gia cầm (鸟) nuôi trong nhà → con gà.', '["鸭","鸣","乌"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),
    ('蛋', 'dàn', '虫', 11, '⿱疋虫', 'quả trứng (鸡蛋)', 'Trên là hình quả bầu tròn, dưới là bộ 虫 → quả trứng gà (鸡蛋).', '["白","诞"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),
    ('牛', 'niú', '牛', 4, '牛', 'con bò (牛奶)', 'Hình đầu bò với cặp sừng vểnh lên → con bò (牛奶: sữa bò).', '["午","生","件"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),
    ('奶', 'nǎi', '女', 5, '⿰女乃', 'sữa / bà nội (牛奶)', 'Bộ Nữ (女 - người mẹ) + 乃 → dòng sữa nuôi con (牛奶: sữa bò).', '["妈","好","扔"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),
    ('条', 'tiáo', '木', 7, '⿱夂木', 'sợi, cành, lượng từ vật dài (面条儿)', 'Cành cây mềm rủ trên thân gỗ (木) → sợi dài như sợi mì (面条儿).', '["木","茶","杂"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23)),

    -- Lesson 24 (6 chars)
    ('超', 'chāo', '走', 12, '⿺走召', 'siêu, vượt quá (超市)', 'Bộ Tẩu (走 - chạy nhanh) + 召 → vượt lên dẫn đầu; 超市 là siêu thị lớn.', '["走","起","越"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),
    ('市', 'shì', '巾', 5, '⿱亠巾', 'chợ, thành phố (超市)', 'Cái lều vải (巾) dựng giữa quảng trường → khu chợ buôn bán (超市: siêu thị).', '["师","布","币"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),
    ('便', 'pián', '亻', 9, '⿰亻更', 'tiện lợi / rẻ (便宜)', 'Người (亻) thay đổi (更) cho thuận tiện, giá mềm → 便宜 (rẻ).', '["使","更","硬"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),
    ('宜', 'yí', '宀', 8, '⿱宀且', 'thích hợp / rẻ (便宜)', 'Mái nhà (宀) có bàn bày lễ gọn gàng (且) → vừa vặn, hợp lý (便宜: giá rẻ).', '["宝","家","租"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),
    ('百', 'bǎi', '白', 6, '⿱一百', 'một trăm (100)', 'Một (一) vạch đặt trên chữ Bạch (白) → con số tròn trăm (一百).', '["白","自","目"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),
    ('元', 'yuán', '儿', 4, '⿱二儿', 'đồng (đơn vị tiền Nhân dân tệ)', 'Hai nét ngang trên đôi chân (儿) → khởi đầu, đơn vị tiền tệ chính thức (元).', '["先","无","见"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24)),

    -- Lesson 25 (6 chars)
    ('卖', 'mài', '十', 8, '⿱十买', 'bán', 'Chữ Thập (十) đặt trên chữ Mua (买) → gom nhiều hàng đem ra bán.', '["买","读","头"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),
    ('穿', 'chuān', '穴', 9, '⿱穴牙', 'mặc (quần áo), xỏ, đi (giày)', 'Bộ Huyệt (穴 - lỗ hang) + 牙 → chui xuyên qua ống tay áo để mặc quần áo.', '["空","窗","穷"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),
    ('件', 'jiàn', '亻', 6, '⿰亻牛', 'chiếc, cái (lượng từ áo, việc)', 'Người (亻) dắt trâu/bò (牛) → tách từng việc, từng chiếc áo (一件衣服).', '["牛","作","他"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),
    ('饺', 'jiǎo', '饣', 9, '⿰饣交', 'bánh sủi cảo (饺子)', 'Bộ Thực (饣 - đồ ăn) + 交 (giao nhau) → bánh gói nhân ăn dịp giao thừa (饺子).', '["饭","饿","较"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),
    ('唱', 'chàng', '口', 11, '⿰口昌', 'ca hát (唱歌)', 'Bộ Khẩu (口 - miệng) + 昌 (tươi sáng) → cất tiếng hát vang (唱歌).', '["喝","听","吗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),
    ('歌', 'gē', '欠', 14, '⿰哥欠', 'bài hát (唱歌)', 'Chữ Ca (哥) bên cạnh chữ Khiếm (欠 - há miệng ngân nga) → bài hát.', '["哥","可","欢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25)),

    -- Lesson 26 (6 chars)
    ('课', 'kè', '讠', 10, '⿰讠果', 'bài học, tiết học (上课, 下课)', 'Bộ Ngôn (讠 - giảng bài) + 果 (trái ngọt) → giờ học gặt hái kiến thức.', '["话","说","棵"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),
    ('题', 'tí', '页', 15, '⿺是页', 'đề bài, câu hỏi (问题)', 'Chữ Thị (是) + 页 (trang đầu/giấy) → chủ đề, câu hỏi viết trên đầu trang.', '["是","问","足"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),
    ('公', 'gōng', '八', 4, '⿱八厶', 'chung, công cộng (公司)', 'Trên là 八 (chia đều), dưới là 厶 (cái riêng) → chia đều cái riêng thành của chung.', '["分","松","么"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),
    ('司', 'sī', '口', 5, '司', 'cơ quan, công ty (公司)', 'Bố cục như chữ 同 nhưng mở góc trái → điều hành công việc trong công ty (公司).', '["同","词","可"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),
    ('班', 'bān', '王', 10, '⿲王刂王', 'lớp, ca làm việc (上班, 下班)', 'Hai miếng ngọc (王) được dao (刂) chia đều → phân lớp học hoặc chia ca làm việc.', '["王","斑","全"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),
    ('事', 'shì', '亅', 8, '事', 'sự việc, chuyện (没事)', 'Tay cầm bút ghi chép sự việc hằng ngày → việc, chuyện (没事: không có việc gì).', '["书","争","画"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26)),

    -- Lesson 27 (6 chars)
    ('休', 'xiū', '亻', 6, '⿰亻木', 'nghỉ ngơi (休息)', 'Người (亻) tựa lưng vào gốc cây (木) hóng mát → nghỉ ngơi (hội ý kinh điển).', '["体","床","木"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27)),
    ('息', 'xī', '心', 10, '⿱自心', 'hơi thở / nghỉ ngơi (休息)', 'Hơi thở đi qua mũi (自) chạm xuống trái tim (心) → thở đều, nghỉ ngơi.', '["想","自","思"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27)),
    ('病', 'bìng', '疒', 10, '⿸疒丙', 'bệnh, ốm (生病, 看病)', 'Bộ Nạch (疒 - cái giường người ốm) + 丙 → bị ốm phải nằm giường bệnh.', '["痛","瘦","店"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27)),
    ('火', 'huǒ', '火', 4, '火', 'ngọn lửa (火车)', 'Hình ngọn lửa bùng cháy và hai tia lửa hai bên → tàu chạy hơi nước/động cơ (火车).', '["水","热","太"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27)),
    ('到', 'dào', '刂', 8, '⿰至刂', 'đến, tới nơi', 'Chữ Chí (至 - mũi tên chạm đích) + Đao (刂) → tới đúng đích, đúng giờ.', '["别","倒","致"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27)),
    ('雪', 'xuě', '雨', 11, '⿱雨彐', 'tuyết rơi', 'Bộ Vũ (雨 - mưa) ở trên nét 彐 (nắm tay quét) → bông tuyết trắng có thể vốc bằng tay.', '["雨","零","雷"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27))
ON CONFLICT (char_value) DO UPDATE SET
    pinyin_default = EXCLUDED.pinyin_default,
    radical = EXCLUDED.radical,
    stroke_count = EXCLUDED.stroke_count,
    decomposition = EXCLUDED.decomposition,
    meaning_vi = EXCLUDED.meaning_vi,
    mnemonic_vi = EXCLUDED.mnemonic_vi,
    confusable_chars = EXCLUDED.confusable_chars,
    first_lesson_id = EXCLUDED.first_lesson_id;

-- Insert all 126 remaining HSK 1 ver 3.0 vocabularies (14 per lesson across Lessons 19-27)
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 19 (14) — Allowed Hanzi: L1-18 + 您 它 吧 边 外 只
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '你们', 'nǐmen', 'Đại từ', 'các bạn, các anh, các chị', '你们都是我的好朋友。', 'Nǐmen dōu shì wǒ de hǎo péngyou.', 'Các bạn đều là bạn tốt của tôi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '您', 'nín', 'Đại từ', 'ngài, ông, bà (kính trọng)', '老师，您好！请问您喝茶吗？', 'Lǎoshī, nín hǎo! Qǐngwèn nín hē chá ma?', 'Chào thầy/cô ạ! Xin hỏi thầy/cô uống trà không?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '他们', 'tāmen', 'Đại từ', 'họ, bọn họ', '他们都在学校学习汉语。', 'Tāmen dōu zài xuéxiào xuéxí Hànyǔ.', 'Họ đều đang học tiếng Hán ở trường.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '她们', 'tāmen', 'Đại từ', 'họ, các cô ấy (nữ giới)', '她们都是我的女同学。', 'Tāmen dōu shì wǒ de nǚ tóngxué.', 'Các cô ấy đều là bạn học nữ của tôi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '它', 'tā', 'Đại từ', 'nó (đồ vật, con vật)', '我家有一只小猫，它很可爱！', 'Wǒ jiā yǒu yì zhī xiǎo māo, tā hěn kě''ài!', 'Nhà tôi có một chú mèo nhỏ, nó rất đáng yêu!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '它们', 'tāmen', 'Đại từ', 'chúng, chúng nó (động vật/vật)', '小狗和小猫都很喜欢玩，它们在桌子上！', 'Xiǎo gǒu hé xiǎo māo dōu hěn xǐhuan wán, tāmen zài zhuōzi shàng!', 'Chó nhỏ và mèo nhỏ đều thích chơi, chúng đang ở trên bàn!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '大家', 'dàjiā', 'Đại từ', 'mọi người, cả nhà', '大家好！今天我们一起读汉字吧！', 'Dàjiā hǎo! Jīntiān wǒmen yìqǐ dú Hànzì ba!', 'Chào mọi người! Hôm nay chúng ta cùng đọc chữ Hán nhé!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '吧', 'ba', 'Trợ từ', 'nhé, đi; chắc hẳn', '我们去吃饭吧！', 'Wǒmen qù chī fàn ba!', 'Chúng ta đi ăn cơm nhé!', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '边', 'biān', 'Danh từ / Hậu tố', 'bên, cạnh, phía', '他坐在我爸爸边上看电视。', 'Tā zuò zài wǒ bàba biān shàng kàn diànshì.', 'Anh ấy ngồi bên cạnh bố tôi xem tivi.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '这边', 'zhèbiān', 'Đại từ', 'bên này, phía này', '请坐这边！这边不冷。', 'Qǐng zuò zhèbiān! Zhèbiān bù lěng.', 'Mời ngồi bên này! Bên này không lạnh.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '那边', 'nàbiān', 'Đại từ', 'đằng kia, bên đó', '图书馆在学校那边。', 'Túshūguǎn zài xuéxiào nàbiān.', 'Thư viện ở phía bên kia trường học.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '外', 'wài', 'Danh từ', 'ngoài, bên ngoài', '外面有点儿风，我们喝热茶吧。', 'Wàimiàn yǒudiǎnr fēng, wǒmen hē rè chá ba.', 'Bên ngoài hơi có gió, chúng ta uống trà nóng nhé.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '外边', 'wàibian', 'Danh từ', 'bên ngoài, mặt ngoài', '外边天气很冷，不要去外边！', 'Wàibian tiānqì hěn lěng, búyào qù wàibian!', 'Bên ngoài thời tiết rất lạnh, đừng ra ngoài!', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19), '只', 'zhī', 'Lượng từ', 'con (lượng từ động vật)', '椅子下面有两只可爱的小狗。', 'Yǐzi xiàmiàn yǒu liǎng zhī kě''ài de xiǎo gǒu.', 'Dưới ghế có hai chú chó nhỏ đáng yêu.', 14),

    -- Lesson 20 (14) — Allowed: L1-19 + 第 找 知 道 还 非
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '这个', 'zhège', 'Đại từ', 'cái này, người này', '这个杯子是谁的？', 'Zhège bēizi shì shéi de?', 'Cái cốc này là của ai?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '那个', 'nàge', 'Đại từ', 'cái kia, người kia', '那个手机是我的，不是他的。', 'Nàge shǒujī shì wǒ de, bú shì tā de.', 'Cái điện thoại kia là của tôi, không phải của anh ấy.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '哪个', 'nǎge', 'Đại từ', 'cái nào, người nào', '你是哪个国家的学生？', 'Nǐ shì nǎge guójiā de xuéshēng?', 'Bạn là học sinh nước nào?', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '这里', 'zhèlǐ', 'Đại từ', 'ở đây, nơi này', '这里有很多汉语书，非常好！', 'Zhèlǐ yǒu hěn duō Hànyǔ shū, fēicháng hǎo!', 'Ở đây có rất nhiều sách tiếng Hán, tuyệt lắm!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '哪里', 'nǎlǐ', 'Đại từ', 'ở đâu, chỗ nào', '请问，北京饭店在哪里？', 'Qǐngwèn, Běijīng fàndiàn zài nǎlǐ?', 'Xin hỏi, khách sạn Bắc Kinh ở đâu ạ?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '这儿', 'zhèr', 'Đại từ', 'chỗ này, ở đây', '请来这儿坐吧，这儿有热茶。', 'Qǐng lái zhèr zuò ba, zhèr yǒu rè chá.', 'Mời lại chỗ này ngồi nhé, ở đây có trà nóng.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '那儿', 'nàr', 'Đại từ', 'chỗ kia, đằng kia', '我的猫在椅子那儿睡觉呢。', 'Wǒ de māo zài yǐzi nàr shuìjiào ne.', 'Con mèo của tôi đang ngủ ở chỗ cái ghế kia kìa.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '这些', 'zhèxiē', 'Đại từ', 'những thứ này, mấy cái này', '这些苹果都是我妈妈买的。', 'Zhèxiē píngguǒ dōu shì wǒ māma mǎi de.', 'Những quả táo này đều do mẹ tôi mua.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '那些', 'nàxiē', 'Đại từ', 'những cái kia, mấy thứ đó', '那些汉字我还不认识。', 'Nàxiē Hànzì wǒ hái bú rènshi.', 'Những chữ Hán kia tôi vẫn chưa biết.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '第', 'dì', 'Tiền tố', 'thứ (số thứ tự)', '我写第一个汉字！', 'Wǒ xiě dì yī gè Hànzì!', 'Tôi viết chữ Hán thứ nhất!', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '找', 'zhǎo', 'Động từ', 'tìm, tìm kiếm', '我在找我的小狗，它去哪儿了？', 'Wǒ zài zhǎo wǒ de xiǎo gǒu, tā qù nǎr le?', 'Tôi đang tìm chú chó nhỏ của tôi, nó đi đâu rồi?', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '知道', 'zhīdào', 'Động từ', 'biết, rõ', '我不知道这个汉字怎么读。', 'Wǒ bù zhīdào zhège Hànzì zěnme dú.', 'Tôi không biết chữ Hán này đọc thế nào.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '还', 'hái', 'Phó từ', 'vẫn, còn', '我还要喝一杯热茶。', 'Wǒ hái yào hē yì bēi rè chá.', 'Tôi vẫn muốn uống thêm một cốc trà nóng.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20), '非常', 'fēicháng', 'Phó từ', 'rất, vô cùng, cực kỳ', '认识大家我非常高兴！', 'Rènshi dàjiā wǒ fēicháng gāoxìng!', 'Quen biết mọi người tôi vô cùng vui mừng!', 14),

    -- Lesson 21 (14) — Allowed: L1-20 + 早 床 晚 间 日 正
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '早饭', 'zǎofàn', 'Danh từ', 'bữa sáng', '我早上七点半吃早饭。', 'Wǒ zǎoshang qī diǎn bàn chī zǎofàn.', 'Sáng 7 giờ rưỡi tôi ăn bữa sáng.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '早上', 'zǎoshang', 'Danh từ', 'buổi sáng sớm', '早上好！今天天气非常好。', 'Zǎoshang hǎo! Jīntiān tiānqì fēicháng hǎo.', 'Chào buổi sáng! Hôm nay thời tiết rất đẹp.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '起床', 'qǐchuáng', 'Động từ', 'thức dậy', '妹妹早上六点半起床。', 'Mèimei zǎoshang liù diǎn bàn qǐchuáng.', 'Em gái thức dậy lúc 6 giờ rưỡi sáng.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '白天', 'báitiān', 'Danh từ', 'ban ngày', '白天我学习汉语，晚上我看书。', 'Báitiān wǒ xuéxí Hànyǔ, wǎnshang wǒ kàn shū.', 'Ban ngày tôi học tiếng Hán, buổi tối tôi đọc sách.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '午饭', 'wǔfàn', 'Danh từ', 'bữa trưa, cơm trưa', '中午十二点我们一起去吃午饭吧！', 'Zhōngwǔ shí''èr diǎn wǒmen yìqǐ qù chī wǔfàn ba!', '12 giờ trưa chúng ta cùng đi ăn cơm trưa nhé!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '晚', 'wǎn', 'Tính từ', 'muộn, trễ', '现在太晚了，快睡觉吧！', 'Xiànzài tài wǎn le, kuài shuìjiào ba!', 'Bây giờ muộn quá rồi, mau đi ngủ thôi!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '晚饭', 'wǎnfàn', 'Danh từ', 'cơm tối, bữa tối', '妈妈正在做晚饭呢！', 'Māma zhèngzài zuò wǎnfàn ne!', 'Mẹ đang nấu bữa tối đấy!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '晚上', 'wǎnshang', 'Danh từ', 'buổi tối', '今天晚上你想去看电影吗？', 'Jīntiān wǎnshang nǐ xiǎng qù kàn diànyǐng ma?', 'Tối nay bạn có muốn đi xem phim không?', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '时间', 'shíjiān', 'Danh từ', 'thời gian', '周末我有很多时间读汉语书。', 'Zhōumò wǒ yǒu hěn duō shíjiān dú Hànyǔ shū.', 'Cuối tuần tôi có rất nhiều thời gian đọc sách tiếng Hán.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '小时', 'xiǎoshí', 'Danh từ', 'tiếng đồng hồ, giờ (thời lượng)', '今天我学习了两个小时汉语。', 'Jīntiān wǒ xuéxí le liǎng gè xiǎoshí Hànyǔ.', 'Hôm nay tôi đã học hai tiếng đồng hồ tiếng Hán.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '星期日', 'xīngqīrì', 'Danh từ', 'Chủ nhật', '星期日我们一起去商店买东西吧！', 'Xīngqīrì wǒmen yìqǐ qù shāngdiàn mǎi dōngxi ba!', 'Chủ nhật chúng ta cùng đi cửa hàng mua đồ nhé!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '星期天', 'xīngqītiān', 'Danh từ', 'Chủ nhật', '星期天我哥哥喜欢在家看电视。', 'Xīngqītiān wǒ gēge xǐhuan zài jiā kàn diànshì.', 'Chủ nhật anh trai tôi thích ở nhà xem tivi.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '正在', 'zhèngzài', 'Phó từ', 'đang (tiếp diễn)', '同学们正在写汉字呢。', 'Tóngxuémen zhèngzài xiě Hànzì ne.', 'Các bạn học đang viết chữ Hán đấy.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21), '睡', 'shuì', 'Động từ', 'ngủ', '他想睡两个小时。', 'Tā xiǎng shuì liǎng gè xiǎoshí.', 'Anh ấy muốn ngủ hai tiếng đồng hồ.', 14),

    -- Lesson 22 (14) — Allowed: L1-21 + 弟 男 孩 士 房 文
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '弟弟', 'dìdi', 'Danh từ', 'em trai', '我有一个弟弟，他今年十岁了。', 'Wǒ yǒu yí gè dìdi, tā jīnnián shí suì le.', 'Tôi có một em trai, năm nay em ấy mười tuổi rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '家人', 'jiārén', 'Danh từ', 'người nhà, gia đình', '周末我和家人一起在家吃晚饭。', 'Zhōumò wǒ hé jiārén yìqǐ zài jiā chī wǎnfàn.', 'Cuối tuần tôi cùng người nhà ăn cơm tối ở nhà.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '男', 'nán', 'Tính từ', 'nam (giới tính)', '那个男同学是我的好朋友。', 'Nàge nán tóngxué shì wǒ de hǎo péngyou.', 'Bạn học nam kia là bạn tốt của tôi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '女', 'nǚ', 'Tính từ', 'nữ (giới tính)', '这个女医生工作非常忙。', 'Zhège nǚ yīshēng gōngzuò fēicháng máng.', 'Nữ bác sĩ này làm việc vô cùng bận rộn.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '男朋友', 'nánpéngyou', 'Danh từ', 'bạn trai', '她男朋友在北京学中文。', 'Tā nánpéngyou zài Běijīng xué Zhōngwén.', 'Bạn trai cô ấy học tiếng Trung ở Bắc Kinh.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '女朋友', 'nǚpéngyou', 'Danh từ', 'bạn gái', '我哥哥的女朋友非常漂亮。', 'Wǒ gēge de nǚpéngyou fēicháng piàoliang.', 'Bạn gái của anh trai tôi vô cùng xinh đẹp.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '女士', 'nǚshì', 'Danh từ', 'quý bà, quý cô', '女士们，先生们，大家好！', 'Nǚshìmen, xiānshengmen, dàjiā hǎo!', 'Thưa quý bà, quý ông, xin chào mọi người!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '孩子', 'háizi', 'Danh từ', 'trẻ em, con cái', '这些孩子都非常喜欢学习中文。', 'Zhèxiē háizi dōu fēicháng xǐhuan xuéxí Zhōngwén.', 'Những đứa trẻ này đều rất thích học tiếng Trung.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '小朋友', 'xiǎopéngyǒu', 'Danh từ', 'bạn nhỏ, các em bé', '小朋友们，早上好！', 'Xiǎopéngyǒumen, zǎoshang hǎo!', 'Các bạn nhỏ ơi, chào buổi sáng!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '口', 'kǒu', 'Danh từ / Lượng từ', 'miệng; nhân khẩu (gia đình)', '我家有五口人：爸爸、妈妈、哥哥、弟弟和我。', 'Wǒ jiā yǒu wǔ kǒu rén: bàba, māma, gēge, dìdi hé wǒ.', 'Nhà tôi có năm người: bố, mẹ, anh trai, em trai và tôi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '房间', 'fángjiān', 'Danh từ', 'căn phòng', '我弟弟的房间里有一个大桌子。', 'Wǒ dìdi de fángjiān lǐ yǒu yí gè dà zhuōzi.', 'Trong phòng em trai tôi có một cái bàn lớn.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '中文', 'Zhōngwén', 'Danh từ', 'tiếng Trung Quốc', '我觉得学中文很好，不难。', 'Wǒ juéde xué Zhōngwén hěn hǎo, bù nán.', 'Tôi thấy học tiếng Trung rất hay, không khó.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '你好', 'nǐ hǎo', 'Động từ / Chào', 'xin chào', '你好！请问你贵姓？', 'Nǐ hǎo! Qǐngwèn nǐ guìxìng?', 'Xin chào! Xin hỏi quý danh của bạn?', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22), '天', 'tiān', 'Danh từ / Lượng từ', 'trời; ngày', '我在北京住了三天。', 'Wǒ zài Běijīng zhù le sān tiān.', 'Tôi đã ở Bắc Kinh ba ngày.', 14),

    -- Lesson 23 (14) — Allowed: L1-22 + 包 鸡 蛋 牛 奶 条
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '饭', 'fàn', 'Danh từ', 'cơm, bữa ăn', '饭做好了，大家快来吃吧！', 'Fàn zuò hǎo le, dàjiā kuài lái chī ba!', 'Cơm nấu xong rồi, mọi người mau lại ăn đi!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '做饭', 'zuòfàn', 'Động từ', 'nấu cơm, nấu ăn', '我爸爸很喜欢在周末做饭。', 'Wǒ bàba hěn xǐhuan zài zhōumò zuòfàn.', 'Bố tôi rất thích nấu ăn vào cuối tuần.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '包子', 'bāozi', 'Danh từ', 'bánh bao', '早饭我想吃两个大包子。', 'Zǎofàn wǒ xiǎng chī liǎng gè dà bāozi.', 'Bữa sáng tôi muốn ăn hai cái bánh bao to.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '面包', 'miànbāo', 'Danh từ', 'bánh mì', '妹妹早上喜欢吃面包，喝热牛奶。', 'Mèimei zǎoshang xǐhuan chī miànbāo, hē rè niúnǎi.', 'Em gái buổi sáng thích ăn bánh mì, uống sữa bò nóng.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '面条儿', 'miàntiáor', 'Danh từ', 'mì, mì sợi', '这家饭店的面条儿非常好吃！', 'Zhè jiā fàndiàn de miàntiáor fēicháng hǎochī!', 'Mì sợi của nhà hàng này vô cùng ngon!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '鸡蛋', 'jīdàn', 'Danh từ', 'trứng gà', '我早饭吃一个鸡蛋。', 'Wǒ zǎofàn chī yí gè jīdàn.', 'Bữa sáng tôi ăn một quả trứng gà.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '牛奶', 'niúnǎi', 'Danh từ', 'sữa bò', '小朋友多喝牛奶很好。', 'Xiǎopéngyǒu duō hē niúnǎi hěn hǎo.', 'Các bạn nhỏ uống nhiều sữa bò rất tốt.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '好吃', 'hǎochī', 'Tính từ', 'ngon, ngon miệng', '妈妈做的中国菜真好吃！', 'Māma zuò de Zhōngguó cài zhēn hǎochī!', 'Món Trung Quốc mẹ nấu ngon thật đấy!', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '一半', 'yíbàn', 'Số từ', 'một nửa', '这些苹果你吃一半，我吃一半吧。', 'Zhèxiē píngguǒ nǐ chī yíbàn, wǒ chī yíbàn ba.', 'Mấy quả táo này bạn ăn một nửa, tôi ăn một nửa nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '一些', 'yìxiē', 'Số lượng từ', 'một vài, một ít', '桌子上有一些水果和面包。', 'Zhuōzi shàng yǒu yìxiē shuǐguǒ hé miànbāo.', 'Trên bàn có một ít hoa quả và bánh mì.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '有点儿', 'yǒudiǎnr', 'Phó từ', 'hơi, một chút', '今天早上外边有点儿冷。', 'Jīntiān zǎoshang wàibian yǒudiǎnr lěng.', 'Sáng nay bên ngoài hơi lạnh một chút.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '有的', 'yǒude', 'Đại từ', 'có cái, có những', '这些水果，有的大，有的小，都很好吃。', 'Zhèxiē shuǐguǒ, yǒude dà, yǒude xiǎo, dōu hěn hǎochī.', 'Những hoa quả này, có quả to, có quả nhỏ, đều rất ngon.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '有些', 'yǒuxiē', 'Đại từ', 'có một số, hơi', '有些汉字我觉得有点儿难写。', 'Yǒuxiē Hànzì wǒ juéde yǒudiǎnr nán xiě.', 'Có một số chữ Hán tôi thấy hơi khó viết.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23), '一下', 'yíxià', 'Số lượng từ', 'một lát, thử xem', '请看一下这个汉字。', 'Qǐng kàn yíxià zhège Hànzì.', 'Xin hãy xem thử chữ Hán này một chút.', 14),

    -- Lesson 24 (14) — Allowed: L1-23 + 超 市 便 宜 百 元
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '超市', 'chāoshì', 'Danh từ', 'siêu thị', '我妈下午去超市买牛奶和鸡蛋。', 'Wǒ māma xiàwǔ qù chāoshì mǎi niúnǎi hé jīdàn.', 'Chiều mẹ tôi đi siêu thị mua sữa bò và trứng gà.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '店', 'diàn', 'Danh từ', 'tiệm, cửa hàng', '那家小店在图书馆后面。', 'Nà gè xiǎo diàn zài túshūguǎn hòumiàn.', 'Cửa tiệm nhỏ kia ở phía sau thư viện.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '书店', 'shūdiàn', 'Danh từ', 'nhà sách, hiệu sách', '周末我常常去书店买中文书。', 'Zhōumò wǒ chángcháng qù shūdiàn mǎi Zhōngwén shū.', 'Cuối tuần tôi thường đi hiệu sách mua sách tiếng Trung.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '便宜', 'piányi', 'Tính từ', 'rẻ', '这家超市的水果非常便宜！', 'Zhège chāoshì de shuǐguǒ fēicháng piányi!', 'Hoa quả của siêu thị này vô cùng rẻ!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '贵', 'guì', 'Tính từ', 'đắt', '这漂亮衣服不贵，九十元！', 'Zhè yīfu bú guì, jiǔshí yuán!', 'Bộ quần áo đẹp này không đắt, 90 tệ thôi!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '百', 'bǎi', 'Số từ', 'trăm, một trăm', '那个电脑八百元。', 'Nàge diànnǎo bābǎi yuán.', 'Chiếc máy tính kia giá tám trăm tệ.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '元', 'yuán', 'Lượng từ', 'đồng (đơn vị tiền tệ)', '这本书三十五元，那本书二十元。', 'Zhè běn shū sānshíwǔ yuán, nà běn shū èrshí yuán.', 'Quyển sách này 35 tệ, quyển sách kia 20 tệ.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '去年', 'qùnián', 'Danh từ', 'năm ngoái', '去年九月我来北京学汉语。', 'Qùnián jiǔ yuè wǒ lái Běijīng xué Hànyǔ.', 'Tháng chín năm ngoái tôi tới Bắc Kinh học tiếng Hán.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '明年', 'míngnián', 'Danh từ', 'năm sau', '明年我要和家人去中国玩。', 'Míngnián wǒ yào hé jiārén qù Zhōngguó wán.', 'Năm sau tôi muốn đi Trung Quốc chơi cùng gia đình.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '前', 'qián', 'Danh từ', 'trước, phía trước', '三年以前我还不认识汉字。', 'Sān nián qián wǒ hái bú rènshi Hànzì.', 'Ba năm trước tôi vẫn chưa biết chữ Hán.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '后', 'hòu', 'Danh từ', 'sau, phía sau', '十分钟后我们去超市买东西吧。', 'Shí fēnzhōng hòu wǒmen qù chāoshì mǎi dōngxi ba.', 'Mười phút sau chúng ta đi siêu thị mua đồ nhé.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '那里', 'nàlǐ', 'Đại từ', 'chỗ đó, nơi đó', '书店在超市前面，那里有很多书。', 'Shūdiàn zài chāoshì qiánmiàn, nàlǐ yǒu hěn duō shū.', 'Hiệu sách ở phía trước siêu thị, nơi đó có rất nhiều sách.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '哪些', 'nǎxiē', 'Đại từ', 'những cái nào', '你想买哪些书？这些还是那些？', 'Nǐ xiǎng mǎi nǎxiē shū?', 'Bạn muốn mua những quyển sách nào?', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24), '不要', 'búyào', 'Phó từ', 'không, đừng', '这个东西太贵了，不要买！', 'Zhège dōngxi tài guì le, búyào mǎi!', 'Món đồ này đắt quá, đừng mua!', 14),

    -- Lesson 25 (14) — Allowed: L1-24 + 卖 穿 件 饺 唱 歌
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '卖', 'mài', 'Động từ', 'bán', '这家商店卖漂亮衣服，也很便宜。', 'Zhè shāngdiàn mài piàoliang yīfu, yě hěn piányi.', 'Cửa hàng này bán quần áo đẹp, lại rất rẻ.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '穿', 'chuān', 'Động từ', 'mặc, mang, đeo', '今天有点儿冷，多穿一件衣服吧。', 'Jīntiān yǒudiǎnr lěng, duō chuān yīfu ba.', 'Hôm nay hơi lạnh, mặc thêm áo vào nhé.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '件', 'jiàn', 'Lượng từ', 'chiếc, cái (áo, việc)', '我买了两件新衣服。', 'Wǒ mǎi le liǎng jiàn xīn yīfu.', 'Tôi đã mua hai chiếc áo mới.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '饺子', 'jiǎozi', 'Danh từ', 'bánh chẻo, sủi cảo', '今天中午我们吃饺子吧！', 'Jīntiān zhōngwǔ wǒmen chī jiǎozi ba!', 'Trưa nay chúng ta ăn sủi cảo nhé!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '唱', 'chàng', 'Động từ', 'hát', '弟弟非常喜欢在房间里唱歌。', 'Dìdi fēicháng xǐhuan zài fángjiān lǐ chànggē.', 'Em trai vô cùng thích hát trong phòng.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '歌', 'gē', 'Danh từ', 'bài hát', '这个中国歌非常好听！', 'Zhège Zhōngguó gē fēicháng hǎotīng!', 'Bài hát Trung Quốc này rất hay!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '好听', 'hǎotīng', 'Tính từ', 'hay, dễ nghe (âm thanh)', '姐姐唱的歌真好听！', 'Jiějie chàng de gē zhēn hǎotīng!', 'Bài hát chị gái hát hay thật đấy!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '好玩儿', 'hǎowánr', 'Tính từ', 'hay, thú vị, vui', '北京很好玩儿，明年我们再来！', 'Běijīng hěn hǎowánr, míngnián wǒmen zài lái!', 'Bắc Kinh rất vui, năm sau chúng ta lại đến nhé!', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '电影院', 'diànyǐngyuàn', 'Danh từ', 'rạp chiếu phim', '星期天我和男朋友去电影院看电影。', 'Xīngqītiān wǒ hé nánpéngyou qù diànyǐngyuàn kàn diànyǐng.', 'Chủ nhật tôi và bạn trai đi rạp chiếu phim xem phim.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '听见', 'tīngjiàn', 'Động từ', 'nghe thấy', '你听见外面有人唱歌吗？', 'Nǐ tīngjiàn wàimiàn yǒu rén chànggē ma?', 'Bạn có nghe thấy bên ngoài có người đang hát không?', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '见', 'jiàn', 'Động từ', 'thấy, gặp', '明天早上八点我们在图书馆见！', 'Míngtiān zǎoshang bā diǎn wǒmen zài túshūguǎn jiàn!', '8 giờ sáng mai chúng ta gặp nhau ở thư viện nhé!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '再', 'zài', 'Phó từ', 'lại, lần nữa', '这家的饺子真好吃，我们明天再来吃！', 'Zhèr de jiǎozi zhēn hǎochī, wǒmen míngtiān zài lái!', 'Sủi cảo ở đây ngon thật, ngày mai chúng ta lại đến nhé!', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '对', 'duì', 'Tính từ / Giới từ', 'đúng; với, đối với', '你的中文说得非常对！', 'Nǐ de Zhōngwén shuō de fēicháng duì!', 'Tiếng Trung của bạn nói rất chuẩn xác!', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25), '开车', 'kāichē', 'Động từ', 'lái xe', '哥哥开车去超市和电影院。', 'Gēge kāichē qù chāoshì hé diànyǐngyuàn.', 'Anh trai lái xe đi siêu thị và rạp chiếu phim.', 14),

    -- Lesson 26 (14) — Allowed: L1-25 + 课 题 公 司 班 事
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '课', 'kè', 'Danh từ', 'bài học, tiết học', '今天上午我有汉语课。', 'Jīntiān shàngwǔ wǒ yǒu Hànyǔ kè.', 'Sáng nay tôi có tiết học tiếng Hán.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '上课', 'shàngkè', 'Động từ', 'lên lớp, vào học', '早上八点我们上课。', 'Zǎoshang bā diǎn wǒmen shàngkè.', '8 giờ sáng chúng tôi vào lớp học.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '下课', 'xiàkè', 'Động từ', 'tan học', '十一点半下课，我们一起去吃午饭。', 'Shíyī diǎn bàn xiàkè, wǒmen yìqǐ qù chī wǔfàn.', '11 giờ rưỡi tan học, chúng tôi cùng đi ăn trưa.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '问', 'wèn', 'Động từ', 'hỏi', '有不会的汉字，可以问老师。', 'Bú huì de Hànzì, kěyǐ wèn lǎoshī.', 'Chữ Hán nào chưa biết, có thể hỏi thầy cô.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '问题', 'wèntí', 'Danh từ', 'câu hỏi, vấn đề', '大家有什么问题吗？没有问题！', 'Dàjiā yǒu shénme wèntí ma? Méiyǒu wèntí!', 'Mọi người có câu hỏi gì không? Không có vấn đề gì!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '公司', 'gōngsī', 'Danh từ', 'công ty', '我姐姐在一家中国公司工作。', 'Wǒ jiějie zài Zhōngguó gōngsī gōngzuò.', 'Chị gái tôi làm việc tại một công ty Trung Quốc.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '上班', 'shàngbān', 'Động từ', 'đi làm', '爸爸早上八点开车去公司上班。', 'Bàba zǎoshang bā diǎn kāichē qù gōngsī shàngbān.', 'Bố tôi 8 giờ sáng lái xe tới công ty đi làm.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '下班', 'xiàbān', 'Động từ', 'tan làm, hết giờ làm', '今天下午五点半我下班回家。', 'Jīntiān xiàwǔ wǔ diǎn bàn wǒ xiàbān huí jiā.', '5 giờ rưỡi chiều nay tôi tan làm về nhà.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '事', 'shì', 'Danh từ', 'việc, sự việc', '对不起，我下午有点儿事，不能去电影院。', 'Duìbuqǐ, wǒ xiàwǔ yǒudiǎnr shì.', 'Xin lỗi, chiều nay tôi có chút việc bận.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '没事', 'méishì', 'Động từ', 'ổn, không sao, rảnh', '没关系，我今天晚上没事。', 'Méi guānxi, wǒ jīntiān wǎnshang méishì.', 'Không sao đâu, tối nay tôi không có việc gì.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '大学', 'dàxué', 'Danh từ', 'đại học', '他在北京大学学中文。', 'Tā zài Běijīng dàxué xué Zhōngwén.', 'Anh ấy học tiếng Trung ở Đại học Bắc Kinh.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '大学生', 'dàxuéshēng', 'Danh từ', 'sinh viên đại học', '她们都是大学生！', 'Tāmen dōu shì dàxuéshēng.', 'Các cô ấy đều là sinh viên đại học.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '上学', 'shàngxué', 'Động từ', 'đi học', '早上七点半弟弟走路上学。', 'Zǎoshang qī diǎn bàn dìdi zǒulù shàngxué.', '7 giờ rưỡi sáng em trai đi bộ đi học.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26), '读书', 'dúshū', 'Động từ', 'đọc sách, đi học', '我喜欢早上在图书馆里读书。', 'Wǒ xǐhuan zǎoshang zài túshūguǎn lǐ dúshū.', 'Tôi thích buổi sáng đọc sách ở thư viện.', 14),

    -- Lesson 27 (14) — Allowed: L1-26 + 休 息 病 火 到 雪
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '休息', 'xiūxi', 'Động từ', 'nghỉ ngơi', '你工作太忙了，快休息一下吧！', 'Nǐ gōngzuò tài máng le, xiūxi yíxià ba!', 'Bạn làm việc bận quá rồi, nghỉ ngơi một chút nhé!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '病', 'bìng', 'Danh từ / Động từ', 'bệnh, ốm', '妈妈看病后好多了。', 'Māma kànbìng hòu hǎo duō le.', 'Sau khi khám bệnh mẹ đỡ nhiều rồi.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '生病', 'shēngbìng', 'Động từ', 'bị ốm, bị bệnh', '昨天天气很冷，我生病了，不能去上课。', 'Zuótiān tiānqì hěn lěng, wǒ shēngbìng le.', 'Hôm qua trời rất lạnh, tôi bị ốm rồi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '看病', 'kànbìng', 'Động từ', 'khám bệnh', '今天上午爸爸去医院看病了。', 'Jīntiān shàngwǔ bàba qù yīyuàn kànbìng le.', 'Sáng nay bố đi bệnh viện khám bệnh rồi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '火车', 'huǒchē', 'Danh từ', 'xe lửa, tàu hỏa', '周末我们坐火车去北京看雪吧！', 'Zhōumò wǒmen zuò huǒchē qù Běijīng kàn xuě ba!', 'Cuối tuần chúng ta đi tàu hỏa tới Bắc Kinh ngắm tuyết nhé!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '到', 'dào', 'Động từ', 'đến, tới nơi', '飞机下午三点到北京。', 'Fēijī xiàwǔ sān diǎn dào Běijīng.', 'Máy bay 3 giờ chiều đến Bắc Kinh.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '雪', 'xuě', 'Danh từ', 'tuyết', '北京今天下雪了，外面真好看！', 'Běijīng jīntiān xià xuě le, wàimiàn zhēn hǎokàn!', 'Hôm nay Bắc Kinh có tuyết rơi rồi, bên ngoài đẹp thật!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '雨', 'yǔ', 'Danh từ', 'mưa', '外边下大雨了，我们坐出租车回家吧。', 'Wàibian xià dà yǔ le, wǒmen zuò chūzūchē huí jiā ba.', 'Bên ngoài mưa to rồi, chúng ta bắt taxi về nhà nhé.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '电话', 'diànhuà', 'Danh từ', 'điện thoại, cuộc gọi', '请问，你的电话是多少？', 'Qǐngwèn, nǐ de diànhuà shì duōshao?', 'Xin hỏi số điện thoại của bạn là bao nhiêu?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '学', 'xué', 'Động từ', 'học', '现在很多人都在学中文！', 'Xiànzài hěn duō rén dōu zài xué Zhōngwén!', 'Hiện nay rất nhiều người đều đang học tiếng Trung!', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '小学', 'xiǎoxué', 'Danh từ', 'tiểu học', '我弟弟在那个小学上学。', 'Wǒ dìdi zài nàge xiǎoxué shàngxué.', 'Em trai tôi đi học ở trường tiểu học kia.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '小学生', 'xiǎoxuéshēng', 'Danh từ', 'học sinh tiểu học', '那些小朋友都是小学生。', 'Nàxiē xiǎopéngyǒu dōu shì xiǎoxuéshēng.', 'Những bạn nhỏ kia đều là học sinh tiểu học.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '中学', 'zhōngxué', 'Danh từ', 'trung học', '姐姐在中学读书。', 'Jiějie zài zhōngxué dúshū.', 'Chị gái học ở trường trung học.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27), '中学生', 'zhōngxuéshēng', 'Danh từ', 'học sinh trung học', '妹妹今年十三岁，是中学生了！', 'Mèimei jīnnián shísān suì, shì zhōngxuéshēng le!', 'Em gái năm nay mười ba tuổi, đã là học sinh trung học rồi!', 14);

-- Rebuild vocab_hanzi_map cleanly for Lessons 19-27
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HANYU_1A' AND l.lesson_number BETWEEN 19 AND 27
ON CONFLICT DO NOTHING;

-- Grammar Points for Lessons 19-27 (2 per lesson = 18 grammar points)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    -- Lesson 19
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'Đại từ kính ngữ 您 & Nhóm đại từ số nhiều + 们', '您 / 你们 / 他们 / 她们 / 它们',
     'Dùng 您 khi nói lịch sự với người lớn tuổi hoặc thầy cô (không thêm 们). Thêm hậu tố 们 vào 你/他/她/它 để chỉ số nhiều; lượng từ 只 dùng cho động vật nhỏ như mèo, chó.',
     '[{"zh":"老师，您好！请问您喝茶吗？","pinyin":"Lǎoshī, nín hǎo! Qǐngwèn nín hē chá ma?","vi":"Chào thầy/cô ạ! Xin hỏi thầy/cô dùng trà không?"},{"zh":"我家有两只小猫，它们很可爱！","pinyin":"Wǒ jiā yǒu liǎng zhī xiǎo māo, tāmen hěn kě''ài!","vi":"Nhà tôi có hai chú mèo nhỏ, chúng rất đáng yêu!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'Phương vị 边 (这边, 那边, 外边) & Trợ từ đề nghị 吧', 'Chủ ngữ + 在 + 这边 / 那边 / 外边 · Câu + 吧！',
     'Ghép 这/那/外 với 边 để chỉ phương hướng gần-xa hoặc bên ngoài. Trợ từ 吧 đặt cuối câu để đề nghị hoặc rủ rê nhẹ nhàng ("nhé, đi").',
     '[{"zh":"外边很冷，我们坐这边吧！","pinyin":"Wàibian hěn lěng, wǒmen zuò zhèbiān ba!","vi":"Bên ngoài rất lạnh, chúng ta ngồi bên này nhé!"},{"zh":"图书馆在学校那边。","pinyin":"Túshūguǎn zài xuéxiào nàbiān.","vi":"Thư viện ở phía bên kia trường học."}]'::jsonb, 2),

    -- Lesson 20
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'Hệ thống chỉ định 这个 / 那个 / 哪个 & Nơi chốn 这里 / 哪里', '这/那/哪 + 个 / 些 / 里 / 儿',
     'Đây/Kia/Nào kết hợp linh hoạt với 个 (số ít), 些 (số nhiều) hoặc 里 / 儿 (địa điểm). Số thứ tự tạo bằng 第 + Số đếm (第一, 第二...).',
     '[{"zh":"这些汉语书非常好看！","pinyin":"Zhèxiē Hànyǔ shū fēicháng hǎokàn!","vi":"Những quyển sách tiếng Hán này vô cùng hay!"},{"zh":"请问，我们的老师在哪里？","pinyin":"Qǐngwèn, wǒmen de lǎoshī zài nǎlǐ?","vi":"Xin hỏi thầy/cô giáo của chúng ta ở đâu ạ?"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'Phó từ 还 (vẫn/còn) & Động từ 知道 / 找', 'Chủ ngữ + 还 + Động từ · 知道 + Mệnh đề',
     '还 đứng trước động từ để chỉ sự bổ sung hoặc trạng thái vẫn còn tiếp diễn. Phủ định của 知道 là 不知道 (chứ không dùng 没知道).',
     '[{"zh":"我不知道他去哪里找书了。","pinyin":"Wǒ bù zhīdào tā qù nǎlǐ zhǎo shū le.","vi":"Tôi không biết anh ấy đi đâu tìm sách rồi."},{"zh":"我还想买一个大杯子。","pinyin":"Wǒ hái xiǎng mǎi yí gè dà bēizi.","vi":"Tôi vẫn muốn mua thêm một cái cốc lớn."}]'::jsonb, 2),

    -- Lesson 21
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'Các buổi, bữa ăn trong ngày & Thời lượng 小时', '早上 / 白天 / 晚上 · Số từ + 个 + 小时',
     'Phân biệt 点 (giờ trên đồng hồ, ví dụ 七点) và 小时 (khoảng thời lượng, ví dụ 两个小时, cần lượng từ 个 ở giữa).',
     '[{"zh":"我早上七点起床，七点半吃早饭。","pinyin":"Wǒ zǎoshang qī diǎn qǐchuáng, qī diǎn bàn chī zǎofàn.","vi":"Sáng 7 giờ tôi thức dậy, 7 giờ rưỡi ăn bữa sáng."},{"zh":"晚上我学习两个小时汉语。","pinyin":"Wǎnshang wǒ xuéxí liǎng gè xiǎoshí Hànyǔ.","vi":"Buổi tối tôi học hai tiếng tiếng Hán."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'Thì hiện tại tiếp diễn 正在 + Động từ + 呢', 'Chủ ngữ + 正在 + Động từ (+ Tân ngữ) + 呢',
     'Dùng 正在 trước động từ (có thể thêm 呢 ở cuối câu) để nhấn mạnh hành động đang diễn ra ngay lúc nói.',
     '[{"zh":"妈妈正在做晚饭呢！","pinyin":"Māma zhèngzài zuò wǎnfàn ne!","vi":"Mẹ đang nấu bữa tối đấy!"},{"zh":"星期天爸爸正在家看电视呢。","pinyin":"Xīngqītiān bàba zhèngzài jiā kàn diànshì ne.","vi":"Chủ nhật bố đang xem tivi ở nhà."}]'::jsonb, 2),

    -- Lesson 22
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'Hỏi số thành viên gia đình với 口 & Phân biệt 男 / 女', '家有 + Số từ + 口人 · 男/女 + Danh từ',
     '口 là lượng từ chuyên dùng để đếm nhân khẩu trong gia đình. 男 (nam) và 女 (nữ) đứng trước danh từ chỉ người (男同学, 女朋友, 男朋友).',
     '[{"zh":"我家有五口人，我有一个弟弟。","pinyin":"Wǒ jiā yǒu wǔ kǒu rén, wǒ yǒu yí gè dìdi.","vi":"Nhà tôi có năm người, tôi có một em trai."},{"zh":"女士们，大家好！我叫小明。","pinyin":"Nǚshìmen, dàjiā hǎo! Wǒ jiào Xiǎomíng.","vi":"Thưa quý cô quý bà, xin chào mọi người! Tôi tên Tiểu Minh."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'Sở hữu trong căn phòng (房间) & Ngôn ngữ 中文', '房间里有... · 说 / 学 + 中文',
     '中文 dùng phổ biến trong giao tiếp chỉ tiếng Trung nói chung (cả nghe, nói, đọc, viết). Kết hợp 里 để mô tả đồ vật trong phòng.',
     '[{"zh":"我弟弟的房间里有很多中文书。","pinyin":"Wǒ dìdi de fángjiān lǐ yǒu hěn duō Zhōngwén shū.","vi":"Trong phòng em trai tôi có rất nhiều sách tiếng Trung."},{"zh":"这些小朋友中文说得真好！","pinyin":"Zhèxiē xiǎopéngyǒu Zhōngwén shuō de zhēn hǎo!","vi":"Các bạn nhỏ này nói tiếng Trung giỏi thật!"}]'::jsonb, 2),

    -- Lesson 23
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'Phân biệt 有点儿 + Tính từ vs Động từ + 一下 / 一些', '有点儿 + Tính từ · Động từ + 一下',
     '有点儿 đứng TRƯỚC tính từ (thường mang nghĩa hơi phàn nàn: 有点儿冷, 有点儿贵); trong khi 一下 đứng SAU động từ mang sắc thái thử/nhẹ nhàng (看一下).',
     '[{"zh":"今天早上有点儿冷，多喝热牛奶吧。","pinyin":"Jīntiān zǎoshang yǒudiǎnr lěng, duō hē rè niúnǎi ba.","vi":"Sáng nay hơi lạnh, uống nhiều sữa bò nóng nhé."},{"zh":"请我看一下你买的包子。","pinyin":"Qǐng kàn yíxià zhège bāozi.","vi":"Hãy xem thử cái bánh bao này một chút."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'Cấu trúc liệt kê với 有的... 有的... & Định lượng 一半 / 有些', '有的 + ...，有的 + ...',
     'Dùng 有的... 有的... để phân loại một tập hợp ("có cái thì..., có cái thì..."); 一半 chỉ 50% (một nửa).',
     '[{"zh":"这些苹果，有的大，有的小，都很好吃！","pinyin":"Zhèxiē píngguǒ, yǒude dà, yǒude xiǎo, dōu hěn hǎochī!","vi":"Mấy quả táo này, quả thì to, quả thì nhỏ, đều rất ngon!"},{"zh":"早上我吃一半面包，你吃一半吧。","pinyin":"Zǎoshang wǒ chī yíbàn miànbāo, nǐ chī yíbàn ba.","vi":"Buổi sáng tôi ăn nửa cái bánh mì, bạn ăn nửa kia nhé."}]'::jsonb, 2),

    -- Lesson 24
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'Số đếm hàng trăm 百 & Đơn vị tiền 元 / 块', 'Số + 百 + ... + 元 / 块',
     'Khi nói tiền trong văn viết hoặc giá niêm yết trang trọng dùng 元, văn nói dùng 块. Trước động từ 不要 dùng để khuyên ngăn lịch sự ("đừng...").',
     '[{"zh":"这本书一百二十元，太贵了！","pinyin":"Zhè běn shū yìbǎi èrshí yuán, tài guì le!","vi":"Quyển sách này 120 tệ, đắt quá!"},{"zh":"那家超市的东西很便宜，不要去贵店。","pinyin":"Nà jiā chāoshì de dōngxi hěn piányi, búyào qù guì diàn.","vi":"Đồ của siêu thị kia rất rẻ, đừng đi tiệm đắt."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'Mốc thời gian 去年 / 明年 & Thời gian + 前 / 后', 'Khoảng thời gian + 前 / 后',
     'Từ chỉ phương hướng thời gian 前 (trước) và 后 (sau) đặt SAU mốc thời gian hoặc động từ ("十分钟后": 10 phút sau).',
     '[{"zh":"去年我住在越南，明年我去北京。","pinyin":"Qùnián wǒ zhù zài Yuènán, míngnián wǒ qù Běijīng.","vi":"Năm ngoái tôi sống ở Việt Nam, năm sau tôi đi Bắc Kinh."},{"zh":"一小时后我们去书店买中文书。","pinyin":"Yì xiǎoshí hòu wǒmen qù shūdiàn mǎi Zhōngwén shū.","vi":"Một tiếng sau chúng ta đi hiệu sách mua sách tiếng Trung."}]'::jsonb, 2),

    -- Lesson 25
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'Phân biệt 买 (mua) & 卖 (bán) · Lượng từ 件 với quần áo', '买 / 卖 · Số từ + 件 + 衣服',
     '买 (mǎi - thanh 3) là mua; 卖 (mài - thanh 4, có thêm chữ 十 phía trên) là bán. Quần áo dùng lượng từ 件 (一件衣服).',
     '[{"zh":"这家店卖漂亮衣服，我买了两件。","pinyin":"Zhè diàn mài piàoliang yīfu, wǒ mǎi le liǎng jiàn.","vi":"Cửa hàng này bán quần áo đẹp, tôi đã mua hai chiếc."},{"zh":"今天冷，快穿这件新衣服吧！","pinyin":"Jīntiān lěng, kuài chuān zhè jiàn xīn yīfu ba!","vi":"Hôm nay lạnh, mau mặc chiếc áo mới này vào đi!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'Bổ ngữ kết quả 听见 & Phó từ 再 (lặp lại tương lai)', '听见 + Tân ngữ · 再 + Động từ',
     '听 (nghe - hành động) khác 听见 (nghe thấy rõ kết quả). 再 dùng trước động từ để chỉ sự lặp lại ở TƯƠNG LAI ("lại làm nữa").',
     '[{"zh":"你听见她唱的歌了吗？真好听！","pinyin":"Nǐ tīngjiàn tā chàng de gē le ma? Zhēn hǎotīng!","vi":"Bạn có nghe thấy bài hát cô ấy hát chưa? Hay thật đấy!"},{"zh":"北京真好玩儿，明年我们再来！","pinyin":"Běijīng zhēn hǎowánr, míngnián wǒmen zài lái!","vi":"Bắc Kinh vui thật, năm sau chúng ta lại đến nhé!"}]'::jsonb, 2),

    -- Lesson 26
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'Cặp từ trái nghĩa học tập & công việc: 上课/下课 & 上班/下班', '上课 ↔ 下课 · 上班 ↔ 下班',
     'Động từ ly hợp rất tiện dụng trong HSK 1: 上 mở đầu hoạt động (vào lớp/đi làm), 下 kết thúc hoạt động (tan học/tan làm).',
     '[{"zh":"妹妹八点上课，十一点半下课。","pinyin":"Mèimei bā diǎn shàngkè, shíyī diǎn bàn xiàkè.","vi":"Em gái 8 giờ vào lớp, 11 giờ rưỡi tan học."},{"zh":"爸爸晚上六点下班回家。","pinyin":"Bàba wǎnshang liù diǎn xiàbān huí jiā.","vi":"Bố 6 giờ tối tan làm về nhà."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'Hỏi đáp lịch sự với 问 / 问题 & Công việc 事 / 没事', '问 + Ai + 问题 · 有事 / 没事',
     'Dùng 有点儿事 để từ chối khéo vì có việc bận; đáp 没事 ("không có việc gì đâu / ổn mà") để trấn an người khác.',
     '[{"zh":"对不起，我今天有点儿事！没事，明天见！","pinyin":"Duìbuqǐ, wǒ jīntiān yǒudiǎnr shì! Méishì, míngtiān jiàn!","vi":"Xin lỗi, hôm nay tôi có chút việc! Không sao, mai gặp!"},{"zh":"我是大学生，我常常在大学图书馆读书。","pinyin":"Wǒ shì dàxuéshēng, wǒ chángcháng zài dàxué túshūguǎn dúshū.","vi":"Tôi là sinh viên đại học, tôi thường đọc sách ở thư viện đại học."}]'::jsonb, 2),

    -- Lesson 27
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'Chăm sóc sức khỏe: 生病 / 看病 / 休息 & Cấp học 小学/中学', '生病了 → 去医院看病 → 在家休息',
     'Học trọn bộ từ chỉ bậc học: 小学 (tiểu học) → 中学 (trung học) → 大学 (đại học), tương ứng 小学生, 中学生, 大学生.',
     '[{"zh":"弟弟生病了，他和妈妈去医院看病。","pinyin":"Dìdi shēngbìng le, tā hé māma qù yīyuàn kànbìng.","vi":"Em trai bị ốm rồi, em ấy cùng mẹ đi bệnh viện khám bệnh."},{"zh":"医生说多喝热水，回家休息两天。","pinyin":"Yīshēng shuō duō hē rè shuǐ, huí jiā xiūxi liǎng tiān.","vi":"Bác sĩ bảo uống nhiều nước nóng, về nhà nghỉ ngơi hai ngày."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'Thời tiết 下雨 / 下雪 & Phương tiện 坐火车 + 到 + Địa điểm', '下雪 / 下雨 · 坐火车到 + Địa điểm',
     'Động từ 下 dùng cho các hiện tượng rơi từ trên trời (下雨, 下雪). Động từ 到 biểu thị điểm đến cả về không gian lẫn thời gian.',
     '[{"zh":"北京今天下雪了，我们坐火车到北京去看雪吧！","pinyin":"Běijīng jīntiān xià xuě le, wǒmen zuò huǒchē dào Běijīng qù kàn xuě ba!","vi":"Hôm nay Bắc Kinh có tuyết rơi, chúng ta đi tàu hỏa tới Bắc Kinh ngắm tuyết nhé!"},{"zh":"请问，你的电话是多少？","pinyin":"Qǐngwèn, nǐ de diànhuà shì duōshao?","vi":"Xin hỏi số điện thoại của bạn là bao nhiêu?"}]'::jsonb, 2);

-- Exercises for Lessons 19-27 (each: 5 REORDER, 3 CLOZE, 3 TRANSLATION, 2 SENTENCE_WRITE, 1 ESSAY + 2 PASSAGE_TRANSLATION on L21, L24, L27)
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- LESSON 19 (Allowed: L1-18 + 您 它 吧 边 外 只)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu chào lịch sự: Chào thầy/cô ạ! Mời ngài ngồi bên này.","tokens":["坐这边","您","请","老师好"],"pinyin":"Lǎoshī hǎo! Qǐng nín zuò zhèbiān.","meaningVi":"Chào thầy/cô! Mời ngài ngồi bên này."}'::jsonb, '["老师好请您坐这边","请老师好您坐这边"]'::jsonb, '[]'::jsonb, 19, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mọi người đều đang ở thư viện đọc sách.","tokens":["读书","都在","大家","图书馆"],"pinyin":"Dàjiā dōu zài túshūguǎn kàn shū.","meaningVi":"Mọi người đều đang ở thư viện đọc sách."}'::jsonb, '["大家都在图书馆读书"]'::jsonb, '[]'::jsonb, 19, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bên ngoài trời rất lạnh, chúng ta uống trà nóng nhé!","tokens":["喝热茶吧","我们","很冷","外边"],"pinyin":"Wàibian hěn lěng, wǒmen hē rè chá ba!","meaningVi":"Bên ngoài rất lạnh, chúng ta uống trà nóng nhé!"}'::jsonb, '["外边很冷我们喝热茶吧"]'::jsonb, '[]'::jsonb, 19, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Nhà tôi có một chú mèo nhỏ, nó rất thích uống sữa/chơi.","tokens":["喜欢玩","一只小猫","它很","我家有"],"pinyin":"Wǒ jiā yǒu yì zhī xiǎo māo, tā hěn xǐhuan wán.","meaningVi":"Nhà tôi có một chú mèo nhỏ, nó rất thích chơi."}'::jsonb, '["我家有一只小猫它很喜欢玩"]'::jsonb, '[]'::jsonb, 19, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Các cô ấy đều là bạn học của tôi.","tokens":["我的同学","都是","她们"],"pinyin":"Tāmen dōu shì wǒ de tóngxué.","meaningVi":"Các cô ấy đều là bạn học của tôi."}'::jsonb, '["她们都是我的同学"]'::jsonb, '[]'::jsonb, 19, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"老师，____好！请问喝水吗？","options":["您","它","吧","只"],"pinyin":"Lǎoshī, nín hǎo!","meaningVi":"Chào thầy/cô ạ! Xin hỏi uống nước không ạ?"}'::jsonb, '["您"]'::jsonb, '[]'::jsonb, 19, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"桌子下面有两____小猫，它们真可爱！","options":["只","本","岁","个"],"pinyin":"Zhuōzi xiàmiàn yǒu liǎng zhī xiǎo māo!","meaningVi":"Dưới bàn có hai chú mèo nhỏ, chúng thật đáng yêu!"}'::jsonb, '["只"]'::jsonb, '[]'::jsonb, 19, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"我们一起回家____！","options":["吧","吗","呢","的"],"pinyin":"Wǒmen yìqǐ huí jiā ba!","meaningVi":"Chúng ta cùng về nhà nhé!"}'::jsonb, '["吧"]'::jsonb, '[]'::jsonb, 19, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'TRANSLATION', 1, '{"meaningVi":"Các bạn đều là bạn tốt của tôi, mời ngồi bên này nhé!","pinyin":"Nǐmen dōu shì wǒ de hǎo péngyou, qǐng zuò zhèbiān ba!"}'::jsonb, '["你们都是我的好朋友请坐这边吧"]'::jsonb, '[]'::jsonb, 19, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'TRANSLATION', 2, '{"meaningVi":"Nhà hàng ở đằng kia, bên ngoài hơi lạnh một chút.","pinyin":"Fàndiàn zài nàbiān, wàibian yǒu yìdiǎnr lěng."}'::jsonb, '["饭店在那边外边有一点儿冷","饭店在那边外边很冷"]'::jsonb, '[]'::jsonb, 19, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'TRANSLATION', 2, '{"meaningVi":"Mọi người đều thích con chó nhỏ này, nó rất thông minh/ngoan.","pinyin":"Dàjiā dōu xǐhuan zhè zhī xiǎo gǒu, tā hěn hǎo."}'::jsonb, '["大家都喜欢这只小狗它很好"]'::jsonb, '[]'::jsonb, 19, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"大家好！我们去那边坐吧！","pinyin":"Dàjiā hǎo! Wǒmen qù nàbiān zuò ba!","meaningVi":"Chào mọi người! Chúng ta qua bên kia ngồi nhé!","highlightVocab":["大家","那边","吧"]}'::jsonb, '["大家好我们去那边坐吧"]'::jsonb, '[]'::jsonb, 19, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"老师，您好！我家有两只小猫。","pinyin":"Lǎoshī, nín hǎo! Wǒ jiā yǒu liǎng zhī xiǎo māo.","meaningVi":"Chào thầy ạ! Nhà em có hai chú mèo nhỏ.","highlightVocab":["您","只"]}'::jsonb, '["老师您好我家有两只小猫"]'::jsonb, '[]'::jsonb, 19, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 19),
     'ESSAY', 2, '{"topicVi":"Viết đoạn hội thoại chào hỏi lịch sự với thầy cô (您) và giới thiệu thú cưng của nhà bạn (只, 它, 它们) cùng bạn bè (大家, 这边, 吧).","requiredWords":["您","大家","这边","外边","只","它","吧"],"grammarHints":["Chủ ngữ + 坐这边 / 在那边","Lượng từ 只 + 小猫 / 小狗"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 19, 40),

    -- =========================================================================
    -- LESSON 20 (Allowed: L1-19 + 第 找 知 道 还 非)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin hỏi thư viện ở đâu vậy?","tokens":["在哪里","图书馆","请问"],"pinyin":"Qǐngwèn, túshūguǎn zài nǎlǐ?","meaningVi":"Xin hỏi thư viện ở đâu vậy?"}'::jsonb, '["请问图书馆在哪里"]'::jsonb, '[]'::jsonb, 20, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Quyển sách này vô cùng hay!","tokens":["非常好看","汉语书","这个","这本"],"pinyin":"Zhè běn Hànyǔ shū fēicháng hǎokàn!","meaningVi":"Quyển sách tiếng Hán này vô cùng hay!"}'::jsonb, '["这本汉语书非常好看","这个汉语书非常好看"]'::jsonb, '[]'::jsonb, 20, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi không biết cô ấy đi đâu tìm mèo rồi.","tokens":["找小猫了","去哪儿","不知道","她"],"pinyin":"Wǒ bù zhīdào tā qù nǎr zhǎo xiǎo māo le.","meaningVi":"Tôi không biết cô ấy đi đâu tìm mèo nhỏ rồi."}'::jsonb, '["我不知道她去哪儿找小猫了","不知道她去哪儿找小猫了"]'::jsonb, '[]'::jsonb, 20, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Mấy cái cốc này là của tôi, mấy cái kia là của bạn học.","tokens":["是同学的","那个","那些","这些杯子是我的"],"pinyin":"Zhèxiē bēizi shì wǒ de, nàxiē shì tóngxué de.","meaningVi":"Mấy cái cốc này là của tôi, mấy cái kia là của bạn học."}'::jsonb, '["这些杯子是我的那些是同学的"]'::jsonb, '[]'::jsonb, 20, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi vẫn muốn mua một ít táo ở đây.","tokens":["买水果","这里","在","我还想"],"pinyin":"Wǒ hái xiǎng zài zhèlǐ mǎi shuǐguǒ.","meaningVi":"Tôi vẫn muốn mua hoa quả ở đây."}'::jsonb, '["我还想在这里买水果"]'::jsonb, '[]'::jsonb, 20, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"我____他叫什么名字，他是我的新同学。","options":["知道","找","还","第"],"pinyin":"Wǒ zhīdào tā jiào shénme míngzi.","meaningVi":"Tôi biết anh ấy tên là gì, anh ấy là bạn học mới của tôi."}'::jsonb, '["知道"]'::jsonb, '[]'::jsonb, 20, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"老师在找他的手机，你看____在哪里？","options":["那个","这里","这些","知道"],"pinyin":"Nǐ kàn nàge zài nǎlǐ?","meaningVi":"Thầy giáo đang tìm điện thoại, bạn xem cái đó ở đâu?"}'::jsonb, '["那个"]'::jsonb, '[]'::jsonb, 20, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"认识大家我____高兴！","options":["非常","哪里","第","找"],"pinyin":"Rènshi dàjiā wǒ fēicháng gāoxìng!","meaningVi":"Quen biết mọi người tôi vô cùng vui!"}'::jsonb, '["非常"]'::jsonb, '[]'::jsonb, 20, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'TRANSLATION', 1, '{"meaningVi":"Mời lại chỗ này ngồi nhé, ở đây rất tốt.","pinyin":"Qǐng lái zhèr zuò ba, zhèlǐ hěn hǎo."}'::jsonb, '["请来这儿坐吧这里很好","来这儿坐吧这里很好"]'::jsonb, '[]'::jsonb, 20, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'TRANSLATION', 2, '{"meaningVi":"Tôi vẫn chưa quen những chữ Hán kia.","pinyin":"Wǒ hái bú rènshi nàxiē Hànzì."}'::jsonb, '["我还不认识那些汉字"]'::jsonb, '[]'::jsonb, 20, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'TRANSLATION', 2, '{"meaningVi":"Bạn là học sinh nước nào?","pinyin":"Nǐ shì nǎge guójiā de xuéshēng?"}'::jsonb, '["你是哪个国家的学生","你是哪国学生"]'::jsonb, '[]'::jsonb, 20, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"请问，北京饭店在哪里？","pinyin":"Qǐngwèn, Běijīng fàndiàn zài nǎlǐ?","meaningVi":"Xin hỏi khách sạn Bắc Kinh ở đâu ạ?","highlightVocab":["请问","哪里"]}'::jsonb, '["请问北京饭店在哪里"]'::jsonb, '[]'::jsonb, 20, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"这些书非常好，我还要再看。","pinyin":"Zhèxiē shū fēicháng hǎo, wǒ hái yào kàn.","meaningVi":"Những quyển sách này rất hay, tôi vẫn muốn xem thêm.","highlightVocab":["这些","非常","还"]}'::jsonb, '["这些书非常好我还要再看","这些书非常好我还要看"]'::jsonb, '[]'::jsonb, 20, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 20),
     'ESSAY', 2, '{"topicVi":"Viết đoạn mô tả đồ vật trong phòng hoặc trên bàn bằng 这个, 那个, 这些, 那些, 这里, 哪儿 và kể chuyện đi tìm đồ bị thất lạc (找, 知道).","requiredWords":["这个","那个","这里","哪里","这些","找","知道","非常"],"grammarHints":["不知道 + Ai + 在哪里","Chủ ngữ + 还 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 20, 40),

    -- =========================================================================
    -- LESSON 21 (Allowed: L1-20 + 早 床 晚 间 日 正) + PASSAGE MILESTONE #7
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Buổi sáng bảy giờ tôi thức dậy.","tokens":["起床","七点","我","早上"],"pinyin":"Wǒ zǎoshang qī diǎn qǐchuáng.","meaningVi":"Buổi sáng bảy giờ tôi thức dậy."}'::jsonb, '["我早上七点起床","早上七点我起床"]'::jsonb, '[]'::jsonb, 21, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mẹ đang ở nhà nấu cơm tối.","tokens":["做晚饭呢","正在家","妈妈"],"pinyin":"Māma zhèngzài jiā zuò wǎnfàn ne.","meaningVi":"Mẹ đang ở nhà làm bữa tối."}'::jsonb, '["妈妈正在家做晚饭呢"]'::jsonb, '[]'::jsonb, 21, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Ban ngày tôi học hai tiếng tiếng Hán.","tokens":["两个小时汉语","学","我","白天"],"pinyin":"Báitiān wǒ xué liǎng gè xiǎoshí Hànyǔ.","meaningVi":"Ban ngày tôi học hai tiếng tiếng Hán."}'::jsonb, '["白天我学两个小时汉语","我白天学两个小时汉语"]'::jsonb, '[]'::jsonb, 21, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chủ nhật chúng tôi cùng đi ăn cơm trưa.","tokens":["吃午饭吧","一起去","我们","星期日"],"pinyin":"Xīngqīrì wǒmen yìqǐ qù chī wǔfàn ba!","meaningVi":"Chủ nhật chúng ta cùng đi ăn cơm trưa nhé!"}'::jsonb, '["星期日我们一起去吃午饭吧"]'::jsonb, '[]'::jsonb, 21, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bây giờ muộn quá rồi, mau ngủ đi!","tokens":["快睡吧","太晚了","现在"],"pinyin":"Xiànzài tài wǎn le, kuài shuì ba!","meaningVi":"Bây giờ muộn quá rồi, mau ngủ đi!"}'::jsonb, '["现在太晚了快睡吧"]'::jsonb, '[]'::jsonb, 21, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"我早上七点____，七点半吃早饭。","options":["起床","睡觉","下午","晚上"],"pinyin":"Wǒ zǎoshang qī diǎn qǐchuáng.","meaningVi":"Tôi 7 giờ sáng thức dậy, 7 giờ rưỡi ăn sáng."}'::jsonb, '["起床"]'::jsonb, '[]'::jsonb, 21, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"今天____我看了三个小时的汉语书！","options":["晚上","早饭","时间","起床"],"pinyin":"Jīntiān wǎnshang wǒ kàn le sān gè xiǎoshí de shū!","meaningVi":"Tối nay tôi đã đọc sách tiếng Hán ba tiếng đồng hồ!"}'::jsonb, '["晚上"]'::jsonb, '[]'::jsonb, 21, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"妹妹____家里写汉字呢。","options":["正在","小时","星期天","早饭"],"pinyin":"Mèimei zhèngzài jiā lǐ xiě Hànzì ne.","meaningVi":"Em gái đang ở nhà viết chữ Hán."}'::jsonb, '["正在"]'::jsonb, '[]'::jsonb, 21, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'TRANSLATION', 1, '{"meaningVi":"Tôi rất bận, không có thời gian xem tivi.","pinyin":"Wǒ hěn máng, méiyǒu shíjiān kàn diànshì."}'::jsonb, '["我很忙没有时间看电视"]'::jsonb, '[]'::jsonb, 21, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'TRANSLATION', 2, '{"meaningVi":"Chủ nhật tôi muốn ngủ tám tiếng đồng hồ.","pinyin":"Xīngqītiān wǒ xiǎng shuì bā gè xiǎoshí."}'::jsonb, '["星期天我想睡八个小时","星期日我想睡八个小时"]'::jsonb, '[]'::jsonb, 21, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'TRANSLATION', 2, '{"meaningVi":"Ban ngày bố ở bệnh viện làm việc, buổi tối về nhà ăn cơm tối.","pinyin":"Báitiān bàba zài yīyuàn gōngzuò, wǎnshang huí jiā chī wǎnfàn."}'::jsonb, '["白天爸爸在医院工作晚上回家吃晚饭"]'::jsonb, '[]'::jsonb, 21, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我早上七点起床吃早饭。","pinyin":"Wǒ zǎoshang qī diǎn qǐchuáng chī zǎofàn.","meaningVi":"Buổi sáng 7 giờ tôi thức dậy ăn bữa sáng.","highlightVocab":["早上","起床","早饭"]}'::jsonb, '["我早上七点起床吃早饭"]'::jsonb, '[]'::jsonb, 21, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"妈妈正在家做晚饭呢！","pinyin":"Māma zhèngzài jiā zuò wǎnfàn ne!","meaningVi":"Mẹ đang nấu bữa tối ở nhà đấy!","highlightVocab":["正在","晚饭"]}'::jsonb, '["妈妈正在家做晚饭呢"]'::jsonb, '[]'::jsonb, 21, 26),

    -- Lesson 21 Reading Passage 1 (Cumulative Bài 1-21)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Một ngày Chủ nhật bận rộn của tôi",
       "milestoneLabel": "Cột mốc 3 bài · Bài 19–21 (Phạm vi Bài 1–21)",
       "passageZh": "今天是星期日，早上八点我起床。爸爸妈妈正在桌子边上喝热茶，吃早饭。白天我没有太多时间，我要在图书馆学习两个小时的汉语。下午两点，我给中国朋友打电话，请他们来这边一起吃午饭和水果。",
       "passagePinyin": "Jīntiān shì Xīngqīrì, zǎoshang bā diǎn wǒ qǐchuáng. Bàba māma zhèngzài zhuōzi biān shàng hē rè chá, chī zǎofàn. Báitiān wǒ méiyǒu tài duō shíjiān, wǒ yào zài túshūguǎn xuéxí liǎng gè xiǎoshí de Hànyǔ. Xiàwǔ liǎng diǎn, wǒ gěi Zhōngguó péngyou dǎ diànhuà, qǐng tāmen lái zhèbiān yìqǐ chī wǔfàn hé shuǐguǒ.",
       "referenceVi": "Hôm nay là Chủ nhật, 8 giờ sáng tôi thức dậy. Bố mẹ đang ở bên bàn uống trà nóng, ăn sáng. Ban ngày tôi không có quá nhiều thời gian, tôi cần học hai tiếng tiếng Hán ở thư viện. 2 giờ chiều, tôi gọi điện thoại cho bạn Trung Quốc, mời họ qua bên này cùng ăn bữa trưa và hoa quả.",
       "keyPointsVi": ["Hôm nay Chủ nhật, 8 giờ sáng thức dậy", "Bố mẹ đang uống trà nóng, ăn sáng bên bàn", "Ban ngày học 2 tiếng tiếng Hán ở thư viện", "2 giờ chiều gọi điện mời bạn Trung Quốc sang ăn trưa và hoa quả"],
       "vocabFocus": ["星期日", "早上", "起床", "正在", "早饭", "白天", "时间", "小时", "这边", "午饭"],
       "sentencePairs": [
         {"zh": "今天是星期日，早上八点我起床。", "pinyin": "Jīntiān shì Xīngqīrì, zǎoshang bā diǎn wǒ qǐchuáng.", "vi": "Hôm nay là Chủ nhật, 8 giờ sáng tôi thức dậy."},
         {"zh": "爸爸妈妈正在桌子边上喝热茶，吃早饭。", "pinyin": "Bàba māma zhèngzài zhuōzi biān shàng hē rè chá, chī zǎofàn.", "vi": "Bố mẹ đang uống trà nóng và ăn sáng bên cạnh bàn."},
         {"zh": "白天我没有太多时间，我要在图书馆学习两个小时的汉语。", "pinyin": "Báitiān wǒ méiyǒu tài duō shíjiān, wǒ yào zài túshūguǎn xuéxí liǎng gè xiǎoshí de Hànyǔ.", "vi": "Ban ngày tôi không có quá nhiều thời gian, tôi phải học hai tiếng tiếng Hán ở thư viện."},
         {"zh": "下午两点，我给中国朋友打电话，请他们来这边一起吃午饭和水果。", "pinyin": "Xiàwǔ liǎng diǎn, wǒ gěi Zhōngguó péngyou dǎ diànhuà, qǐng tāmen lái zhèbiān yìqǐ chī wǔfàn hé shuǐguǒ.", "vi": "2 giờ chiều tôi gọi điện cho bạn Trung Quốc, mời họ tới bên này cùng ăn trưa và hoa quả."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 30),

    -- Lesson 21 Reading Passage 2 (Cumulative Bài 1-21)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Tìm chú mèo nhỏ và buổi tối ấm áp",
       "milestoneLabel": "Cột mốc 3 bài · Bài 19–21 (Phạm vi Bài 1–21)",
       "passageZh": "晚上七点，外边很冷，我们正在家吃晚饭。大家不知道那只可爱的小猫去哪里了。妹妹去外边找，我看见它正在椅子那儿睡觉呢！十点半了，太晚了，我们也去睡吧！",
       "passagePinyin": "Wǎnshang qī diǎn, wàibian hěn lěng, wǒmen zhèngzài jiā chī wǎnfàn. Dàjiā bù zhīdào nà zhī kě''ài de xiǎo māo qù nǎlǐ le. Mèimei qù wàibian zhǎo, wǒ kànjiàn tā zhèngzài yǐzi nàr shuìjiào ne! Shí diǎn bàn le, tài wǎn le, wǒmen yě qù shuì ba!",
       "referenceVi": "7 giờ tối, bên ngoài rất lạnh, chúng tôi đang ăn bữa tối ở nhà. Mọi người không biết chú mèo nhỏ đáng yêu kia đi đâu rồi. Em gái đi tìm nó, tôi nhìn thấy nó đang ngủ ở chỗ cái ghế kia! Đã 10 giờ rưỡi rồi, muộn quá rồi, chúng ta cũng đi ngủ thôi!",
       "keyPointsVi": ["7 giờ tối bên ngoài lạnh, cả nhà đang ăn tối", "Không biết mèo nhỏ đi đâu", "Em gái ra ngoài tìm, thấy nó đang ngủ ở chỗ ghế", "10 giờ rưỡi quá muộn rồi, cùng đi ngủ thôi"],
       "vocabFocus": ["晚上", "外边", "正在", "晚饭", "知道", "只", "哪里", "找", "那儿", "睡"],
       "sentencePairs": [
         {"zh": "晚上七点，外边很冷，我们正在家吃晚饭。", "pinyin": "Wǎnshang qī diǎn, wàibian hěn lěng, wǒmen zhèngzài jiā chī wǎnfàn.", "vi": "7 giờ tối, bên ngoài rất lạnh, chúng tôi đang ăn tối ở nhà."},
         {"zh": "大家不知道那只可爱的小猫去哪里了。", "pinyin": "Dàjiā bù zhīdào nà zhī kě''ài de xiǎo māo qù nǎlǐ le.", "vi": "Mọi người không biết chú mèo nhỏ đáng yêu kia đi đâu rồi."},
         {"zh": "妹妹去外边找，我看见它正在椅子那儿睡觉呢！", "pinyin": "Mèimei qù wàibian zhǎo, wǒ kànjiàn tā zhèngzài yǐzi nàr shuìjiào ne!", "vi": "Em gái ra ngoài tìm, tôi thấy nó đang ngủ ở chỗ cái ghế kia!"},
         {"zh": "十点半了，太晚了，我们也去睡吧！", "pinyin": "Shí diǎn bàn le, tài wǎn le, wǒmen yě qù shuì ba!", "vi": "10 giờ rưỡi rồi, muộn quá rồi, chúng ta cũng đi ngủ thôi!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 21),
     'ESSAY', 2, '{"topicVi":"Kể về thời gian biểu một ngày của bạn từ lúc thức dậy (早上起床, 早饭), ban ngày (白天, 小时), bữa trưa/tối đến lúc ngủ (晚饭, 睡觉).","requiredWords":["早上","起床","早饭","白天","午饭","晚上","正在","小时"],"grammarHints":["Mốc giờ + 起床 / 吃早饭","正在 + Động từ + 呢"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 40),

    -- =========================================================================
    -- LESSON 22 (Allowed: L1-21 + 弟 男 孩 士 房 文)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Nhà tôi có năm người.","tokens":["五口人","有","我家"],"pinyin":"Wǒ jiā yǒu wǔ kǒu rén.","meaningVi":"Nhà tôi có năm người."}'::jsonb, '["我家有五口人"]'::jsonb, '[]'::jsonb, 22, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Em trai tôi năm nay chín tuổi rồi.","tokens":["九岁了","今年","我弟弟"],"pinyin":"Wǒ dìdi jīnnián jiǔ suì le.","meaningVi":"Em trai tôi năm nay chín tuổi rồi."}'::jsonb, '["我弟弟今年九岁了","今年我弟弟九岁了"]'::jsonb, '[]'::jsonb, 22, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Các bạn nhỏ đều rất thích học tiếng Trung.","tokens":["学中文","很喜欢","都","小朋友们"],"pinyin":"Xiǎopéngyǒumen dōu hěn xǐhuan xué Zhōngwén.","meaningVi":"Các bạn nhỏ đều rất thích học tiếng Trung."}'::jsonb, '["小朋友们都很喜欢学中文","小朋友们都喜欢学中文"]'::jsonb, '[]'::jsonb, 22, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Trong phòng của tôi có một cái bàn nhỏ.","tokens":["小桌子","有一个","里","我的房间"],"pinyin":"Wǒ de fángjiān lǐ yǒu yí gè xiǎo zhuōzi.","meaningVi":"Trong phòng của tôi có một cái bàn nhỏ."}'::jsonb, '["我的房间里有一个小桌子"]'::jsonb, '[]'::jsonb, 22, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bạn gái của anh ấy ở Bắc Kinh sống ba ngày.","tokens":["住了三天","在北京","他女朋友"],"pinyin":"Tā nǚpéngyou zài Běijīng zhù le sān tiān.","meaningVi":"Bạn gái anh ấy đã ở Bắc Kinh ba ngày."}'::jsonb, '["他女朋友在北京住了三天"]'::jsonb, '[]'::jsonb, 22, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"我家有四____人：爸爸、妈妈、弟弟和我。","options":["口","个","只","岁"],"pinyin":"Wǒ jiā yǒu sì kǒu rén.","meaningVi":"Nhà tôi có bốn người: bố, mẹ, em trai và tôi."}'::jsonb, '["口"]'::jsonb, '[]'::jsonb, 22, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"那个____同学正在图书馆学习中文呢。","options":["男","口","天","房"],"pinyin":"Nàge nán tóngxué zhèngzài túshūguǎn xuéxí Zhōngwén ne.","meaningVi":"Bạn học nam kia đang học tiếng Trung ở thư viện."}'::jsonb, '["男"]'::jsonb, '[]'::jsonb, 22, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"____，先生们，认识你们我非常高兴！","options":["女士们","朋友们","孩子们","房间的"],"pinyin":"Nǚshìmen, xiānshengmen, rènshi nǐmen wǒ fēicháng gāoxìng!","meaningVi":"Thưa quý bà, quý ông, rất vui được quen biết mọi người!"}'::jsonb, '["女士们"]'::jsonb, '[]'::jsonb, 22, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'TRANSLATION', 1, '{"meaningVi":"Xin chào! Tôi tên là Minh, tiếng Trung của tôi rất tốt.","pinyin":"Nǐ hǎo! Wǒ de Zhōngwén hěn hǎo."}'::jsonb, '["你好我的中文很好"]'::jsonb, '[]'::jsonb, 22, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'TRANSLATION', 2, '{"meaningVi":"Cuối tuần tôi cùng người nhà xem tivi ở nhà.","pinyin":"Zhōumò wǒ hé jiārén yìqǐ zài jiā kàn diànshì."}'::jsonb, '["周末我和家人一起在家看电视"]'::jsonb, '[]'::jsonb, 22, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'TRANSLATION', 2, '{"meaningVi":"Bạn trai của chị ấy là thầy giáo tiếng Trung.","pinyin":"Tā de nánpéngyou shì Zhōngwén lǎoshī."}'::jsonb, '["她的男朋友是中文老师","她男朋友是中文老师"]'::jsonb, '[]'::jsonb, 22, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我家有四口人，我有一个弟弟。","pinyin":"Wǒ jiā yǒu sì kǒu rén, wǒ yǒu yí gè dìdi.","meaningVi":"Nhà tôi có bốn người, tôi có một em trai.","highlightVocab":["口","弟弟"]}'::jsonb, '["我家有四口人我有一个弟弟"]'::jsonb, '[]'::jsonb, 22, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"妹妹的房间里有很多中文书。","pinyin":"Mèimei de fángjiān lǐ yǒu hěn duō Zhōngwén shū.","meaningVi":"Trong phòng em gái có rất nhiều sách tiếng Trung.","highlightVocab":["房间","中文"]}'::jsonb, '["妹妹的房间里有很多中文书"]'::jsonb, '[]'::jsonb, 22, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 22),
     'ESSAY', 2, '{"topicVi":"Giới thiệu đại gia đình (家人, 口, 弟弟, 男/女, 孩子) và căn phòng học tiếng Trung (房间, 中文) của bạn.","requiredWords":["家人","口","弟弟","孩子","房间","中文","你好"],"grammarHints":["我家有 + Số + 口人","房间里有..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 22, 40),

    -- =========================================================================
    -- LESSON 23 (Allowed: L1-22 + 包 鸡 蛋 牛 奶 条)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bữa sáng tôi thích ăn bánh bao và trứng gà.","tokens":["和鸡蛋","吃包子","我喜欢","早饭"],"pinyin":"Zǎofàn wǒ xǐhuan chī bāozi hé jīdàn.","meaningVi":"Bữa sáng tôi thích ăn bánh bao và trứng gà."}'::jsonb, '["早饭我喜欢吃包子和鸡蛋","我早饭喜欢吃包子和鸡蛋"]'::jsonb, '[]'::jsonb, 23, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mì sợi của nhà hàng này rất ngon!","tokens":["非常好吃","面条儿","这个饭店的"],"pinyin":"Zhège fàndiàn de miàntiáor fēicháng hǎochī!","meaningVi":"Mì sợi của nhà hàng này vô cùng ngon!"}'::jsonb, '["这个饭店的面条儿非常好吃"]'::jsonb, '[]'::jsonb, 23, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Trên bàn có một ít bánh mì và sữa bò.","tokens":["和牛奶","面包","有一些","桌子上"],"pinyin":"Zhuōzi shàng yǒu yìxiē miànbāo hé niúnǎi.","meaningVi":"Trên bàn có một ít bánh mì và sữa bò."}'::jsonb, '["桌子上有一些面包和牛奶"]'::jsonb, '[]'::jsonb, 23, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sáng nay hơi lạnh một chút, uống chút trà nóng nhé.","tokens":["喝热茶吧","有点儿冷","今天早上"],"pinyin":"Jīntiān zǎoshang yǒudiǎnr lěng, hē rè chá ba.","meaningVi":"Sáng nay hơi lạnh một chút, uống trà nóng nhé."}'::jsonb, '["今天早上有点儿冷喝热茶吧"]'::jsonb, '[]'::jsonb, 23, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Mời xem thử mấy chữ Hán này một chút.","tokens":["这些汉字","一下","请看"],"pinyin":"Qǐng kàn yíxià zhèxiē Hànzì.","meaningVi":"Mời xem thử những chữ Hán này một chút."}'::jsonb, '["请看一下这些汉字"]'::jsonb, '[]'::jsonb, 23, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"妈妈早上常常给我们做____，吃面包和牛奶。","options":["早饭","小时","房间","孩子"],"pinyin":"Māma zǎoshang chángcháng gěi wǒmen zuò zǎofàn.","meaningVi":"Buổi sáng mẹ thường làm bữa sáng cho chúng tôi."}'::jsonb, '["早饭"]'::jsonb, '[]'::jsonb, 23, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"今天的汉字____难写，但是我会学！","options":["有点儿","一些","一半","一下"],"pinyin":"Jīntiān de Hànzì yǒudiǎnr nán xiě.","meaningVi":"Chữ Hán hôm nay hơi khó viết một chút, nhưng tôi sẽ học!"}'::jsonb, '["有点儿"]'::jsonb, '[]'::jsonb, 23, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"这些水果你吃____，我吃一半吧！","options":["一半","有的","有些","早上"],"pinyin":"Zhèxiē shuǐguǒ nǐ chī yíbàn, wǒ chī yíbàn ba!","meaningVi":"Mấy quả này bạn ăn một nửa, tôi ăn một nửa nhé!"}'::jsonb, '["一半"]'::jsonb, '[]'::jsonb, 23, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'TRANSLATION', 1, '{"meaningVi":"Bố tôi rất thích nấu cơm cho cả nhà.","pinyin":"Wǒ bàba hěn xǐhuan gěi jiārén zuòfàn."}'::jsonb, '["我爸爸很喜欢给家人做饭","爸爸很喜欢做饭"]'::jsonb, '[]'::jsonb, 23, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'TRANSLATION', 2, '{"meaningVi":"Sáng nay em trai ăn một cái bánh bao, một quả trứng gà và uống sữa bò.","pinyin":"Jīntiān zǎoshang dìdi chī le yí gè bāozi, yí gè jīdàn, hē le niúnǎi."}'::jsonb, '["今天早上弟弟吃了一个包子一个鸡蛋喝了牛奶"]'::jsonb, '[]'::jsonb, 23, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'TRANSLATION', 2, '{"meaningVi":"Có một số bạn học rất thích ăn mì sợi.","pinyin":"Yǒuxiē tóngxué hěn xǐhuan chī miàntiáor."}'::jsonb, '["有些同学很喜欢吃面条儿","有的同学很喜欢吃面条儿"]'::jsonb, '[]'::jsonb, 23, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"饭店的面条儿和包子真好吃！","pinyin":"Fàndiàn de miàntiáor hé bāozi zhēn hǎochī!","meaningVi":"Mì sợi và bánh bao của nhà hàng ngon thật đấy!","highlightVocab":["面条儿","包子","好吃"]}'::jsonb, '["饭店的面条儿和包子真好吃"]'::jsonb, '[]'::jsonb, 23, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"桌子上有一杯牛奶和两个鸡蛋。","pinyin":"Zhuōzi shàng yǒu yì bēi niúnǎi hé liǎng gè jīdàn.","meaningVi":"Trên bàn có một cốc sữa bò và hai quả trứng gà.","highlightVocab":["牛奶","鸡蛋"]}'::jsonb, '["桌子上有一杯牛奶和两个鸡蛋"]'::jsonb, '[]'::jsonb, 23, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 23),
     'ESSAY', 2, '{"topicVi":"Kể về bữa sáng và bữa tối gia đình bạn tự nấu (做饭, 包子, 面包, 面条儿, 鸡蛋, 牛奶, 好吃), sử dụng 有点儿, 一些, 一半.","requiredWords":["做饭","包子","面包","鸡蛋","牛奶","好吃","一些"],"grammarHints":["有点儿 + Tính từ","有的..., 有的..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 23, 40),

    -- =========================================================================
    -- LESSON 24 (Allowed: L1-23 + 超 市 便 宜 百 元) + PASSAGE MILESTONE #8
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hoa quả của siêu thị này rất rẻ!","tokens":["非常便宜","水果","这家超市的","这个超市的"],"pinyin":"Zhège chāoshì de shuǐguǒ fēicháng piányi!","meaningVi":"Hoa quả của siêu thị này vô cùng rẻ!"}'::jsonb, '["这个超市的水果非常便宜"]'::jsonb, '[]'::jsonb, 24, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chiếc điện thoại kia giá chín trăm tệ.","tokens":["九百元","手机","那个"],"pinyin":"Nàge shǒujī jiǔbǎi yuán.","meaningVi":"Chiếc điện thoại kia chín trăm tệ."}'::jsonb, '["那个手机九百元"]'::jsonb, '[]'::jsonb, 24, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đắt quá rồi, đừng mua nhé!","tokens":["不要买","太贵了"],"pinyin":"Tài guì le, búyào mǎi!","meaningVi":"Đắt quá rồi, đừng mua!"}'::jsonb, '["太贵了不要买"]'::jsonb, '[]'::jsonb, 24, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Năm sau tôi cùng bạn gái đi Trung Quốc chơi.","tokens":["去中国玩","和女朋友","我","明年"],"pinyin":"Míngnián wǒ hé nǚpéngyou qù Zhōngguó wán.","meaningVi":"Năm sau tôi và bạn gái đi Trung Quốc chơi."}'::jsonb, '["明年我和女朋友去中国玩","我和女朋友明年去中国玩"]'::jsonb, '[]'::jsonb, 24, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Mười phút sau chúng ta đi hiệu sách nhé.","tokens":["去书店吧","我们","十分钟后"],"pinyin":"Shí fēnzhōng hòu wǒmen qù shūdiàn ba.","meaningVi":"Mười phút sau chúng ta đi hiệu sách nhé."}'::jsonb, '["十分钟后我们去书店吧"]'::jsonb, '[]'::jsonb, 24, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"妈妈下午去____买牛奶、面包和水果。","options":["超市","书店","前","百"],"pinyin":"Māma xiàwǔ qù chāoshì mǎi niúnǎi, miànbāo hé shuǐguǒ.","meaningVi":"Buổi chiều mẹ đi siêu thị mua sữa, bánh mì và hoa quả."}'::jsonb, '["超市"]'::jsonb, '[]'::jsonb, 24, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"这个东西太____了，三百元，我们不要买！","options":["贵","便宜","后","百"],"pinyin":"Zhège dōngxi tài guì le, búyào mǎi!","meaningVi":"Món đồ này đắt quá, 300 tệ, chúng ta đừng mua!"}'::jsonb, '["贵"]'::jsonb, '[]'::jsonb, 24, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"____八月我来这里工作，现在很好。","options":["去年","明年","哪些","那里"],"pinyin":"Qùnián bā yuè wǒ lái zhèlǐ gōngzuò.","meaningVi":"Tháng tám năm ngoái tôi tới đây làm việc."}'::jsonb, '["去年"]'::jsonb, '[]'::jsonb, 24, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'TRANSLATION', 1, '{"meaningVi":"Hiệu sách ở phía trước siêu thị, nơi đó có nhiều sách mới.","pinyin":"Shūdiàn zài chāoshì qiánmiàn, nàlǐ yǒu hěn duō xīn shū."}'::jsonb, '["书店在超市前面那里有很多新书"]'::jsonb, '[]'::jsonb, 24, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'TRANSLATION', 2, '{"meaningVi":"Bạn muốn mua những quyển sách nào? Ba quyển một trăm tệ, rẻ lắm!","pinyin":"Nǐ xiǎng mǎi nǎxiē shū? Sān běn yìbǎi yuán, hěn piányi!"}'::jsonb, '["你想买哪些书三本一百元很便宜"]'::jsonb, '[]'::jsonb, 24, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'TRANSLATION', 2, '{"meaningVi":"Hai năm trước tôi vẫn chưa biết viết chữ Hán.","pinyin":"Liǎng nián qián wǒ hái bú huì xiě Hànzì."}'::jsonb, '["两年前我还不会写汉字"]'::jsonb, '[]'::jsonb, 24, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"这家商店的衣服很便宜，只要一百元！","pinyin":"Zhège shāngdiàn de yīfu hěn piányi, yìbǎi yuán!","meaningVi":"Quần áo cửa hàng này rất rẻ, một trăm tệ thôi!","highlightVocab":["便宜","百","元"]}'::jsonb, '["这家商店的衣服很便宜只要一百元","这个商店的衣服很便宜一百元"]'::jsonb, '[]'::jsonb, 24, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"太贵了，不要买！我们去超市买吧。","pinyin":"Tài guì le, búyào mǎi! Wǒmen qù chāoshì mǎi ba.","meaningVi":"Đắt quá rồi, đừng mua! Chúng ta qua siêu thị mua nhé.","highlightVocab":["贵","不要","超市"]}'::jsonb, '["太贵了不要买我们去超市买吧"]'::jsonb, '[]'::jsonb, 24, 26),

    -- Lesson 24 Reading Passage 1 (Cumulative Bài 1-24)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Đi siêu thị và hiệu sách cùng em trai",
       "milestoneLabel": "Cột mốc 3 bài · Bài 22–24 (Phạm vi Bài 1–24)",
       "passageZh": "星期六上午，我和十岁的弟弟一起去超市买早饭和水果。那个大超市在书店后边，里面东西非常便宜！我们买了一些面包、六个鸡蛋、两杯牛奶和五个大苹果，只要一百二十元。超市前面有一家中文书店，那里人也很多。弟弟看了一下哪些汉字书好看，半小时后我们买了三本新书回家。",
       "passagePinyin": "Xīngqīliù shàngwǔ, wǒ hé shí suì de dìdi yìqǐ qù chāoshì mǎi zǎofàn hé shuǐguǒ. Nàge dà chāoshì zài shūdiàn hòubian, lǐmiàn dōngxi fēicháng piányi! Wǒmen mǎi le yìxiē miànbāo, liù gè jīdàn, liǎng bēi niúnǎi hé wǔ gè dà píngguǒ, zhǐyào yìbǎi èrshí yuán. Chāoshì qiánmiàn yǒu yí gè Zhōngwén shūdiàn, nàlǐ rén yě hěn duō. Dìdi kàn le yíxià nǎxiē Hànzì shū hǎokàn, bàn xiǎoshí hòu wǒmen mǎi le sān běn xīn shū huí jiā.",
       "referenceVi": "Sáng thứ Bảy, tôi và em trai mười tuổi cùng đi siêu thị mua đồ ăn sáng và hoa quả. Siêu thị lớn kia ở phía sau hiệu sách, bên trong đồ vô cùng rẻ! Chúng tôi đã mua một ít bánh mì, sáu quả trứng gà, hai cốc sữa bò và năm quả táo lớn, chỉ hết một trăm hai mươi tệ. Phía trước siêu thị có một hiệu sách tiếng Trung, nơi đó cũng rất đông người. Nửa tiếng sau chúng tôi mua ba quyển sách mới rồi về nhà.",
       "keyPointsVi": ["Sáng thứ Bảy cùng em trai 10 tuổi đi siêu thị", "Siêu thị ở phía sau hiệu sách, đồ rất rẻ", "Mua bánh mì, 6 trứng gà, sữa bò và 5 táo lớn giá 120 tệ", "Hiệu sách tiếng Trung phía trước siêu thị rất đông người", "Nửa tiếng sau mua 3 quyển sách mới về nhà"],
       "vocabFocus": ["弟弟", "超市", "书店", "便宜", "面包", "鸡蛋", "牛奶", "百", "元", "哪些", "后"],
       "sentencePairs": [
         {"zh": "星期六上午，我和十岁的弟弟一起去超市买东西。", "pinyin": "Xīngqīliù shàngwǔ, wǒ hé shí suì de dìdi yìqǐ qù chāoshì mǎi dōngxi.", "vi": "Sáng thứ Bảy, tôi và em trai 10 tuổi cùng đi siêu thị mua đồ."},
         {"zh": "那个大超市在书店后面，里面水果和牛奶都非常便宜！", "pinyin": "Nàge dà chāoshì zài shūdiàn hòumiàn, lǐmiàn shuǐguǒ hé niúnǎi dōu fēicháng piányi!", "vi": "Siêu thị lớn đó ở sau hiệu sách, bên trong hoa quả và sữa bò đều rất rẻ!"},
         {"zh": "我们买了一些面包、六个鸡蛋和五个大苹果，只要一百二十元。", "pinyin": "Wǒmen mǎi le yìxiē miànbāo, liù gè jīdàn hé wǔ gè dà píngguǒ, zhǐyào yìbǎi èrshí yuán.", "vi": "Chúng tôi mua một ít bánh mì, 6 quả trứng gà và 5 quả táo lớn, chỉ hết 120 tệ."},
         {"zh": "书店那里也有很多人，半小时后我们买了三本中文书回家。", "pinyin": "Shūdiàn nàlǐ yě yǒu hěn duō rén, bàn xiǎoshí hòu wǒmen mǎi le sān běn Zhōngwén shū huí jiā.", "vi": "Nơi hiệu sách đó cũng rất đông người, nửa tiếng sau chúng tôi mua ba quyển sách tiếng Trung về nhà."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 30),

    -- Lesson 24 Reading Passage 2 (Cumulative Bài 1-24)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Gia đình năm người và kế hoạch năm sau",
       "milestoneLabel": "Cột mốc 3 bài · Bài 22–24 (Phạm vi Bài 1–24)",
       "passageZh": "我家有五口人：爸爸、妈妈、姐姐、弟弟和我。去年我们住在越南，爸爸妈妈早上常常做包子、面条儿和热牛奶给我们吃，非常好吃！两天前哥哥的女朋友在北京打电话来，她说那里有的饭店很贵，不要去贵店吃。明年一月，我们家人想坐飞机去北京看她，在那里住十天！",
       "passagePinyin": "Wǒ jiā yǒu wǔ kǒu rén: bàba, māma, jiějie, dìdi hé wǒ. Qùnián wǒmen zhù zài Yuènán, bàba māma zǎoshang chángcháng zuò bāozi, miàntiáor hé rè niúnǎi gěi wǒmen chī, fēicháng hǎochī! Liǎng tiān qián gēge de nǚpéngyou zài Běijīng dǎ diànhuà lái, tā shuō nàlǐ yǒude fàndiàn hěn guì, búyào qù guì diàn. Míngnián yī yuè, wǒmen jiārén xiǎng zuò fēijī qù Běijīng kàn tā, zài nàlǐ zhù shí tiān!",
       "referenceVi": "Nhà tôi có năm người: bố, mẹ, chị gái, em trai và tôi. Năm ngoái chúng tôi sống ở Việt Nam, buổi sáng bố mẹ thường làm bánh bao, mì sợi và sữa bò nóng cho chúng tôi ăn, ngon vô cùng! Hai ngày trước bạn gái của anh trai ở Bắc Kinh gọi điện tới, cô ấy nói ở đó có nhà hàng rất đắt, đừng đi quán đắt. Tháng Một năm sau, gia đình tôi muốn đi máy bay tới Bắc Kinh thăm cô ấy, ở đó mười ngày!",
       "keyPointsVi": ["Gia đình có 5 người", "Năm ngoái ở Việt Nam, bố mẹ thường làm bánh bao, mì sợi và sữa nóng rất ngon", "Hai ngày trước bạn gái anh trai ở Bắc Kinh gọi điện bảo đừng ăn ở quán đắt", "Tháng 1 năm sau cả nhà muốn bay tới Bắc Kinh thăm bạn ấy 10 ngày"],
       "vocabFocus": ["口", "家人", "去年", "包子", "面条儿", "好吃", "女朋友", "有的", "贵", "不要", "明年", "那里"],
       "sentencePairs": [
         {"zh": "我家有五口人：爸爸、妈妈、姐姐、弟弟和我。", "pinyin": "Wǒ jiā yǒu wǔ kǒu rén: bàba, māma, jiějie, dìdi hé wǒ.", "vi": "Nhà tôi có năm người: bố, mẹ, chị gái, em trai và tôi."},
         {"zh": "去年爸爸妈妈常常做包子、面条儿和热牛奶，非常好吃！", "pinyin": "Qùnián bàba māma chángcháng zuò bāozi, miàntiáor hé rè niúnǎi, fēicháng hǎochī!", "vi": "Năm ngoái bố mẹ thường làm bánh bao, mì sợi và sữa nóng, vô cùng ngon!"},
         {"zh": "两天前姐姐的男朋友打电话来，说那里有的饭店太贵，不要去！", "pinyin": "Liǎng tiān qián jiějie de nánpéngyou dǎ diànhuà lái, shuō nàlǐ yǒude fàndiàn tài guì, búyào qù!", "vi": "Hai ngày trước bạn trai chị gái gọi điện bảo ở đó có nhà hàng đắt quá, đừng đi!"},
         {"zh": "明年一月，我们家人想坐飞机去北京住十天！", "pinyin": "Míngnián yī yuè, wǒmen jiārén xiǎng zuò fēijī qù Běijīng zhù shí tiān!", "vi": "Tháng 1 năm sau, gia đình tôi muốn đi máy bay tới Bắc Kinh ở mười ngày!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 24),
     'ESSAY', 2, '{"topicVi":"Viết đoạn kể chuyện đi siêu thị hoặc hiệu sách mua đồ (超市, 书店, 便宜, 贵, 百, 元, 不要) và kế hoạch năm sau (明年).","requiredWords":["超市","书店","便宜","贵","百","元","不要","明年"],"grammarHints":["...多少钱？ — ...百元","太贵了，不要买！"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 40),

    -- =========================================================================
    -- LESSON 25 (Allowed: L1-24 + 卖 穿 件 饺 唱 歌)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cửa hàng kia bán rất nhiều quần áo đẹp.","tokens":["漂亮衣服","卖","很多","那个店"],"pinyin":"Nàge diàn mài hěn duō piàoliang yīfu.","meaningVi":"Cửa hàng kia bán rất nhiều quần áo đẹp."}'::jsonb, '["那个店卖很多漂亮衣服"]'::jsonb, '[]'::jsonb, 25, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm nay hơi lạnh, mặc thêm một chiếc áo nhé!","tokens":["新衣服吧","穿一件","有点儿冷","今天"],"pinyin":"Jīntiān yǒudiǎnr lěng, chuān yí jiàn xīn yīfu ba!","meaningVi":"Hôm nay hơi lạnh, mặc một chiếc áo mới nhé!"}'::jsonb, '["今天有点儿冷穿一件新衣服吧"]'::jsonb, '[]'::jsonb, 25, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bài hát em gái hát vô cùng hay!","tokens":["非常好听","唱的歌","妹妹"],"pinyin":"Mèimei chàng de gē fēicháng hǎotīng!","meaningVi":"Bài hát em gái hát vô cùng hay!"}'::jsonb, '["妹妹唱的歌非常好听"]'::jsonb, '[]'::jsonb, 25, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sủi cảo rất ngon, ngày mai chúng ta lại đi ăn!","tokens":["再来吃","明天我们","真好吃","饺子"],"pinyin":"Jiǎozi zhēn hǎochī, míngtiān wǒmen zài lái chī!","meaningVi":"Sủi cảo ngon thật, ngày mai chúng ta lại tới ăn!"}'::jsonb, '["饺子真好吃明天我们再来吃"]'::jsonb, '[]'::jsonb, 25, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chủ nhật anh trai lái xe tới rạp chiếu phim xem phim.","tokens":["看电影","去电影院","开车","星期天哥哥"],"pinyin":"Xīngqītiān gēge kāichē qù diànyǐngyuàn kàn diànyǐng.","meaningVi":"Chủ nhật anh trai lái xe tới rạp chiếu phim xem phim."}'::jsonb, '["星期天哥哥开车去电影院看电影"]'::jsonb, '[]'::jsonb, 25, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"妹妹买了两____漂亮衣服，一件三百元。","options":["件","本","只","元"],"pinyin":"Mèimei mǎi le liǎng jiàn piàoliang yīfu.","meaningVi":"Em gái đã mua hai chiếc quần áo đẹp, một chiếc 300 tệ."}'::jsonb, '["件"]'::jsonb, '[]'::jsonb, 25, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"你____外面有人在唱歌吗？真好听！","options":["听见","看见","觉得","知道"],"pinyin":"Nǐ tīngjiàn wàimiàn yǒu rén zài chànggē ma?","meaningVi":"Bạn có nghe thấy bên ngoài có người đang hát không?"}'::jsonb, '["听见"]'::jsonb, '[]'::jsonb, 25, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"北京真____！明年我们还要再来玩儿。","options":["好玩儿","好听","好吃","便宜"],"pinyin":"Běijīng zhēn hǎowánr!","meaningVi":"Bắc Kinh vui thật! Năm sau chúng ta lại tới chơi nữa."}'::jsonb, '["好玩儿"]'::jsonb, '[]'::jsonb, 25, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'TRANSLATION', 1, '{"meaningVi":"Sáng mai tám giờ chúng ta gặp nhau ở rạp chiếu phim nhé!","pinyin":"Míngtiān zǎoshang bā diǎn wǒmen zài diànyǐngyuàn jiàn!"}'::jsonb, '["明天早上八点我们在电影院见"]'::jsonb, '[]'::jsonb, 25, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'TRANSLATION', 2, '{"meaningVi":"Trưa nay nhà tôi ăn sủi cảo, mẹ làm sủi cảo rất ngon.","pinyin":"Jīntiān zhōngwǔ wǒ jiā chī jiǎozi, māma zuò de jiǎozi hěn hǎochī."}'::jsonb, '["今天中午我家吃饺子妈妈做的饺子很好吃","今天中午我们吃饺子"]'::jsonb, '[]'::jsonb, 25, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'TRANSLATION', 2, '{"meaningVi":"Đúng rồi! Bạn nói tiếng Trung rất hay và chuẩn xác.","pinyin":"Duì! Nǐ shuō de Zhōngwén hěn duì."}'::jsonb, '["对你说的中文很对","对了"]'::jsonb, '[]'::jsonb, 25, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"这件衣服非常漂亮，只要二百元。","pinyin":"Zhè jiàn yīfu fēicháng piàoliang, èrbǎi yuán.","meaningVi":"Chiếc áo này vô cùng đẹp, hai trăm tệ thôi.","highlightVocab":["件","衣服","百","元"]}'::jsonb, '["这件衣服非常漂亮二百元","这件衣服非常漂亮只要二百元"]'::jsonb, '[]'::jsonb, 25, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"姐姐唱的中文歌真好听！","pinyin":"Jiějie chàng de Zhōngwén gē zhēn hǎotīng!","meaningVi":"Bài hát tiếng Trung chị gái hát hay thật đấy!","highlightVocab":["唱","歌","好听"]}'::jsonb, '["姐姐唱的中文歌真好听"]'::jsonb, '[]'::jsonb, 25, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 25),
     'ESSAY', 2, '{"topicVi":"Kể về ngày cuối tuần vui vẻ: đi rạp chiếu phim (电影院), mặc áo mới (穿, 件), nghe hát (唱歌, 好听), ăn sủi cảo (饺子) và hẹn gặp lại (再, 见).","requiredWords":["卖","穿","件","饺子","唱歌","好听","好玩儿","电影院"],"grammarHints":["听见 + ...","再 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 25, 40),

    -- =========================================================================
    -- LESSON 26 (Allowed: L1-25 + 课 题 公 司 班 事)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tám giờ sáng tôi đi học / vào lớp.","tokens":["上课","我","八点","早上"],"pinyin":"Zǎoshang bā diǎn wǒ shàngkè.","meaningVi":"Sáng 8 giờ tôi vào lớp."}'::jsonb, '["早上八点我上课","我早上八点上课"]'::jsonb, '[]'::jsonb, 26, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chị gái tôi đi làm ở công ty Trung Quốc.","tokens":["上班","中国公司","在","我姐姐"],"pinyin":"Wǒ jiějie zài Zhōngguó gōngsī shàngbān.","meaningVi":"Chị gái tôi làm việc ở công ty Trung Quốc."}'::jsonb, '["我姐姐在中国公司上班"]'::jsonb, '[]'::jsonb, 26, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Không có gì đâu, bạn có vấn đề gì cứ hỏi thầy cô.","tokens":["问老师","有问题","可以","没事"],"pinyin":"Méishì, yǒu wèntí kěyǐ wèn lǎoshī.","meaningVi":"Không sao đâu, có câu hỏi có thể hỏi thầy cô."}'::jsonb, '["没事有问题可以问老师"]'::jsonb, '[]'::jsonb, 26, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi đều là sinh viên Đại học Bắc Kinh.","tokens":["大学生","北京大学","都是","我们"],"pinyin":"Wǒmen dōu shì Běijīng dàxué dàxuéshēng.","meaningVi":"Chúng tôi đều là sinh viên Đại học Bắc Kinh."}'::jsonb, '["我们都是北京大学大学生","我们都是北京大学生"]'::jsonb, '[]'::jsonb, 26, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sáu giờ chiều sau khi tan làm tôi đi siêu thị.","tokens":["去超市","后我","下班","下午六点"],"pinyin":"Xiàwǔ liù diǎn xiàbān hòu wǒ qù chāoshì.","meaningVi":"Sáu giờ chiều tan làm xong tôi đi siêu thị."}'::jsonb, '["下午六点下班后我去超市"]'::jsonb, '[]'::jsonb, 26, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"同学们，你们有什么____吗？可以问我。","options":["问题","公司","下班","早饭"],"pinyin":"Tóngxuémen, nǐmen yǒu shénme wèntí ma?","meaningVi":"Các bạn học, các bạn có câu hỏi gì không? Có thể hỏi thầy/cô."}'::jsonb, '["问题"]'::jsonb, '[]'::jsonb, 26, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"今天上午十一点半____，我们去吃午饭吧！","options":["下课","上课","上班","事"],"pinyin":"Shíyī diǎn bàn xiàkè!","meaningVi":"11 giờ rưỡi sáng nay tan học, chúng ta đi ăn trưa nhé!"}'::jsonb, '["下课"]'::jsonb, '[]'::jsonb, 26, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"我喜欢早上在图书馆____，那里人不多。","options":["读书","下班","开车","吃饭"],"pinyin":"Wǒ xǐhuan zǎoshang zài túshūguǎn dúshū.","meaningVi":"Tôi thích buổi sáng đọc sách ở thư viện, nơi đó không đông người."}'::jsonb, '["读书"]'::jsonb, '[]'::jsonb, 26, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'TRANSLATION', 1, '{"meaningVi":"Xin lỗi, chiều nay tôi có chút việc, không đi xem phim được.","pinyin":"Duìbuqǐ, wǒ xiàwǔ yǒudiǎnr shì, bù néng qù kàn diànyǐng."}'::jsonb, '["对不起我下午有点儿事不能去看电影"]'::jsonb, '[]'::jsonb, 26, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'TRANSLATION', 2, '{"meaningVi":"Không sao đâu! Tối mai tôi cũng không có việc gì.","pinyin":"Méishì! Míngtiān wǎnshang wǒ yě méishì."}'::jsonb, '["没事明天晚上我也没事"]'::jsonb, '[]'::jsonb, 26, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'TRANSLATION', 2, '{"meaningVi":"Em trai bảy giờ rưỡi đi học, bố tám giờ đi làm.","pinyin":"Dìdi qī diǎn bàn shàngxué, bàba bā diǎn shàngbān."}'::jsonb, '["弟弟七点半上学爸爸八点上班"]'::jsonb, '[]'::jsonb, 26, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"有问题可以问中文老师。","pinyin":"Yǒu wèntí kěyǐ wèn Zhōngwén lǎoshī.","meaningVi":"Có câu hỏi có thể hỏi thầy giáo tiếng Trung.","highlightVocab":["问题","问","中文"]}'::jsonb, '["有问题可以问中文老师"]'::jsonb, '[]'::jsonb, 26, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"姐姐上午去公司上班，下午五点下班。","pinyin":"Jiějie shàngwǔ qù gōngsī shàngbān, xiàwǔ wǔ diǎn xiàbān.","meaningVi":"Chị gái buổi sáng tới công ty làm việc, 5 giờ chiều tan làm.","highlightVocab":["公司","上班","下班"]}'::jsonb, '["姐姐上午去公司上班下午五点下班"]'::jsonb, '[]'::jsonb, 26, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 26),
     'ESSAY', 2, '{"topicVi":"Viết về cuộc sống học đường (大学, 大学生, 上课, 下课, 读书, 问题) hoặc một ngày đi làm ở công ty (公司, 上班, 下班, 没事).","requiredWords":["上课","下课","问题","公司","上班","下班","大学","读书"],"grammarHints":["八点上课 — 十一点下课","去公司上班"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 26, 40),

    -- =========================================================================
    -- LESSON 27 (Allowed: L1-26 + 休 息 病 火 到 雪) + PASSAGE MILESTONE #9 (FULL HSK 1 v3.0)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm qua em trai bị ốm rồi, đi bệnh viện khám bệnh.","tokens":["看病了","去医院","昨天弟弟生病"],"pinyin":"Zuótiān dìdi shēngbìng le, qù yīyuàn kànbìng le.","meaningVi":"Hôm qua em trai bị ốm, đi bệnh viện khám bệnh rồi."}'::jsonb, '["昨天弟弟生病去医院看病了","昨天弟弟生病了去医院看病"]'::jsonb, '[]'::jsonb, 27, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cuối tuần chúng ta đi tàu hỏa tới Bắc Kinh nhé!","tokens":["到北京吧","坐火车","周末我们"],"pinyin":"Zhōumò wǒmen zuò huǒchē dào Běijīng ba!","meaningVi":"Cuối tuần chúng ta ngồi tàu hỏa đến Bắc Kinh nhé!"}'::jsonb, '["周末我们坐火车到北京吧"]'::jsonb, '[]'::jsonb, 27, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bạn làm việc bận quá rồi, nghỉ ngơi một lát đi!","tokens":["休息一下吧","太忙了","你工作"],"pinyin":"Nǐ gōngzuò tài máng le, xiūxi yíxià ba!","meaningVi":"Bạn làm việc bận quá rồi, nghỉ ngơi một chút nhé!"}'::jsonb, '["你工作太忙了休息一下吧"]'::jsonb, '[]'::jsonb, 27, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Hôm nay bên ngoài có tuyết rơi, không mưa.","tokens":["没有雨","今天外边","下雪了"],"pinyin":"Jīntiān wàibian xià xuě le, méiyǒu yǔ.","meaningVi":"Hôm nay bên ngoài có tuyết rơi rồi, không có mưa."}'::jsonb, '["今天外边下雪了没有雨","今天外边没有雨下雪了"]'::jsonb, '[]'::jsonb, 27, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Em trai là học sinh tiểu học, chị gái là học sinh trung học.","tokens":["是中学生","姐姐","是小学生","弟弟"],"pinyin":"Dìdi shì xiǎoxuéshēng, jiějie shì zhōngxuéshēng.","meaningVi":"Em trai là học sinh tiểu học, chị gái là học sinh trung học."}'::jsonb, '["弟弟是小学生姐姐是中学生"]'::jsonb, '[]'::jsonb, 27, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"他____了，医生说要多喝水，在家休息。","options":["生病","休息","火车","电话"],"pinyin":"Tā shēngbìng le.","meaningVi":"Anh ấy bị ốm rồi, bác sĩ bảo uống nhiều nước và nghỉ ở nhà."}'::jsonb, '["生病"]'::jsonb, '[]'::jsonb, 27, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"外面下大____了，真白、真好看！","options":["雪","雨","天","风"],"pinyin":"Wàimiàn xià dà xuě le!","meaningVi":"Bên ngoài có tuyết lớn rồi, thật trắng, thật đẹp!"}'::jsonb, '["雪"]'::jsonb, '[]'::jsonb, 27, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"请问，你的____是多少？","options":["电话","火车","小学","中学"],"pinyin":"Qǐngwèn, nǐ de diànhuà shì duōshao?","meaningVi":"Xin hỏi số điện thoại của bạn là bao nhiêu?"}'::jsonb, '["电话"]'::jsonb, '[]'::jsonb, 27, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'TRANSLATION', 1, '{"meaningVi":"Bác sĩ bảo tôi về nhà nghỉ ngơi hai ngày.","pinyin":"Yīshēng shuō wǒ huí jiā xiūxi liǎng tiān."}'::jsonb, '["医生说我回家休息两天"]'::jsonb, '[]'::jsonb, 27, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'TRANSLATION', 2, '{"meaningVi":"Tàu hỏa buổi chiều ba giờ mười lăm phút đến Bắc Kinh.","pinyin":"Huǒchē xiàwǔ sān diǎn shíwǔ fēn dào Běijīng."}'::jsonb, '["火车下午三点十五分到北京"]'::jsonb, '[]'::jsonb, 27, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'TRANSLATION', 2, '{"meaningVi":"Hôm nay trời mưa rồi, đừng đi bộ đi học, đi taxi nhé.","pinyin":"Jīntiān xià yǔ le, búyào zǒulù shàngxué, zuò chūzūchē ba."}'::jsonb, '["今天下雨了不要走路上学坐出租车吧"]'::jsonb, '[]'::jsonb, 27, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你生病了，多喝热水，休息一下吧！","pinyin":"Nǐ shēngbìng le, duō hē rè shuǐ, xiūxi yíxià ba!","meaningVi":"Bạn bị ốm rồi, uống nhiều nước nóng và nghỉ ngơi chút nhé!","highlightVocab":["生病","休息"]}'::jsonb, '["你生病了多喝热水休息一下吧"]'::jsonb, '[]'::jsonb, 27, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我们坐火车到北京看雪。","pinyin":"Wǒmen zuò huǒchē dào Běijīng kàn xuě.","meaningVi":"Chúng tôi đi tàu hỏa tới Bắc Kinh ngắm tuyết.","highlightVocab":["火车","到","雪"]}'::jsonb, '["我们坐火车到北京看雪"]'::jsonb, '[]'::jsonb, 27, 26),

    -- Lesson 27 Reading Passage 1 (Full HSK 1 ver 3.0 Milestone #9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Chuyến tàu hỏa ngắm tuyết Bắc Kinh & Cuộc sống học đường",
       "milestoneLabel": "Tổng kết Full HSK 1 ver 3.0 · Bài 25–27 (Phạm vi Bài 1–27)",
       "passageZh": "去年十二月，我和弟弟坐火车到北京去看雪。下午五点到北京的时候，外面正在下雪，白白的真漂亮！我穿了两件新衣服，还去店里买了好吃的饺子和热牛奶。现在哥哥在中国学中文，他是大学生；妹妹是中学生，弟弟是小学生，大家早上七点起床，八点去上课！",
       "passagePinyin": "Qùnián shí''èr yuè, wǒ hé dìdi zuò huǒchē dào Běijīng qù kàn xuě. Xiàwǔ wǔ diǎn dào Běijīng de shíhou, wàimiàn zhèngzài xià xuě, bái de zhēn piàoliang! Wǒ chuān le liǎng jiàn xīn yīfu, hái qù diàn lǐ mǎi le hǎochī de jiǎozi hé rè niúnǎi. Xiànzài gēge zài Zhōngguó xué Zhōngwén, tā shì dàxuéshēng; mèimei shì zhōngxuéshēng, dìdi shì xiǎoxuéshēng. Dàjiā zǎoshang qī diǎn qǐchuáng, bā diǎn qù shàngkè!",
       "referenceVi": "Tháng 12 năm ngoái, tôi và em trai đi tàu hỏa tới Bắc Kinh ngắm tuyết. Lúc 5 giờ chiều đến Bắc Kinh, bên ngoài đang có tuyết rơi, trắng muốt thật đẹp! Tôi mặc hai chiếc áo mới, còn đi cửa hàng mua sủi cảo ngon và sữa bò nóng. Hiện nay anh trai đang học tiếng Trung ở Trung Quốc, anh ấy là sinh viên đại học; em gái là học sinh trung học, em trai là học sinh tiểu học. Mọi người sáng 7 giờ thức dậy, 8 giờ đi lên lớp!",
       "keyPointsVi": ["Tháng 12 năm ngoái đi tàu hỏa tới Bắc Kinh ngắm tuyết", "5 giờ chiều đến nơi thấy tuyết rơi rất đẹp", "Mặc 2 chiếc áo mới, mua sủi cảo ngon và sữa nóng", "Anh trai là sinh viên đại học học tiếng Trung, em gái học trung học, em trai học tiểu học", "Mọi người sáng 7 giờ dậy, 8 giờ vào lớp"],
       "vocabFocus": ["火车", "到", "雪", "穿", "件", "饺子", "大学生", "中学生", "小学生", "上课"],
       "sentencePairs": [
         {"zh": "去年十二月，我和弟弟坐火车到北京去看雪。", "pinyin": "Qùnián shí''èr yuè, wǒ hé dìdi zuò huǒchē dào Běijīng qù kàn xuě.", "vi": "Tháng 12 năm ngoái, tôi và em trai đi tàu hỏa tới Bắc Kinh ngắm tuyết."},
         {"zh": "下午五点到北京的时候，外边正在下雪，真漂亮！", "pinyin": "Xiàwǔ wǔ diǎn dào Běijīng de shíhou, wàibian zhèngzài xià xuě, zhēn piàoliang!", "vi": "Lúc 5 giờ chiều đến Bắc Kinh, bên ngoài đang có tuyết rơi, đẹp thật!"},
         {"zh": "我穿了两件新衣服，还买了一些好吃的饺子和热牛奶。", "pinyin": "Wǒ chuān le liǎng jiàn xīn yīfu, hái mǎi le yìxiē hǎochī de jiǎozi hé rè niúnǎi.", "vi": "Tôi mặc hai chiếc áo mới, còn mua một ít sủi cảo ngon và sữa bò nóng."},
         {"zh": "哥哥是大学生，妹妹是中学生，弟弟是小学生，大家八点都去上课！", "pinyin": "Gēge shì dàxuéshēng, mèimei shì zhōngxuéshēng, dìdi shì xiǎoxuéshēng, dàjiā bā diǎn dōu qù shàngkè!", "vi": "Anh trai là sinh viên đại học, em gái là học sinh trung học, em trai là học sinh tiểu học, 8 giờ mọi người đều đi học!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 30),

    -- Lesson 27 Reading Passage 2 (Full HSK 1 ver 3.0 Milestone #9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Bị ốm nghỉ ngơi & Chinh phục trọn bộ HSK 1 ver 3.0",
       "milestoneLabel": "Tổng kết Full HSK 1 ver 3.0 · Bài 25–27 (Phạm vi Bài 1–27)",
       "passageZh": "昨天外边下大雨，我穿得少，晚上回家有点儿冷，今天上午生病了。我给公司打电话说今天不能上班，妈妈开车和我去医院看病。医生说没事，多喝热水，回家休息两天！下午好朋友打电话来问我好不好，周末我们再去电影院看新电影，还要唱歌呢！",
       "passagePinyin": "Zuótiān wàibian xià dà yǔ, wǒ chuān de shǎo, jīntiān shàngwǔ shēngbìng le. Wǒ gěi gōngsī dǎ diànhuà shuō jīntiān bù néng shàngbān, māma kāichē hé wǒ qù yīyuàn kànbìng. Yīshēng shuō méishì, duō hē rè shuǐ, huí jiā xiūxi liǎng tiān! Xiàwǔ hǎo péngyou dǎ diànhuà wèn wǒ hǎo bu hǎo, zhōumò wǒmen zài qù diànyǐngyuàn kàn diànyǐng, hái yào chànggē ne!",
       "referenceVi": "Hôm qua bên ngoài mưa to, tôi mặc ít đồ nên sáng nay bị ốm rồi. Tôi gọi điện thoại báo công ty hôm nay không thể đi làm, mẹ lái xe cùng tôi đi bệnh viện khám bệnh. Bác sĩ bảo không sao, uống nhiều nước nóng, về nhà nghỉ ngơi hai ngày! Chiều bạn thân gọi điện hỏi thăm tôi khỏe chưa, cuối tuần chúng tôi lại đi rạp chiếu phim xem phim, còn muốn hát nữa đấy!",
       "keyPointsVi": ["Hôm qua mưa to, mặc ít đồ nên sáng nay bị ốm", "Gọi điện xin phép công ty nghỉ làm, mẹ lái xe đưa đi khám bệnh", "Bác sĩ bảo không sao, uống nhiều nước nóng và nghỉ ngơi hai ngày", "Buổi chiều bạn gọi điện hỏi thăm, hẹn cuối tuần đi rạp xem phim và hát"],
       "vocabFocus": ["雨", "穿", "生病", "公司", "打电话", "上班", "看病", "没事", "休息", "电影院", "唱歌"],
       "sentencePairs": [
         {"zh": "昨天外边下大雨，我穿得太少，今天上午生病了。", "pinyin": "Zuótiān wàibian xià dà yǔ, wǒ chuān de tài shǎo, jīntiān shàngwǔ shēngbìng le.", "vi": "Hôm qua bên ngoài mưa to, tôi mặc ít quá nên sáng nay bị ốm rồi."},
         {"zh": "我给公司打电话说不能去上班，妈妈开车和我去医院看病。", "pinyin": "Wǒ gěi gōngsī dǎ diànhuà shuō bù néng qù shàngbān, māma kāichē hé wǒ qù yīyuàn kànbìng.", "vi": "Tôi gọi điện cho công ty báo không đi làm được, mẹ lái xe cùng tôi tới bệnh viện khám bệnh."},
         {"zh": "医生说没事，多喝热水，回家休息两天！", "pinyin": "Yīshēng shuō méishì, duō hē rè shuǐ, huí jiā xiūxi liǎng tiān!", "vi": "Bác sĩ bảo không sao, uống nhiều nước nóng, về nhà nghỉ ngơi hai ngày!"},
         {"zh": "下午朋友问我好点了吗，周末我们再去电影院看电影、唱歌！", "pinyin": "Xiàwǔ péngyou wèn wǒ hǎo diǎn le ma, zhōumò wǒmen zài qù diànyǐngyuàn kàn diànyǐng, chànggē!", "vi": "Chiều bạn bè hỏi tôi đỡ chút nào chưa, cuối tuần chúng tôi lại tới rạp xem phim, hát hò!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 27),
     'ESSAY', 3, '{"topicVi":"Bài viết tốt nghiệp Full HSK 1 ver 3.0 (6–8 câu): Kể về một chuyến đi chơi mùa đông bằng tàu hỏa (火车, 雪, 到), hoặc một lần bị ốm đi khám và nghỉ ngơi (生病, 看病, 休息), giới thiệu các thành viên từ tiểu học đến đại học.","requiredWords":["休息","生病","看病","火车","到","雪","雨","小学","中学"],"grammarHints":["坐火车到 + Địa điểm","生病 → 去医院看病 → 休息一下"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 40);
