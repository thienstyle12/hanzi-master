-- V7: Complete 100% HSK 1 vocabulary coverage by adding Lessons 16-18 (37 new Hanzi, 46 remaining HSK 1 words)
-- Plus the 6th cumulative reading-translation milestone (PASSAGE_TRANSLATION) at Lesson 18.
-- Total HANYU_1A curriculum: 18 lessons, 199 vocabularies (100% of official HSK 1 words covered), 217 core Hanzi.
-- Every example, grammar example, drill, and passage in Lesson N uses ONLY Hanzi from Lessons 1..N.

UPDATE courses
SET title = 'Giáo trình Hán ngữ 3.0 & Full HSK 1 (18 bài)',
    description = 'Lộ trình 18 bài hoàn chỉnh phủ 100% chuẩn từ vựng HSK 1 (199 từ vựng, 217 chữ Hán cốt lõi), kèm 6 cột mốc đọc hiểu dịch đoạn văn tổng hợp sau mỗi 3 bài (Bài 3, 6, 9, 12, 15, 18).'
WHERE code = 'HANYU_1A';

-- Upsert Lessons 16-18
INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 16, 16, '认识你很高兴 (Giao tiếp lịch sự, Xưng hô & Số 0–9)', 'STANDARD', '15 từ vựng hoàn thiện bảng số 0–9, hỏi tuổi (岁), hỏi ai (谁), cách xưng hô (先生, 小姐, 同学) và giao tiếp lịch sự (对不起, 不客气).'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 17, 17, '我在看电视 (Đời sống hằng ngày, Gia đình & Thú cưng)', 'STANDARD', '15 từ vựng về sinh hoạt hằng ngày (打电话, 看电视, 睡觉, 中午, 分钟), con cái/thú cưng (儿子, 女儿, 狗, 猫), sở thích 喜欢 và 看见.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 18, 18, '北京的漂亮衣服 (Bắc Kinh, Mua sắm & Tổng kết Full HSK 1)', 'STANDARD', '16 từ vựng hoàn tất 100% chuẩn HSK 1 về du lịch Bắc Kinh, mua đồ (东西, 漂亮, 衣服, 些, 一点儿), lái xe (开), hướng 来 và hỏi 怎么.')
ON CONFLICT (course_id, lesson_number) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    title = EXCLUDED.title,
    lesson_type = EXCLUDED.lesson_type,
    summary = EXCLUDED.summary;

-- Clear any prior child records for Lessons 16-18
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 16 AND 18
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 16 AND 18
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 16 AND 18
);

-- Upsert all 37 remaining HSK 1 Hanzi characters across Lessons 16-18
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 16 (13 chars)
    ('零', 'líng', '雨', 13, '⿱雨令', 'số không (0)', 'Trên là bộ Vũ (雨 - mưa), dưới là 令 → hạt mưa rơi lác đác rồi về số 0.', '["冷","今","雨"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('七', 'qī', '一', 2, '七', 'bảy (số 7)', 'Hai nét đơn giản cắt chéo gọn gàng tượng trưng cho số 7.', '["九","十","切"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('八', 'bā', '八', 2, '⿰丿丶', 'tám (số 8)', 'Hai nét tách ra hai bên như chia đôi (nghĩa gốc là phân chia).', '["入","人"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('九', 'jiǔ', '丿', 2, '九', 'chín (số 9)', 'Chữ 2 nét có nét gập móc cong vút lên như con số 9.', '["七","几","丸"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('岁', 'suì', '山', 6, '⿱山夕', 'tuổi / năm', 'Ngọn núi (山) đứng vững qua nhiều đêm tối (夕) → tính số năm, số tuổi.', '["山","多","夕"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('认', 'rèn', '讠', 4, '⿰讠人', 'nhận biết (认识)', 'Bộ Ngôn (讠 - lời nói) + Nhân (人) → mở lời làm quen, nhận biết ai đó.', '["人","从","让"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('识', 'shí', '讠', 7, '⿰讠只', 'quen biết / hiểu biết', 'Bộ Ngôn (讠) + Chỉ (只) → trao đổi lời nói để quen biết (认识).', '["认","说","只"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('先', 'xiān', '儿', 6, '⿱牛儿', 'trước / tiên sinh', 'Đôi chân (儿) bước đi trước (người sinh trước là thầy/ông: 先生).', '["生","洗","选"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('姐', 'jiě', '女', 8, '⿰女且', 'chị gái / cô gái (小姐)', 'Bộ Nữ (女) + 且 → người chị gái hoặc gọi lịch sự cô gái trẻ (小姐).', '["妈","妹","租"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('同', 'tóng', '口', 6, '同', 'cùng / giống nhau', 'Mọi người chung một mái vòm nói cùng một ngôn ngữ → cùng học là 同学.', '["周","向","问"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('谁', 'shéi', '讠', 10, '⿰讠隹', 'ai?', 'Bộ Ngôn (讠) + 隹 → cất tiếng hỏi xem người kia là ai (shéi).', '["难","准","推"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('对', 'duì', '寸', 5, '⿰又寸', 'đúng / đối diện / xin lỗi', 'Tay (又) + Tấc (寸) → cân đo chuẩn xác là đúng (对不起: xin lỗi).', '["时","村","树"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),
    ('客', 'kè', '宀', 9, '⿱宀各', 'khách / khách sáo', 'Mỗi người (各) bước vào dưới mái nhà (宀) đều là khách quý (不客气).', '["家","路","容"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16)),

    -- Lesson 17 (12 chars)
    ('关', 'guān', '八', 6, '关', 'đóng / liên quan (没关系)', 'Đặt then cài ngang đóng chặt hai cánh cửa → dùng trong 没关系 (không sao đâu).', '["天","开","美"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('系', 'xì', '糸', 7, '⿱丿糸', 'hệ / quan hệ (没关系)', 'Sợi tơ (糸) buộc nối các mối quan hệ lại với nhau.', '["紧","累","紧"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('喂', 'wèi', '口', 12, '⿰口畏', 'alô! (nhấc máy điện thoại)', 'Bộ Khẩu (口 - miệng) + 畏 → tiếng mở miệng chào "Alô!" khi nghe máy.', '["喝","吃","吗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('打', 'dǎ', '扌', 5, '⿰扌丁', 'đánh / gọi (打电话)', 'Tay gẩy (扌) + cái đinh (丁) → bấm số gọi điện thoại (打电话).', '["找","把","订"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('视', 'shì', '礻', 8, '⿰礻见', 'nhìn / xem (电视)', 'Bộ Thị (礻) + Kiến (见 - nhìn) → nhìn hình ảnh phát ra từ tivi (电视).', '["见","现","觉"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('睡', 'shuì', '目', 13, '⿰目垂', 'ngủ (睡觉)', 'Mắt (目) sụp xuống (垂) díp lại → buồn ngủ, đi ngủ (睡觉).', '["觉","眼","看"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('钟', 'zhōng', '钅', 9, '⿰钅中', 'chuông / đồng hồ / phút', 'Bộ Kim (钅 - chuông đồng) + 中 → tiếng chuông đồng hồ gõ đúng giờ (分钟).', '["钱","种","中"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('狗', 'gǒu', '犭', 8, '⿰犭句', 'con chó / cún', 'Bộ Khuyển (犭 - thú bốn chân) + 句 → chú chó sủa giữ nhà (小狗).', '["猫","句","够"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('猫', 'māo', '犭', 11, '⿰犭苗', 'con mèo', 'Bộ Khuyển/Thú (犭) + 苗 (âm miêu gợi tiếng mèo kêu) → con mèo.', '["狗","描","苗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('女', 'nǚ', '女', 3, '女', 'nữ / con gái', 'Dáng người phụ nữ ngồi khoanh tay duyên dáng (女儿: con gái).', '["好","母","安"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('喜', 'xǐ', '口', 12, '喜', 'vui mừng / thích (喜欢)', 'Trên là 壴 (trống nhạc), dưới là 口 (miệng cười) → tiệc vui cười hớn hở.', '["善","嘉"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),
    ('欢', 'huān', '欠', 6, '⿰又欠', 'vui vẻ / thích (喜欢)', 'Tay vẫy (又) miệng reo (欠) → vui thích, ghép với 喜 thành 喜欢 (thích).', '["汉","观","次"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17)),

    -- Lesson 18 (12 chars)
    ('北', 'běi', '匕', 5, '⿰爿匕', 'phương Bắc (北京)', 'Hai người quay lưng vào nhau tránh gió lạnh phương Bắc → hướng Bắc.', '["比","背"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('京', 'jīng', '亠', 8, '⿳亠口小', 'kinh đô (北京 Bắc Kinh)', 'Tòa lầu cao xây trên gò đất lớn tượng trưng cho kinh đô.', '["高","亮","景"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('住', 'zhù', '亻', 7, '⿰亻主', 'sống / cư trú / ở', 'Người (亻) làm chủ (主) một ngôi nhà → sinh sống, ở lại.', '["往","注","主"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('来', 'lái', '木', 7, '来', 'đến / tới', 'Hình bông lúa chín cúi xuống → đi tới nơi này (hướng về phía người nói).', '["米","本","夹"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('开', 'kāi', '廾', 4, '开', 'mở / lái (xe) / bắt đầu', 'Hai tay đẩy chốt mở toang cánh cửa → mở ra, lái xe (开车).', '["关","升","并"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('东', 'dōng', '一', 5, '东', 'phương Đông / đồ đạc', 'Mặt trời mọc sau rặng cây ở phương Đông → ghép thành 东西 (đồ đạc).', '["车","乐","陈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('西', 'xī', '覀', 6, '西', 'phương Tây (东西)', 'Hình tổ chim khi chiều tà lúc mặt trời lặn ở phương Tây.', '["四","要","酒"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('漂', 'piào', '氵', 14, '⿰氵票', 'đẹp / nổi (漂亮)', 'Nước (氵) trong xanh lấp lánh (票) → xinh đẹp (漂亮).', '["票","飘"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('亮', 'liàng', '亠', 9, '⿳亠口几', 'sáng / đẹp (漂亮)', 'Trên có mái cao như chữ 高, ánh đèn tỏa sáng rực rỡ → đẹp (漂亮).', '["高","京","亭"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('衣', 'yī', '衣', 6, '衣', 'áo / quần áo (衣服)', 'Hình cổ áo, hai ống tay và vạt áo dài của bộ trang phục cổ.', '["表","农","依"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('服', 'fú', '月', 8, '⿰月𠬝', 'trang phục (衣服)', 'Bộ Nguyệt (月 - thân thể) mặc vừa vặn → ghép thành 衣服 (quần áo).', '["朋","报"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18)),
    ('些', 'xiē', '二', 8, '⿱此二', 'vài / một ít (这些, 一些)', 'Chữ Thử (此) trên chữ Nhị (二) → biểu thị số lượng bất định (vài, một số).', '["此","这"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18))
ON CONFLICT (char_value) DO UPDATE SET
    pinyin_default = EXCLUDED.pinyin_default,
    radical = EXCLUDED.radical,
    stroke_count = EXCLUDED.stroke_count,
    decomposition = EXCLUDED.decomposition,
    meaning_vi = EXCLUDED.meaning_vi,
    mnemonic_vi = EXCLUDED.mnemonic_vi,
    confusable_chars = EXCLUDED.confusable_chars,
    first_lesson_id = EXCLUDED.first_lesson_id;

-- Insert all 46 remaining HSK 1 vocabularies across Lessons 16-18 (15 + 15 + 16 = 46)
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 16 (15)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '零', 'líng', 'Số từ', 'số không (0)', '今年是二零二六年。', 'Jīnnián shì èr líng èr liù nián.', 'Năm nay là năm 2026.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '七', 'qī', 'Số từ', 'bảy (7)', '现在七点二十分。', 'Xiànzài qī diǎn èrshí fēn.', 'Bây giờ là 7 giờ 20 phút.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '八', 'bā', 'Số từ', 'tám (8)', '今天是八月九号。', 'Jīntiān shì bā yuè jiǔ hào.', 'Hôm nay là ngày 9 tháng 8.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '九', 'jiǔ', 'Số từ', 'chín (9)', '我有九本汉语书。', 'Wǒ yǒu jiǔ běn Hànyǔ shū.', 'Tôi có chín quyển sách tiếng Hán.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '岁', 'suì', 'Lượng từ', 'tuổi', '我妹妹今年七岁了。', 'Wǒ mèimei jīnnián qī suì le.', 'Em gái tôi năm nay bảy tuổi rồi.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '认识', 'rènshi', 'Động từ', 'quen biết', '认识你我很高兴！', 'Rènshi nǐ wǒ hěn gāoxìng!', 'Rất vui được quen biết bạn!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '先生', 'xiānsheng', 'Danh từ', 'ông, ngài, anh', '请问，先生贵姓？', 'Qǐngwèn, xiānsheng guìxìng?', 'Xin hỏi quý danh của ông là gì?', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '小姐', 'xiǎojiě', 'Danh từ', 'cô, tiểu thư', '那个小姐是我的好朋友。', 'Nà gè xiǎojiě shì wǒ de hǎo péngyou.', 'Cô gái kia là bạn tốt của tôi.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '同学', 'tóngxué', 'Danh từ', 'bạn học', '我们都是好同学。', 'Wǒmen dōu shì hǎo tóngxué.', 'Chúng tôi đều là bạn học tốt.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '谁', 'shéi', 'Đại từ', 'ai', '他是谁？他是我的同学。', 'Tā shì shéi? Tā shì wǒ de tóngxué.', 'Anh ấy là ai? Anh ấy là bạn học của tôi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '请', 'qǐng', 'Động từ', 'mời, xin', '请坐！请喝茶！', 'Qǐng zuò! Qǐng hē chá!', 'Mời ngồi! Mời uống trà!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '对不起', 'duìbuqǐ', 'Động từ', 'xin lỗi', '对不起，我今天很忙。', 'Duìbuqǐ, wǒ jīntiān hěn máng.', 'Xin lỗi, hôm nay tôi rất bận.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '不客气', 'bú kèqi', 'Thành ngữ', 'không có gì, đừng khách sáo', '谢谢你的帮忙！不客气！', 'Xièxie nǐ de bāngmáng! Bú kèqi!', 'Cảm ơn sự giúp đỡ của bạn! Không có gì!', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '我们', 'wǒmen', 'Đại từ', 'chúng tôi, chúng ta', '我们一起学习汉语！', 'Wǒmen yìqǐ xuéxí Hànyǔ!', 'Chúng ta cùng nhau học tiếng Hán nhé!', 14),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16), '字', 'zì', 'Danh từ', 'chữ, chữ viết', '她写的汉字真好！', 'Tā xiě de Hànzì zhēn hǎo!', 'Chữ Hán cô ấy viết đẹp thật!', 15),

    -- Lesson 17 (15)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '没关系', 'méi guānxi', 'Thành ngữ', 'không sao đâu', '对不起！没关系！', 'Duìbuqǐ! Méi guānxi!', 'Xin lỗi! Không sao đâu!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '喂', 'wèi', 'Thán từ', 'alô!', '喂，你好！你现在忙吗？', 'Wèi, nǐ hǎo! Nǐ xiànzài máng ma?', 'Alô, xin chào! Bây giờ bạn có bận không?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '打电话', 'dǎ diànhuà', 'Động từ', 'gọi điện thoại', '我下午给同学打电话。', 'Wǒ xiàwǔ gěi tóngxué dǎ diànhuà.', 'Chiều tôi gọi điện thoại cho bạn học.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '电视', 'diànshì', 'Danh từ', 'tivi, truyền hình', '妈妈下午在看电视。', 'Māma xiàwǔ zài kàn diànshì.', 'Buổi chiều mẹ đang xem tivi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '睡觉', 'shuìjiào', 'Động từ', 'ngủ, đi ngủ', '十点了，我想睡觉了。', 'Shí diǎn le, wǒ xiǎng shuìjiào le.', 'Mười giờ rồi, tôi muốn đi ngủ rồi.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '分钟', 'fēnzhōng', 'Danh từ', 'phút (khoảng thời gian)', '十分钟后我回家。', 'Shí fēnzhōng hòu wǒ huí jiā.', 'Mười phút sau tôi về nhà.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '中午', 'zhōngwǔ', 'Danh từ', 'buổi trưa', '今天中午我们在学校吃米饭。', 'Jīntiān zhōngwǔ wǒmen zài xuéxiào chī mǐfàn.', 'Trưa nay chúng tôi ăn cơm ở trường.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '狗', 'gǒu', 'Danh từ', 'con chó', '我的朋友有两个小狗。', 'Wǒ de péngyou yǒu liǎng gè xiǎo gǒu.', 'Bạn tôi có hai chú chó nhỏ.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '猫', 'māo', 'Danh từ', 'con mèo', '椅子下面有一个小猫！', 'Yǐzi xiàmiàn yǒu yí gè xiǎo māo!', 'Dưới ghế có một chú mèo nhỏ!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '儿子', 'érzi', 'Danh từ', 'con trai', '她的儿子今年八岁了。', 'Tā de érzi jīnnián bā suì le.', 'Con trai cô ấy năm nay tám tuổi rồi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '女儿', 'nǚ''ér', 'Danh từ', 'con gái', '她有一个儿子和一个女儿。', 'Tā yǒu yí gè érzi hé yí gè nǚ''ér.', 'Cô ấy có một con trai và một con gái.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '喜欢', 'xǐhuan', 'Động từ', 'thích', '我很喜欢看新电影。', 'Wǒ hěn xǐhuan kàn xīn diànyǐng.', 'Tôi rất thích xem phim mới.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '看见', 'kànjiàn', 'Động từ', 'nhìn thấy', '我在图书馆看见她了！', 'Wǒ zài túshūguǎn kànjiàn tā le!', 'Tôi đã nhìn thấy cô ấy ở thư viện!', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '菜', 'cài', 'Danh từ', 'món ăn, rau', '妈妈做的中国菜真好！', 'Māma zuò de Zhōngguó cài zhēn hǎo!', 'Món Trung Quốc mẹ nấu thật tuyệt!', 14),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17), '做', 'zuò', 'Động từ', 'làm, chế biến', '明天你做什么工作？', 'Míngtiān nǐ zuò shénme gōngzuò?', 'Ngày mai bạn làm công việc gì?', 15),

    -- Lesson 18 (16)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '北京', 'Běijīng', 'Danh từ', 'Bắc Kinh', '我希望明年坐飞机去北京。', 'Wǒ xīwàng míngnián zuò fēijī qù Běijīng.', 'Tôi hy vọng năm sau đi máy bay tới Bắc Kinh.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '住', 'zhù', 'Động từ', 'sống, cư trú, ở', '先生，你住在哪儿？我住在北京。', 'Nǐ zhù zài nǎr? Wǒ zhù zài Běijīng.', 'Bạn sống ở đâu? Tôi sống ở Bắc Kinh.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '来', 'lái', 'Động từ', 'đến, tới', '昨天他坐飞机来北京了。', 'Zuótiān tā zuò fēijī lái Běijīng le.', 'Hôm qua anh ấy đi máy bay tới Bắc Kinh rồi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '开', 'kāi', 'Động từ', 'lái (xe), mở', '我哥哥会开车去学校。', 'Wǒ gēge huì kāichē qù xuéxiào.', 'Anh trai tôi biết lái xe đi trường.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '饭店', 'fàndiàn', 'Danh từ', 'nhà hàng, khách sạn', '我们中午去那个饭店吃中国菜。', 'Wǒmen zhōngwǔ qù nà gè fàndiàn chī Zhōngguó cài.', 'Trưa nay chúng tôi đến nhà hàng kia ăn món Trung Quốc.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '东西', 'dōngxi', 'Danh từ', 'đồ vật, đồ đạc', '你在商店买什么东西？', 'Nǐ zài shāngdiàn mǎi shénme dōngxi?', 'Bạn mua đồ gì ở cửa hàng?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '漂亮', 'piàoliang', 'Tính từ', 'xinh đẹp, đẹp', '这些衣服真漂亮！', 'Zhèxiē yīfu zhēn piàoliang!', 'Mấy bộ quần áo này đẹp thật!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '衣服', 'yīfu', 'Danh từ', 'quần áo', '妹妹买了很多漂亮衣服。', 'Mèimei mǎi le hěn duō piàoliang yīfu.', 'Em gái mua rất nhiều quần áo đẹp.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '些', 'xiē', 'Lượng từ', 'vài, một số (这些, 一些)', '我买了一些水果和衣服。', 'Wǒ mǎi le yìxiē shuǐguǒ hé yīfu.', 'Tôi mua một ít hoa quả và quần áo.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '一点儿', 'yìdiǎnr', 'Số lượng từ', 'một chút, một ít', '我会说一点儿汉语。', 'Wǒ huì shuō yìdiǎnr Hànyǔ.', 'Tôi biết nói một chút tiếng Hán.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '怎么', 'zěnme', 'Đại từ', 'như thế nào, làm sao', '请问，这个字怎么读？怎么写？', 'Qǐngwèn, zhè gè zì zěnme dú?', 'Xin hỏi chữ này đọc như thế nào?', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '多', 'duō', 'Tính từ / Phó từ', 'nhiều, bao nhiêu (多大)', '北京人很多。她女儿今年多大了？', 'Tā nǚ''ér jīnnián duō dà le?', 'Con gái cô ấy năm nay mấy tuổi rồi?', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '少', 'shǎo', 'Tính từ', 'ít', '今天商店里的人很少。', 'Jīntiān shāngdiàn lǐ de rén hěn shǎo.', 'Hôm nay người trong cửa hàng rất ít.', 13),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '里', 'lǐ', 'Phương vị từ', 'trong, bên trong', '学校里有很多同学。', 'Xuéxiào lǐ yǒu hěn duō tóngxué.', 'Trong trường có rất nhiều bạn học.', 14),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '上', 'shàng', 'Động từ / Phương vị', 'trên, lên (车上, 桌子上)', '桌子上有很多漂亮衣服和书。', 'Zhuōzi shàng yǒu shū hé bēizi.', 'Trên bàn có sách và cốc.', 15),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18), '下', 'xià', 'Động từ / Phương vị', 'dưới, xuống (桌子下)', '椅子下面有一个小狗。', 'Yǐzi xiàmiàn yǒu yí gè xiǎo gǒu.', 'Dưới ghế có một chú chó nhỏ.', 16);

-- Rebuild vocab_hanzi_map cleanly for Lessons 16-18
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HANYU_1A' AND l.lesson_number BETWEEN 16 AND 18
ON CONFLICT DO NOTHING;

-- Grammar Points for Lessons 16-18 (2 per lesson = 6 grammar points)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    -- Lesson 16
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'Hỏi tuổi với 几岁 & Hỏi người với 谁', 'Chủ ngữ + 几岁了？ / ... + 是谁？',
     'Dùng 几岁 để hỏi tuổi trẻ em (dưới 10 tuổi); dùng đại từ nghi vấn 谁 (shéi) đặt đúng chỗ thông tin người cần hỏi.',
     '[{"zh":"妹妹今年七岁了。","pinyin":"Mèimei jīnnián qī suì le.","vi":"Em gái năm nay bảy tuổi rồi."},{"zh":"那个人是谁？他是我的同学。","pinyin":"Nà gè rén shì shéi? Tā shì wǒ de tóngxué.","vi":"Người kia là ai? Anh ấy là bạn học của tôi."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'Giao tiếp lịch sự: 请..., 对不起, 不客气', '请 + Động từ / 谢谢 — 不客气',
     'Dùng 请 trước động từ để mời lịch sự (请坐, 请喝茶). Khi ai cảm ơn, đáp lại 不客气 (đừng khách sáo).',
     '[{"zh":"先生，请坐，请喝茶！","pinyin":"Xiānsheng, qǐng zuò, qǐng hē chá!","vi":"Thưa ông, mời ngồi, mời uống trà!"},{"zh":"谢谢你的帮忙！不客气！","pinyin":"Xièxie nǐ de bāngmáng! Bú kèqi!","vi":"Cảm ơn sự giúp đỡ của bạn! Không có gì!"}]'::jsonb, 2),

    -- Lesson 17
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'Sở thích với 喜欢 & Bổ ngữ kết quả 看见', 'Chủ ngữ + 喜欢 + Động từ / Danh từ · Chủ ngữ + 看见 + ... + 了',
     '喜欢 bày tỏ sự yêu thích; 看见 nhấn mạnh kết quả mắt đã nhìn thấy rõ một đối tượng.',
     '[{"zh":"我女儿很喜欢小猫和小狗。","pinyin":"Wǒ nǚ''ér hěn xǐhuan xiǎo māo hé xiǎo gǒu.","vi":"Con gái tôi rất thích mèo nhỏ và chó nhỏ."},{"zh":"我在图书馆看见同学了！","pinyin":"Wǒ zài túshūguǎn kànjiàn tóngxué le!","vi":"Tôi đã nhìn thấy bạn học ở thư viện!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'Gọi điện thoại với 喂 & 给 + Ai + 打电话', '喂，你好！ / Chủ ngữ + 给 + Người nhận + 打电话',
     'Khi gọi cho ai, cụm "给 + Người nhận" luôn đứng TRƯỚC động từ 打电话.',
     '[{"zh":"喂，你好！请问你是谁？","pinyin":"Wèi, nǐ hǎo! Qǐngwèn nǐ shì shéi?","vi":"Alô, xin chào! Xin hỏi bạn là ai?"},{"zh":"今天中午我给妈妈打电话。","pinyin":"Jīntiān zhōngwǔ wǒ gěi māma dǎ diànhuà.","vi":"Trưa nay tôi gọi điện thoại cho mẹ."}]'::jsonb, 2),

    -- Lesson 18
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'Hỏi cách thức 怎么 + Động từ & Lượng từ 些 / 一点儿', '怎么 + Động từ？ / 这些 / 一些 / 一点儿 + Danh từ',
     'Đặt 怎么 trước động từ để hỏi cách làm ("làm sao / như thế nào": 怎么读, 怎么写, 怎么去).',
     '[{"zh":"请问，这个汉字怎么写？","pinyin":"Qǐngwèn, zhè gè Hànzì zěnme xiě?","vi":"Xin hỏi, chữ Hán này viết như thế nào?"},{"zh":"我在商店买了一些漂亮衣服。","pinyin":"Wǒ zài shāngdiàn mǎi le yìxiē piàoliang yīfu.","vi":"Tôi đã mua một ít quần áo đẹp ở cửa hàng."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'Động từ hướng 来 / 去 & Cư trú 住在', 'Chủ ngữ + 来 / 去 + Địa điểm · Chủ ngữ + 住在 + Địa điểm',
     '来 chỉ di chuyển hướng về phía người nói; 去 chỉ hướng rời xa. Địa điểm sống luôn dùng 住在 + Địa điểm.',
     '[{"zh":"我的朋友坐飞机来北京玩了。","pinyin":"Wǒ de péngyou zuò fēijī lái Běijīng wán le.","vi":"Bạn tôi đi máy bay tới Bắc Kinh chơi rồi."},{"zh":"我哥哥住在北京，他在饭店工作。","pinyin":"Wǒ gēge zhù zài Běijīng, tā zài fàndiàn gōngzuò.","vi":"Anh trai tôi sống ở Bắc Kinh, anh ấy làm việc ở nhà hàng."}]'::jsonb, 2);

-- Exercises for Lessons 16-18 (5 REORDER, 3 CLOZE, 3 TRANSLATION, 2 SENTENCE_WRITE, 1 ESSAY + 2 PASSAGE_TRANSLATION at L18)
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- LESSON 16 (Allowed: L1-15 + 零 七 八 九 岁 认 识 先 姐 同 谁 对 客)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu chào làm quen","tokens":["很高兴","你","认识","我"],"pinyin":"Rènshi nǐ wǒ hěn gāoxìng!","meaningVi":"Rất vui được quen biết bạn!"}'::jsonb, '["认识你我很高兴","我认识你很高兴"]'::jsonb, '[]'::jsonb, 16, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Em gái tôi năm nay bảy tuổi rồi.","tokens":["七岁了","今年","我妹妹"],"pinyin":"Wǒ mèimei jīnnián qī suì le.","meaningVi":"Em gái tôi năm nay bảy tuổi rồi."}'::jsonb, '["我妹妹今年七岁了","今年我妹妹七岁了"]'::jsonb, '[]'::jsonb, 16, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Người kia là ai?","tokens":["是谁","那个人"],"pinyin":"Nà gè rén shì shéi?","meaningVi":"Người kia là ai?"}'::jsonb, '["那个人是谁"]'::jsonb, '[]'::jsonb, 16, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi đều là bạn học tốt.","tokens":["好同学","都是","我们"],"pinyin":"Wǒmen dōu shì hǎo tóngxué.","meaningVi":"Chúng tôi đều là bạn học tốt."}'::jsonb, '["我们都是好同学"]'::jsonb, '[]'::jsonb, 16, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Thưa ông, mời ngồi, mời uống trà!","tokens":["请喝茶","请坐","先生"],"pinyin":"Xiānsheng, qǐng zuò, qǐng hē chá!","meaningVi":"Thưa ông, mời ngồi, mời uống trà!"}'::jsonb, '["先生请坐请喝茶"]'::jsonb, '[]'::jsonb, 16, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"____，我今天工作太忙了！","options":["对不起","不客气","认识","请问"],"pinyin":"Duìbuqǐ, wǒ jīntiān gōngzuò tài máng le!","meaningVi":"Xin lỗi, hôm nay công việc của tôi bận quá rồi!"}'::jsonb, '["对不起"]'::jsonb, '[]'::jsonb, 16, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"谢谢你帮忙！____！","options":["不客气","对不起","请问","认识"],"pinyin":"Xièxie nǐ bāngmáng! Bú kèqi!","meaningVi":"Cảm ơn bạn giúp đỡ! Đừng khách sáo!"}'::jsonb, '["不客气"]'::jsonb, '[]'::jsonb, 16, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"请问，那个同学是____？他是我的汉语老师。","options":["谁","几","哪","多少"],"pinyin":"Qǐngwèn, nà gè tóngxué shì shéi?","meaningVi":"Xin hỏi, bạn học kia là ai? Anh ấy là thầy giáo tiếng Hán của tôi."}'::jsonb, '["谁"]'::jsonb, '[]'::jsonb, 16, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'TRANSLATION', 1, '{"meaningVi":"Rất vui được quen biết bạn! Chúng ta đều là bạn học.","pinyin":"Rènshi nǐ hěn gāoxìng! Wǒmen dōu shì tóngxué."}'::jsonb, '["认识你很高兴我们都是同学","认识你我很高兴我们都是同学"]'::jsonb, '[]'::jsonb, 16, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'TRANSLATION', 2, '{"meaningVi":"Hôm nay là ngày 9 tháng 8 năm 2026.","pinyin":"Jīntiān shì èr líng èr liù nián bā yuè jiǔ hào."}'::jsonb, '["今天是二零二六年八月九号","二零二六年八月九号"]'::jsonb, '[]'::jsonb, 16, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'TRANSLATION', 2, '{"meaningVi":"Em gái tôi năm nay tám tuổi rồi, chữ viết của em ấy đẹp thật!","pinyin":"Wǒ mèimei jīnnián bā suì le, tā xiě de zì zhēn hǎokàn!"}'::jsonb, '["我妹妹今年八岁了她写的字真好看","我妹妹今年八岁了她写的字真好"]'::jsonb, '[]'::jsonb, 16, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"认识你我很高兴！","pinyin":"Rènshi nǐ wǒ hěn gāoxìng!","meaningVi":"Rất vui được quen biết bạn!","highlightVocab":["认识","高兴"]}'::jsonb, '["认识你我很高兴"]'::jsonb, '[]'::jsonb, 16, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"对不起！谢谢你的帮忙！不客气！","pinyin":"Duìbuqǐ! Xièxie nǐ de bāngmáng! Bú kèqi!","meaningVi":"Xin lỗi! Cảm ơn sự giúp đỡ của bạn! Không có gì!","highlightVocab":["对不起","不客气"]}'::jsonb, '["对不起谢谢你的帮忙不客气"]'::jsonb, '[]'::jsonb, 16, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 16),
     'ESSAY', 2, '{"topicVi":"Viết đoạn hội thoại làm quen lịch sự với 先生 / 小姐 / 同学, hỏi tuổi hoặc số, kèm xin lỗi và cảm ơn.","requiredWords":["认识","先生","小姐","同学","岁","对不起","不客气"],"grammarHints":["认识你很高兴！","谢谢 — 不客气"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 16, 40),

    -- =========================================================================
    -- LESSON 17 (Allowed: L1-16 + 关 系 喂 打 视 睡 钟 狗 猫 女 喜 欢)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin lỗi! Không sao đâu!","tokens":["没关系","对不起"],"pinyin":"Duìbuqǐ! Méi guānxi!","meaningVi":"Xin lỗi! Không sao đâu!"}'::jsonb, '["对不起没关系"]'::jsonb, '[]'::jsonb, 17, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Buổi chiều tôi gọi điện cho bạn học.","tokens":["打电话","我","给同学","下午"],"pinyin":"Xiàwǔ wǒ gěi tóngxué dǎ diànhuà.","meaningVi":"Buổi chiều tôi gọi điện cho bạn học."}'::jsonb, '["下午我给同学打电话","我下午给同学打电话"]'::jsonb, '[]'::jsonb, 17, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi rất thích xem phim mới và xem tivi.","tokens":["看电视","喜欢","新电影和","我很"],"pinyin":"Wǒ hěn xǐhuan kàn xīn diànyǐng hé diànshì.","meaningVi":"Tôi rất thích xem phim mới và xem tivi."}'::jsonb, '["我很喜欢看新电影和看电视","我很喜欢看新电影和电视"]'::jsonb, '[]'::jsonb, 17, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Con gái cô ấy rất thích mèo nhỏ và chó nhỏ.","tokens":["和小狗","小猫","她女儿","很喜欢"],"pinyin":"Tā nǚ''ér hěn xǐhuan xiǎo māo hé xiǎo gǒu.","meaningVi":"Con gái cô ấy rất thích mèo nhỏ và chó nhỏ."}'::jsonb, '["她女儿很喜欢小猫和小狗","她女儿很喜欢小狗和小猫"]'::jsonb, '[]'::jsonb, 17, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi nhìn thấy chú chó nhỏ dưới gầm ghế rồi!","tokens":["看见小狗了","我在","下面","椅子"],"pinyin":"Wǒ zài yǐzi xiàmiàn kànjiàn xiǎo gǒu le!","meaningVi":"Tôi nhìn thấy chú chó nhỏ dưới gầm ghế rồi!"}'::jsonb, '["我在椅子下面看见小狗了"]'::jsonb, '[]'::jsonb, 17, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"对不起！____！我们是好朋友。","options":["没关系","不客气","打电话","看电视"],"pinyin":"Duìbuqǐ! Méi guānxi!","meaningVi":"Xin lỗi! Không sao đâu! Chúng ta là bạn tốt."}'::jsonb, '["没关系"]'::jsonb, '[]'::jsonb, 17, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"____，你好！请问你是同学吗？","options":["喂","吗","呢","岁"],"pinyin":"Wèi, nǐ hǎo!","meaningVi":"Alô, xin chào! Xin hỏi bạn là bạn học phải không?"}'::jsonb, '["喂"]'::jsonb, '[]'::jsonb, 17, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"今天____十二点，我们在学校吃米饭。","options":["中午","分钟","睡觉","看见"],"pinyin":"Jīntiān zhōngwǔ shí''èr diǎn...","meaningVi":"Mười hai giờ trưa nay chúng tôi ăn cơm ở trường."}'::jsonb, '["中午"]'::jsonb, '[]'::jsonb, 17, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'TRANSLATION', 1, '{"meaningVi":"Alô, xin chào! Tôi gọi điện thoại cho bạn học.","pinyin":"Wèi, nǐ hǎo! Wǒ gěi tóngxué dǎ diànhuà."}'::jsonb, '["喂你好我给同学打电话"]'::jsonb, '[]'::jsonb, 17, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'TRANSLATION', 2, '{"meaningVi":"Cô ấy có một con trai tám tuổi và một con gái năm tuổi.","pinyin":"Tā yǒu yí gè bā suì de érzi hé yí gè wǔ suì de nǚ''ér."}'::jsonb, '["她有一个八岁的儿子和一个五岁的女儿","她有八岁的儿子和五岁的女儿"]'::jsonb, '[]'::jsonb, 17, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'TRANSLATION', 2, '{"meaningVi":"Mười phút sau tôi muốn đi ngủ, không xem tivi nữa.","pinyin":"Shí fēnzhōng hòu wǒ xiǎng shuìjiào le, bú kàn diànshì le."}'::jsonb, '["十分钟后我想睡觉了不看电视了","十分钟后我想睡觉不看电视"]'::jsonb, '[]'::jsonb, 17, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"对不起！没关系！","pinyin":"Duìbuqǐ! Méi guānxi!","meaningVi":"Xin lỗi! Không sao đâu!","highlightVocab":["对不起","没关系"]}'::jsonb, '["对不起没关系"]'::jsonb, '[]'::jsonb, 17, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我喜欢看电视，也很喜欢小猫和小狗。","pinyin":"Wǒ xǐhuan kàn diànshì, yě hěn xǐhuan xiǎo māo hé xiǎo gǒu.","meaningVi":"Tôi thích xem tivi, cũng rất thích mèo nhỏ và chó nhỏ.","highlightVocab":["喜欢","电视","猫","狗"]}'::jsonb, '["我喜欢看电视也很喜欢小猫和小狗"]'::jsonb, '[]'::jsonb, 17, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 17),
     'ESSAY', 2, '{"topicVi":"Kể về buổi trưa, thói quen xem tivi/ngủ, thú cưng (小狗, 小猫) và một cuộc điện thoại với bạn học.","requiredWords":["打电话","电视","睡觉","中午","分钟","喜欢","看见"],"grammarHints":["给 + Ai + 打电话","Chủ ngữ + 喜欢 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 17, 40),

    -- =========================================================================
    -- LESSON 18 (Allowed: L1-17 + 北 京 住 来 开 东 西 漂 亮 衣 服 些) + FULL HSK 1 CAPSTONE
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin hỏi bạn sống ở đâu? Tôi sống ở Bắc Kinh.","tokens":["住在北京","我","在哪儿","你住"],"pinyin":"Nǐ zhù zài nǎr? Wǒ zhù zài Běijīng.","meaningVi":"Bạn sống ở đâu? Tôi sống ở Bắc Kinh."}'::jsonb, '["你住在哪儿我住在北京"]'::jsonb, '[]'::jsonb, 18, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mấy bộ quần áo này đẹp quá thật đấy!","tokens":["真漂亮","衣服","这些"],"pinyin":"Zhèxiē yīfu zhēn piàoliang!","meaningVi":"Mấy bộ quần áo này đẹp thật đấy!"}'::jsonb, '["这些衣服真漂亮"]'::jsonb, '[]'::jsonb, 18, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Xin hỏi chữ Hán này viết như thế nào?","tokens":["怎么写","汉字","这个","请问"],"pinyin":"Qǐngwèn, zhè gè Hànzì zěnme xiě?","meaningVi":"Xin hỏi chữ Hán này viết như thế nào?"}'::jsonb, '["请问这个汉字怎么写"]'::jsonb, '[]'::jsonb, 18, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bạn muốn mua đồ gì ở cửa hàng?","tokens":["买什么东西","你想在","商店"],"pinyin":"Nǐ xiǎng zài shāngdiàn mǎi shénme dōngxi?","meaningVi":"Bạn muốn mua đồ gì ở cửa hàng?"}'::jsonb, '["你想在商店买什么东西"]'::jsonb, '[]'::jsonb, 18, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Hôm qua anh trai tôi lái xe đến nhà hàng.","tokens":["来饭店了","开车","我哥哥","昨天"],"pinyin":"Zuótiān wǒ gēge kāichē lái fàndiàn le.","meaningVi":"Hôm qua anh trai tôi lái xe đến nhà hàng."}'::jsonb, '["昨天我哥哥开车来饭店了","我哥哥昨天开车来饭店了"]'::jsonb, '[]'::jsonb, 18, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"请问，这个汉字____读？","options":["怎么","怎么样","多少","谁"],"pinyin":"Qǐngwèn, zhè gè Hànzì zěnme dú?","meaningVi":"Xin hỏi chữ Hán này đọc như thế nào?"}'::jsonb, '["怎么"]'::jsonb, '[]'::jsonb, 18, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"小姐，这____衣服真漂亮，多少钱？","options":["些","点","本","岁"],"pinyin":"Xiǎojiě, zhèxiē yīfu zhēn piàoliang, duōshao qián?","meaningVi":"Cô ơi, mấy bộ quần áo này đẹp quá, bao nhiêu tiền?"}'::jsonb, '["些"]'::jsonb, '[]'::jsonb, 18, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"我哥哥会____车去医院工作。","options":["开","住","买","打"],"pinyin":"Wǒ gēge huì kāichē qù yīyuàn gōngzuò.","meaningVi":"Anh trai tôi biết lái xe đến bệnh viện làm việc."}'::jsonb, '["开"]'::jsonb, '[]'::jsonb, 18, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'TRANSLATION', 1, '{"meaningVi":"Tôi sống ở Bắc Kinh, bạn sống ở đâu?","pinyin":"Wǒ zhù zài Běijīng, nǐ zhù zài nǎr?"}'::jsonb, '["我住在北京你住在哪儿"]'::jsonb, '[]'::jsonb, 18, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'TRANSLATION', 2, '{"meaningVi":"Tôi muốn uống một chút trà nóng và ăn một ít hoa quả.","pinyin":"Wǒ xiǎng hē yìdiǎnr rè chá hé chī yìxiē shuǐguǒ."}'::jsonb, '["我想喝一点儿热茶和吃一些水果","我想喝一点儿热茶吃一些水果"]'::jsonb, '[]'::jsonb, 18, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'TRANSLATION', 2, '{"meaningVi":"Em gái tôi mua rất nhiều đồ đạc và quần áo đẹp.","pinyin":"Wǒ mèimei mǎi le hěn duō dōngxi hé piàoliang yīfu."}'::jsonb, '["我妹妹买了很多东西和漂亮衣服"]'::jsonb, '[]'::jsonb, 18, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"这些衣服真漂亮，多少钱？","pinyin":"Zhèxiē yīfu zhēn piàoliang, duōshao qián?","meaningVi":"Mấy bộ quần áo này đẹp thật, bao nhiêu tiền?","highlightVocab":["这些","衣服","漂亮"]}'::jsonb, '["这些衣服真漂亮多少钱"]'::jsonb, '[]'::jsonb, 18, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"昨天她坐飞机来北京住饭店了。","pinyin":"Zuótiān tā zuò fēijī lái Běijīng zhù fàndiàn le.","meaningVi":"Hôm qua cô ấy đi máy bay tới Bắc Kinh ở khách sạn rồi.","highlightVocab":["来","北京","住","饭店"]}'::jsonb, '["昨天她坐飞机来北京住饭店了"]'::jsonb, '[]'::jsonb, 18, 26),

    -- Lesson 18 Full HSK 1 Capstone Reading Passage 1 (Bài 1-18)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Chuyến đi Bắc Kinh & Mua sắm (Full HSK 1)",
       "milestoneLabel": "Tổng kết Full HSK 1 (Phạm vi Bài 1–18)",
       "passageZh": "喂，你好！昨天我坐飞机来北京了，现在我住在学校前面的北京饭店。今天上午天气真好，不冷也不热。我和中国同学一起坐出租车去大商店买东西。那个商店里人很多，妹妹买了一些漂亮衣服，我买了一点儿水果和两本新书。",
       "passagePinyin": "Wèi, nǐ hǎo! Zuótiān wǒ zuò fēijī lái Běijīng le, xiànzài wǒ zhù zài xuéxiào qiánmiàn de Běijīng fàndiàn. Jīntiān shàngwǔ tiānqì zhēn hǎo, bù lěng yě bú rè. Wǒ hé Zhōngguó tóngxué yìqǐ zuò chūzūchē qù dà shāngdiàn mǎi dōngxi. Nà gè shāngdiàn lǐ rén hěn duō, mèimei mǎi le yìxiē piàoliang yīfu, wǒ mǎi le yìdiǎnr shuǐguǒ hé liǎng běn xīn shū.",
       "referenceVi": "Alô, xin chào! Hôm qua tôi đã đi máy bay tới Bắc Kinh, bây giờ tôi ở khách sạn Bắc Kinh phía trước trường học. Sáng nay thời tiết thật đẹp, không lạnh cũng không nóng. Tôi cùng bạn học Trung Quốc đi taxi tới cửa hàng lớn mua đồ. Bên trong cửa hàng đó rất đông người, em gái mua một ít quần áo đẹp, tôi mua một chút hoa quả và hai quyển sách mới.",
       "keyPointsVi": ["Alô xin chào, hôm qua bay tới Bắc Kinh", "Hiện đang ở khách sạn Bắc Kinh phía trước trường", "Sáng nay thời tiết đẹp, không lạnh không nóng", "Cùng bạn học Trung Quốc đi taxi tới cửa hàng lớn mua đồ", "Cửa hàng rất đông người, em gái mua quần áo đẹp", "Tôi mua một ít hoa quả và hai quyển sách mới"],
       "vocabFocus": ["喂", "来", "北京", "住", "饭店", "同学", "东西", "里", "漂亮", "衣服", "一些", "一点儿"],
       "sentencePairs": [
         {"zh": "喂，你好！昨天我坐飞机来北京了，现在我住在学校前面的北京饭店。", "pinyin": "Wèi, nǐ hǎo! Zuótiān wǒ zuò fēijī lái Běijīng le, xiànzài wǒ zhù zài xuéxiào qiánmiàn de Běijīng fàndiàn.", "vi": "Alô, xin chào! Hôm qua tôi đã đi máy bay tới Bắc Kinh, bây giờ tôi ở khách sạn Bắc Kinh phía trước trường."},
         {"zh": "今天上午天气真好，不冷也不热。", "pinyin": "Jīntiān shàngwǔ tiānqì zhēn hǎo, bù lěng yě bú rè.", "vi": "Sáng nay thời tiết thật đẹp, không lạnh cũng không nóng."},
         {"zh": "我和中国同学一起坐出租车去大商店买东西。", "pinyin": "Wǒ hé Zhōngguó tóngxué yìqǐ zuò chūzūchē qù dà shāngdiàn mǎi dōngxi.", "vi": "Tôi cùng bạn học Trung Quốc đi taxi tới cửa hàng lớn mua đồ."},
         {"zh": "那个商店里人很多，妹妹买了一些漂亮衣服，我买了一点儿水果和两本新书。", "pinyin": "Nà gè shāngdiàn lǐ rén hěn duō, mèimei mǎi le yìxiē piàoliang yīfu, wǒ mǎi le yìdiǎnr shuǐguǒ hé liǎng běn xīn shū.", "vi": "Trong cửa hàng đó rất đông người, em gái mua vài bộ quần áo đẹp, tôi mua chút hoa quả và hai quyển sách mới."}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 18, 30),

    -- Lesson 18 Full HSK 1 Capstone Reading Passage 2 (Bài 1-18)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Cuộc sống ở Bắc Kinh & Đạt chuẩn HSK 1",
       "milestoneLabel": "Tổng kết Full HSK 1 (Phạm vi Bài 1–18)",
       "passageZh": "周末中午，我的同学开车来饭店看我。她有一个八岁的儿子和一个六岁的女儿，桌子上面有她的手机，椅子下面有一个小猫和一个小狗，真可爱！我们一起吃中国菜，喝热茶，说说汉语，听听英语。下午五点十分，我给妈妈打电话，她在家看电视呢。认识你们我很高兴！谢谢老师和朋友！",
       "passagePinyin": "Zhōumò zhōngwǔ, wǒ de tóngxué kāichē lái fàndiàn kàn wǒ. Tā yǒu yí gè bā suì de érzi hé yí gè liù suì de nǚ''ér. Zhuōzi shàngmiàn yǒu tā de shǒujī, yǐzi xiàmiàn yǒu yí gè xiǎo māo hé yí gè xiǎo gǒu, zhēn kě''ài! Wǒmen yìqǐ chī Zhōngguó cài, hē rè chá, shuōshuō Hànyǔ, tīngtīng Yīngyǔ. Xiàwǔ wǔ diǎn shí fēn, wǒ gěi māma dǎ diànhuà, tā zài jiā kàn diànshì ne. Rènshi nǐmen wǒ hěn gāoxìng! Xièxie lǎoshī hé péngyou!",
       "referenceVi": "Trưa cuối tuần, bạn học của tôi lái xe tới nhà hàng/khách sạn thăm tôi. Cô ấy có một con trai tám tuổi và một con gái sáu tuổi. Trên bàn có điện thoại của cô ấy, dưới ghế có một chú mèo nhỏ và một chú chó nhỏ, thật đáng yêu! Chúng tôi cùng nhau ăn món Trung Quốc, uống trà nóng, nói tiếng Hán, nghe tiếng Anh. 5 giờ 10 chiều, tôi gọi điện cho mẹ, mẹ đang xem tivi ở nhà. Quen biết mọi người tôi rất vui! Cảm ơn thầy cô và bạn bè!",
       "keyPointsVi": ["Trưa cuối tuần bạn học lái xe tới thăm tôi", "Bạn có con trai tám tuổi và con gái sáu tuổi", "Trên bàn có điện thoại, dưới ghế có mèo nhỏ và chó nhỏ đáng yêu", "Cùng ăn món Trung, uống trà nóng, nói tiếng Hán", "5 giờ 10 chiều gọi điện cho mẹ đang xem tivi ở nhà", "Vui mừng và cảm ơn thầy cô, bạn bè"],
       "vocabFocus": ["周末", "中午", "开车", "岁", "儿子", "女儿", "猫", "狗", "打电话", "看电视", "认识", "高兴"],
       "sentencePairs": [
         {"zh": "周末中午，我的同学开车来饭店看我。", "pinyin": "Zhōumò zhōngwǔ, wǒ de tóngxué kāichē lái fàndiàn kàn wǒ.", "vi": "Trưa cuối tuần, bạn học của tôi lái xe tới nhà hàng/khách sạn thăm tôi."},
         {"zh": "她有一个八岁的儿子和一个六岁的女儿。", "pinyin": "Tā yǒu yí gè bā suì de érzi hé yí gè liù suì de nǚ''ér.", "vi": "Cô ấy có một con trai tám tuổi và một con gái sáu tuổi."},
         {"zh": "桌子上面有她的手机，椅子下面有一个小猫和一个小狗，真可爱！", "pinyin": "Zhuōzi shàngmiàn yǒu tā de shǒujī, yǐzi xiàmiàn yǒu yí gè xiǎo māo hé yí gè xiǎo gǒu, zhēn kě''ài!", "vi": "Trên bàn có điện thoại của cô ấy, dưới ghế có một chú mèo nhỏ và một chú chó nhỏ, thật đáng yêu!"},
         {"zh": "我们一起吃中国菜，喝热茶，说说汉语。", "pinyin": "Wǒmen yìqǐ chī Zhōngguó cài, hē rè chá, shuōshuō Hànyǔ.", "vi": "Chúng tôi cùng ăn món Trung Quốc, uống trà nóng, nói tiếng Hán."},
         {"zh": "下午五点十分，我给妈妈打电话，她在家看电视呢。认识你们我很高兴，谢谢老师和朋友！", "pinyin": "Xiàwǔ wǔ diǎn shí fēn, wǒ gěi māma dǎ diànhuà, tā zài jiā kàn diànshì ne. Rènshi nǐmen wǒ hěn gāoxìng, xièxie lǎoshī hé péngyou!", "vi": "5 giờ 10 chiều tôi gọi điện cho mẹ, mẹ đang xem tivi ở nhà. Quen biết các bạn tôi rất vui, cảm ơn thầy cô và bạn bè!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 18, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 18),
     'ESSAY', 3, '{"topicVi":"Bài viết tốt nghiệp HSK 1 (6–8 câu): Kể về chuyến đi Bắc Kinh hoặc một ngày cuối tuần của bạn (ăn uống, mua sắm, gọi điện cho gia đình, cảm nghĩ).","requiredWords":["北京","住","来","饭店","漂亮","衣服","东西","一点儿","怎么"],"grammarHints":["Chủ ngữ + 住在 + Địa điểm","怎么 + Động từ？ / 这些 / 一点儿"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 18, 40);
