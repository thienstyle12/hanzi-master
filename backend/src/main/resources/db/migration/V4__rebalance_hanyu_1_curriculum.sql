-- V4: Rebalance HANYU_1A Lessons 1-6 into a smooth, sentence-first cumulative progression
-- Vocab count per lesson: 8 -> 8 -> 9 -> 9 -> 10 -> 10 (total 54 vocabularies, 64 core Hanzi)
-- Every example sentence and exercise in Lesson N strictly uses only characters from Lessons 1..N.

UPDATE courses
SET description = 'Lộ trình 6 bài nền tảng cân đối (8 → 10 từ/bài), mỗi bài đều có từ nối và cấu trúc câu để đặt câu, luyện viết tay và viết đoạn văn ngay.'
WHERE code = 'HANYU_1A';

-- Update existing Lessons 1-6 in place so lesson IDs and foreign keys remain intact
UPDATE lessons
SET title = '你好 (Chào hỏi & Hỏi thăm)',
    lesson_type = 'STANDARD',
    summary = '8 từ vựng mở đầu giúp chào hỏi, hỏi thăm sức khỏe và nói lời cảm ơn ngay từ Bài 1.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 1;

UPDATE lessons
SET title = '你叫什么名字 (Họ tên & Lịch sự)',
    lesson_type = 'STANDARD',
    summary = '8 từ vựng hỏi họ tên lịch sự, đại từ nghi vấn 什么 và chào tạm biệt.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 2;

UPDATE lessons
SET title = '你是哪国人 (Quốc tịch & Nghề nghiệp)',
    lesson_type = 'STANDARD',
    summary = '9 từ vựng giới thiệu quốc tịch, nghề nghiệp với động từ 是 và phó từ 也.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 3;

UPDATE lessons
SET title = '我学习汉语 (Học tiếng Hán & Sở hữu 的)',
    lesson_type = 'STANDARD',
    summary = '9 từ vựng về việc học tiếng Hán, đọc viết chữ Hán và trợ từ kết cấu 的.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 4;

UPDATE lessons
SET title = '我爱我的家 (Gia đình & Từ nối 有/和/都)',
    lesson_type = 'STANDARD',
    summary = '10 từ vựng về gia đình kết hợp các từ nối quan trọng 有, 和, 都 để viết đoạn văn liền mạch.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 5;

UPDATE lessons
SET title = '我们在图书馆 (Sinh hoạt & Nơi chốn)',
    lesson_type = 'STANDARD',
    summary = '10 từ vựng chỉ địa điểm, hành động hằng ngày với 去, 在, 呢 và đại từ số nhiều 们.'
WHERE course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A') AND lesson_number = 6;

-- Clear old child data for HANYU_1A Lessons 1-6 only
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6
);

-- Detach unused legacy seed characters from Lessons 1-6 while keeping them in hanzi_characters
UPDATE hanzi_characters
SET first_lesson_id = NULL
WHERE first_lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6
);

-- Upsert all 64 Hanzi characters introduced across Balanced Lessons 1-6
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 1 (8 chars)
    ('我', 'wǒ', '戈', 7, '⿰扌戈', 'tôi / mình', 'Tay cầm vũ khí bảo vệ bản thân → tôi.', '["找","钱"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('你', 'nǐ', '亻', 7, '⿰亻尔', 'bạn / anh / chị', 'Bộ Nhân đứng (亻) bên trái chỉ người đối diện với mình.', '["您","称"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('好', 'hǎo', '女', 6, '⿰女子', 'tốt / khỏe', 'Bên trái là phụ nữ (女), bên phải là con nhỏ (子) → mẹ con sum vầy là điều tốt đẹp.', '["如","妈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('吗', 'ma', '口', 6, '⿰口马', 'không? (trợ từ nghi vấn)', 'Miệng (口) hỏi + chữ mượn âm 马 (mǎ) → đặt cuối câu để hỏi.', '["妈","马","骂"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('很', 'hěn', '彳', 9, '⿰彳艮', 'rất', 'Bộ Sách (彳 - bước đi) kết hợp với 艮 (cấn).', '["跟","银","根"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('不', 'bù', '一', 4, '⿱一不', 'không', 'Nét ngang ở trên chắn lại, mang ý nghĩa phủ định.', '["下","木"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('忙', 'máng', '忄', 6, '⿰忄亡', 'bận rộn', 'Tâm đứng (忄 - lòng) + Vong (亡 - mất) → bận đến mức đánh mất cả tâm trí.', '["忘","盲","茫"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),
    ('谢', 'xiè', '讠', 12, '⿰讠射', 'cảm ơn', 'Bộ Ngôn (讠 - lời nói) + 射 → mở lời nói cảm tạ.', '["射","语"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1)),

    -- Lesson 2 (12 chars)
    ('请', 'qǐng', '讠', 10, '⿰讠青', 'xin / mời', 'Bộ Ngôn (讠 - lời nói) + 青 → mở lời mời lịch sự.', '["清","情","晴"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('问', 'wèn', '门', 6, '⿵门口', 'hỏi', 'Cái miệng (口) thò vào cánh cửa (门) để hỏi thăm.', '["间","闻","闷"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('贵', 'guì', '贝', 9, '⿱中一贝', 'quý / đắt', 'Dưới có bộ Bối (贝 - vỏ sò quý) → vật quý hoặc dùng hỏi họ kính trọng.', '["费","遗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('姓', 'xìng', '女', 8, '⿰女生', 'họ (tên họ)', 'Bộ Nữ (女) + Sinh (生) → thời cổ họ theo dòng mẹ.', '["性","星"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('叫', 'jiào', '口', 5, '⿰口丩', 'gọi / tên là', 'Dùng miệng (口) để gọi.', '["收","纠"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('什', 'shén', '亻', 4, '⿰亻十', 'cái gì (trong 什么)', 'Bộ Nhân đứng (亻) + số mười (十).', '["汁","叶"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('么', 'me', '丿', 3, '⿱丿厶', '(trợ từ trong 什么)', 'Chữ 3 nét luôn đi sau 什 tạo thành 什么.', '["公","去"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('名', 'míng', '口', 6, '⿱夕口', 'tên / danh tiếng', 'Trời tối (夕) không thấy mặt nên phải dùng miệng (口) gọi tên.', '["各","多"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('字', 'zì', '宀', 6, '⿱宀子', 'chữ / văn tự', 'Dưới mái nhà (宀) nuôi dạy đứa con (子) học chữ.', '["学","子"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('他', 'tā', '亻', 5, '⿰亻也', 'anh ấy / ông ấy', 'Bộ Nhân đứng (亻) + 也 → chỉ người thứ ba.', '["她","地"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('再', 'zài', '冂', 6, '⿱一冉', 'lại / hẹn lại', 'Dùng trong 再见 (tạm biệt = hẹn gặp lại).', '["在","存"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),
    ('见', 'jiàn', '见', 4, '见', 'gặp / thấy', 'Hình con mắt trên đôi chân → đi đến để gặp gỡ.', '["贝","风"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2)),

    -- Lesson 3 (12 chars)
    ('是', 'shì', '日', 9, '⿱日疋', 'là / đúng', 'Trên là Nhật (日 - sáng rõ), dưới là Chính → rõ ràng là đúng.', '["足","走"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('哪', 'nǎ', '口', 9, '⿰口那', 'nào / đâu', 'Bộ Khẩu (口 - hỏi) + 那 → hỏi chỗ nào, nước nào.', '["那","喝"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('国', 'guó', '囗', 8, '⿴囗玉', 'nước / quốc gia', 'Trong biên giới (囗) có ngọc quý (玉) bảo vệ → đất nước.', '["园","图","因"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('人', 'rén', '人', 2, '人', 'người', 'Hai nét chống vào nhau như dáng người đang đứng bước đi.', '["入","八"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('中', 'zhōng', '丨', 4, '⿻口丨', 'giữa / trung tâm', 'Một nét sổ thẳng xuyên chính giữa khung vuông.', '["申","由","甲"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('越', 'yuè', '走', 12, '⿺走戉', 'Việt (Việt Nam) / vượt qua', 'Bộ Tẩu (走 - chạy) + 戉 → chữ đầu trong 越南 (Việt Nam).', '["超","起","赶"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('南', 'nán', '十', 9, '⿱十⿵冂𢆉', 'phương Nam', 'Chữ thứ hai trong 越南 (Việt Nam) chỉ phương Nam.', '["献","商"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('老', 'lǎo', '耂', 6, '⿱耂匕', 'già / thầy (kính trọng)', 'Người lớn tuổi chống gậy, ghép trong 老师 (thầy/cô giáo).', '["考","孝","者"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('师', 'shī', '巾', 6, '⿰刂币', 'thầy / sư phụ', 'Người truyền dạy kiến thức.', '["帅","归"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('学', 'xué', '子', 8, '⿱⺍子', 'học / học tập', 'Đứa trẻ (子) dưới mái nhà chăm chỉ học hành.', '["字","觉"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('生', 'shēng', '生', 5, '生', 'sinh ra / học sinh', 'Cây non mọc mầm từ đất → sinh trưởng, dùng trong 学生.', '["牛","午","失"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),
    ('也', 'yě', '乙', 3, '也', 'cũng', 'Dạng đơn giản của chữ 他 khi bỏ bộ Nhân đứng.', '["他","她","地"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3)),

    -- Lesson 4 (10 chars)
    ('的', 'de', '白', 8, '⿰白勺', 'của (trợ từ kết cấu)', 'Bộ Bạch (白) + Thược (勺) → nối định ngữ và danh từ.', '["地","得"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('习', 'xí', '乙', 3, '习', 'ôn tập / thực hành', 'Hình cánh chim non tập bay đi bay lại nhiều lần.', '["刀","刁"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('汉', 'hàn', '氵', 5, '⿰氵又', 'Hán (tiếng Hán)', 'Ba chấm thủy (氵) + 又 → dùng trong 汉语, 汉字.', '["叹","仅","汗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('语', 'yǔ', '讠', 9, '⿰讠吾', 'ngôn ngữ / tiếng', 'Bộ Ngôn (讠 - lời nói) + 吾 → lời nói thành ngôn ngữ.', '["话","说","请"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('难', 'nán', '又', 10, '⿰又隹', 'khó', 'Tay (又) bắt chim (隹) → việc rất khó.', '["谁","准","推"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('太', 'tài', '大', 4, '⿱大丶', 'quá / lắm', 'Chữ Đại (大) thêm một chấm ở dưới → quá mức.', '["大","犬","天"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('写', 'xiě', '冖', 5, '⿱冖与', 'viết', 'Dưới mái che (冖) cầm bút viết chữ (与).', '["与","军"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('读', 'dú', '讠', 10, '⿰讠卖', 'đọc', 'Bộ Ngôn (讠 - lời nói) + 卖 (mài) → đọc thành tiếng.', '["卖","买","续"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('朋', 'péng', '月', 8, '⿰月月', 'bạn bè (trong 朋友)', 'Hai chữ Nguyệt (月) đứng song song như đôi bạn thân.', '["明","服"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),
    ('友', 'yǒu', '又', 4, '⿸𠂇又', 'bạn hữu', 'Hai bàn tay nắm lấy nhau → tình bạn.', '["发","反","左"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4)),

    -- Lesson 5 (10 chars)
    ('有', 'yǒu', '月', 6, '⿸𠂇月', 'có', 'Bàn tay nắm miếng thịt (月) → sở hữu, có.', '["友","在","存"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('和', 'hé', '口', 8, '⿰禾口', 'và / cùng', 'Cây lúa (禾) + cái miệng (口) → có cơm ăn nên hòa thuận, dùng nối danh từ "và".', '["知","秋"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('都', 'dōu', '阝', 10, '⿰者阝', 'đều (phó từ)', 'Chữ Giả (者) + bộ Ấp (阝) → tập hợp tất cả mọi người/vật lại.', '["者","那","部"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('爸', 'bà', '父', 8, '⿱父巴', 'bố / cha', 'Trên là bộ Phụ (父 - người cha), dưới là 巴 gợi âm ba.', '["把","吧","色"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('妈', 'mā', '女', 6, '⿰女马', 'mẹ / má', 'Bộ Nữ (女 - phụ nữ) + 马 (mượn âm ma) → người mẹ.', '["吗","好","姐"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('哥', 'gē', '口', 10, '⿱可可', 'anh trai', 'Hai chữ 可 chồng lên nhau → người anh lớn gánh vác hai phần.', '["可","河","歌"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('妹', 'mèi', '女', 8, '⿰女未', 'em gái', 'Bộ Nữ (女) + 未 (vị - còn nhỏ) → người em gái.', '["味","姐","妈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('家', 'jiā', '宀', 10, '⿱宀豕', 'nhà / gia đình', 'Dưới mái nhà (宀) có nuôi heo (豕) → gia đình sung túc.', '["宝","客","室"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('爱', 'ài', '爫', 10, '⿳爫冖友', 'yêu / thích', 'Trên có tay che chở, dưới có bạn (友) → yêu thương.', '["受","友"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),
    ('这', 'zhè', '辶', 7, '⿺辶文', 'đây / này', 'Bộ Quai xước (辶 - bước đi) + Văn (文) → đi tới chỗ này.', '["进","远","还"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5)),

    -- Lesson 6 (12 chars)
    ('去', 'qù', '厶', 5, '⿱土厶', 'đi', 'Trên là Thổ (土), dưới là Khư (厶) → rời khỏi chỗ đang đứng để đi.', '["丢","云"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('在', 'zài', '土', 6, '⿸𠂇土', 'ở / đang', 'Chữ Thổ (土 - đất) bên dưới → đang ở một vị trí trên mặt đất.', '["再","有","左"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('呢', 'ne', '口', 8, '⿰口尼', 'thì sao? / nhé (cuối câu)', 'Bộ Khẩu (口 - hỏi lại) + 尼 → hỏi ngược lại ("Còn bạn thì sao?").', '["吧","吗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('吃', 'chī', '口', 6, '⿰口乞', 'ăn', 'Dùng miệng (口) để ăn.', '["喝","叫","气"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('喝', 'hē', '口', 12, '⿰口曷', 'uống', 'Dùng miệng (口) uống nước giải khát (phân biệt với 吃 và 渴).', '["渴","哪","吃"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('茶', 'chá', '艹', 9, '⿳艹人木', 'trà', 'Trên có bộ Thảo (艹 - lá cây), giữa là người (人), dưới là cây (木) → cây trà.', '["余","草"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('米', 'mǐ', '米', 6, '米', 'gạo', 'Hình hạt gạo vương quanh chữ Thập.', '["木","来","本"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('饭', 'fàn', '饣', 7, '⿰饣反', 'cơm / bữa ăn', 'Bộ Thực (饣 - đồ ăn) + 反 → cơm ăn hằng ngày.', '["饮","板","版"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('书', 'shū', '乙', 4, '书', 'sách', 'Hình quyển sách mở gấp gọn có dấu trang ở giữa.', '["买","本"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('图', 'tú', '囗', 8, '⿴囗冬', 'bản đồ / tranh (trong 图书馆)', 'Khung vuông (囗) bao quanh 冬 → bản đồ, sách tranh.', '["国","园","因"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('馆', 'guǎn', '饣', 11, '⿰饣官', 'quán / nhà (thư viện)', 'Bộ Thực (饣) + 官 → tòa nhà công cộng (thư viện, nhà hàng).', '["饭","官","管"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6)),
    ('们', 'men', '亻', 5, '⿰亻门', 'các / chúng (số nhiều)', 'Bộ Nhân đứng (亻) + 门 → chỉ số nhiều cho người (我们, 你们).', '["门","问","间"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6))
ON CONFLICT (char_value) DO UPDATE SET
    pinyin_default = EXCLUDED.pinyin_default,
    radical = EXCLUDED.radical,
    stroke_count = EXCLUDED.stroke_count,
    decomposition = EXCLUDED.decomposition,
    meaning_vi = EXCLUDED.meaning_vi,
    mnemonic_vi = EXCLUDED.mnemonic_vi,
    confusable_chars = EXCLUDED.confusable_chars,
    first_lesson_id = EXCLUDED.first_lesson_id;

-- Insert balanced Vocabularies (8 -> 8 -> 9 -> 9 -> 10 -> 10) with strict 1..N example sentences
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 1 (8)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '我', 'wǒ', 'Đại từ', 'tôi, mình', '我很好！', 'Wǒ hěn hǎo!', 'Tôi rất khỏe!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '你', 'nǐ', 'Đại từ', 'bạn, anh, chị', '你好！', 'Nǐ hǎo!', 'Xin chào!', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '好', 'hǎo', 'Tính từ', 'tốt, khỏe', '你好吗？', 'Nǐ hǎo ma?', 'Bạn khỏe không?', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '吗', 'ma', 'Trợ từ', 'không? (đặt cuối câu hỏi)', '你忙吗？', 'Nǐ máng ma?', 'Bạn bận không?', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '很', 'hěn', 'Phó từ', 'rất', '我很忙。', 'Wǒ hěn máng.', 'Tôi rất bận.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '不', 'bù', 'Phó từ', 'không', '我不忙。', 'Wǒ bù máng.', 'Tôi không bận.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '忙', 'máng', 'Tính từ', 'bận', '我很好，不忙。', 'Wǒ hěn hǎo, bù máng.', 'Tôi rất khỏe, không bận.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1), '谢谢', 'xièxie', 'Động từ', 'cảm ơn', '谢谢你！', 'Xièxie nǐ!', 'Cảm ơn bạn!', 8),

    -- Lesson 2 (8)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '请问', 'qǐngwèn', 'Động từ', 'xin hỏi', '请问，你忙吗？', 'Qǐngwèn, nǐ máng ma?', 'Xin hỏi, bạn có bận không?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '贵姓', 'guìxìng', 'Động từ', 'quý danh (họ lịch sự)', '请问，你贵姓？', 'Qǐngwèn, nǐ guìxìng?', 'Xin hỏi quý danh của bạn là gì?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '姓', 'xìng', 'Động từ', 'họ (tên họ)', '你姓什么？', 'Nǐ xìng shénme?', 'Bạn họ gì?', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '叫', 'jiào', 'Động từ', 'tên là, gọi là', '你叫什么？', 'Nǐ jiào shénme?', 'Bạn tên là gì?', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '什么', 'shénme', 'Đại từ', 'gì, cái gì', '他叫什么名字？', 'Tā jiào shénme míngzi?', 'Anh ấy tên là gì?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '名字', 'míngzi', 'Danh từ', 'tên', '你叫什么名字？', 'Nǐ jiào shénme míngzi?', 'Bạn tên là gì?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '他', 'tā', 'Đại từ', 'anh ấy, ông ấy', '他很好，谢谢！', 'Tā hěn hǎo, xièxie!', 'Anh ấy rất khỏe, cảm ơn!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2), '再见', 'zàijiàn', 'Động từ', 'tạm biệt', '谢谢你，再见！', 'Xièxie nǐ, zàijiàn!', 'Cảm ơn bạn, tạm biệt!', 8),

    -- Lesson 3 (9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '是', 'shì', 'Động từ', 'là', '我是学生。', 'Wǒ shì xuésheng.', 'Tôi là học sinh.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '哪', 'nǎ', 'Đại từ', 'nào', '你是哪国人？', 'Nǐ shì nǎ guó rén?', 'Bạn là người nước nào?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '国', 'guó', 'Danh từ', 'nước, quốc gia', '他是哪国人？', 'Tā shì nǎ guó rén?', 'Anh ấy là người nước nào?', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '人', 'rén', 'Danh từ', 'người', '我是越南人。', 'Wǒ shì Yuènán rén.', 'Tôi là người Việt Nam.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '中国', 'Zhōngguó', 'Danh từ', 'Trung Quốc', '他是中国人。', 'Tā shì Zhōngguó rén.', 'Anh ấy là người Trung Quốc.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '越南', 'Yuènán', 'Danh từ', 'Việt Nam', '你是越南人吗？', 'Nǐ shì Yuènán rén ma?', 'Bạn là người Việt Nam phải không?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '老师', 'lǎoshī', 'Danh từ', 'giáo viên, thầy/cô giáo', '他是老师，不是学生。', 'Tā shì lǎoshī, bú shì xuésheng.', 'Anh ấy là giáo viên, không phải học sinh.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '学生', 'xuésheng', 'Danh từ', 'học sinh, sinh viên', '我是学生，他也是学生。', 'Wǒ shì xuésheng, tā yě shì xuésheng.', 'Tôi là học sinh, anh ấy cũng là học sinh.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3), '也', 'yě', 'Phó từ', 'cũng', '我也是越南人。', 'Wǒ yě shì Yuènán rén.', 'Tôi cũng là người Việt Nam.', 9),

    -- Lesson 4 (9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '的', 'de', 'Trợ từ', 'của', '他是我的汉语老师。', 'Tā shì wǒ de Hànyǔ lǎoshī.', 'Anh ấy là thầy giáo tiếng Hán của tôi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '学习', 'xuéxí', 'Động từ', 'học, học tập', '我学习汉语。', 'Wǒ xuéxí Hànyǔ.', 'Tôi học tiếng Hán.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '汉语', 'Hànyǔ', 'Danh từ', 'tiếng Hán / tiếng Trung', '汉语不太难。', 'Hànyǔ bú tài nán.', 'Tiếng Hán không khó lắm.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '汉字', 'Hànzì', 'Danh từ', 'chữ Hán', '汉字难吗？', 'Hànzì nán ma?', 'Chữ Hán khó không?', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '难', 'nán', 'Tính từ', 'khó', '读汉字不太难。', 'Dú Hànzì bú tài nán.', 'Đọc chữ Hán không khó lắm.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '太', 'tài', 'Phó từ', 'quá, lắm', '写汉字不太难。', 'Xiě Hànzì bú tài nán.', 'Viết chữ Hán không khó lắm.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '写', 'xiě', 'Động từ', 'viết', '我写汉字，他读汉字。', 'Wǒ xiě Hànzì, tā dú Hànzì.', 'Tôi viết chữ Hán, anh ấy đọc chữ Hán.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '读', 'dú', 'Động từ', 'đọc', '我读汉语，不写汉字。', 'Wǒ dú Hànyǔ, bù xiě Hànzì.', 'Tôi đọc tiếng Hán, không viết chữ Hán.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4), '朋友', 'péngyou', 'Danh từ', 'bạn bè', '他是我的好朋友。', 'Tā shì wǒ de hǎo péngyou.', 'Anh ấy là bạn tốt của tôi.', 9),

    -- Lesson 5 (10)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '有', 'yǒu', 'Động từ', 'có', '我有好朋友。', 'Wǒ yǒu hǎo péngyou.', 'Tôi có bạn tốt.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '和', 'hé', 'Liên từ', 'và', '我有爸爸和妈妈。', 'Wǒ yǒu bàba hé māma.', 'Tôi có bố và mẹ.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '都', 'dōu', 'Phó từ', 'đều', '爸爸和妈妈都很忙。', 'Bàba hé māma dōu hěn máng.', 'Bố và mẹ đều rất bận.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '爸爸', 'bàba', 'Danh từ', 'bố, cha', '我爱我的爸爸。', 'Wǒ ài wǒ de bàba.', 'Tôi yêu bố của tôi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '妈妈', 'māma', 'Danh từ', 'mẹ', '妈妈也是老师。', 'Māma yě shì lǎoshī.', 'Mẹ cũng là giáo viên.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '哥哥', 'gēge', 'Danh từ', 'anh trai', '我的哥哥学习汉语。', 'Wǒ de gēge xuéxí Hànyǔ.', 'Anh trai của tôi học tiếng Hán.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '妹妹', 'mèimei', 'Danh từ', 'em gái', '妹妹也是好学生。', 'Mèimei yě shì hǎo xuésheng.', 'Em gái cũng là học sinh ngoan.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '家', 'jiā', 'Danh từ', 'nhà, gia đình', '我爱我的家。', 'Wǒ ài wǒ de jiā.', 'Tôi yêu gia đình của tôi.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '爱', 'ài', 'Động từ', 'yêu, thích', '爸爸妈妈都爱我。', 'Bàba māma dōu ài wǒ.', 'Bố mẹ đều yêu tôi.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5), '这', 'zhè', 'Đại từ', 'đây, này', '这是我的哥哥。', 'Zhè shì wǒ de gēge.', 'Đây là anh trai của tôi.', 10),

    -- Lesson 6 (10)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '去', 'qù', 'Động từ', 'đi', '我去图书馆。', 'Wǒ qù túshūguǎn.', 'Tôi đi thư viện.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '在', 'zài', 'Động từ / Giới từ', 'ở, tại', '我在图书馆学习。', 'Wǒ zài túshūguǎn xuéxí.', 'Tôi học ở thư viện.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '呢', 'ne', 'Trợ từ', 'thì sao? (hỏi lại)', '我在家读汉语，你呢？', 'Wǒ zài jiā dú Hànyǔ, nǐ ne?', 'Tôi đọc tiếng Hán ở nhà, còn bạn thì sao?', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '吃', 'chī', 'Động từ', 'ăn', '你在家吃米饭吗？', 'Nǐ zài jiā chī mǐfàn ma?', 'Bạn ăn cơm ở nhà không?', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '喝', 'hē', 'Động từ', 'uống', '爸爸爱喝茶。', 'Bàba ài hē chá.', 'Bố thích uống trà.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '茶', 'chá', 'Danh từ', 'trà', '老师和爸爸都喝茶。', 'Lǎoshī hé bàba dōu hē chá.', 'Thầy giáo và bố đều uống trà.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '米饭', 'mǐfàn', 'Danh từ', 'cơm', '哥哥和妹妹都吃米饭。', 'Gēge hé mèimei dōu chī mǐfàn.', 'Anh trai và em gái đều ăn cơm.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '书', 'shū', 'Danh từ', 'sách', '这是我的汉语书。', 'Zhè shì wǒ de Hànyǔ shū.', 'Đây là sách tiếng Hán của tôi.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '图书馆', 'túshūguǎn', 'Danh từ', 'thư viện', '我们都在图书馆读书。', 'Wǒmen dōu zài túshūguǎn dúshū.', 'Chúng tôi đều đọc sách ở thư viện.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6), '们', 'men', 'Hậu tố', 'các / chúng (số nhiều)', '我们都是好朋友。', 'Wǒmen dōu shì hǎo péngyou.', 'Chúng tôi đều là bạn tốt.', 10);

-- Rebuild vocab_hanzi_map cleanly for HANYU_1A Lessons 1-6
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6;

-- Grammar points for ALL 6 lessons (2 per lesson)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'Câu vị ngữ tính từ với 很 (rất)', 'Chủ ngữ + 很 + Tính từ',
     'Trong tiếng Trung, khi miêu tả tính chất (好, 忙) ở câu khẳng định thường thêm phó từ 很 trước tính từ.',
     '[{"zh":"我很好！","pinyin":"Wǒ hěn hǎo!","vi":"Tôi rất khỏe!"},{"zh":"我很忙。","pinyin":"Wǒ hěn máng.","vi":"Tôi rất bận."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'Câu hỏi Có/Không với 吗 & Phủ định với 不', 'Câu trần thuật + 吗？ / Chủ ngữ + 不 + Tính từ',
     'Thêm 吗 vào cuối câu khẳng định để tạo thành câu hỏi. Đặt 不 trước tính từ/động từ để phủ định.',
     '[{"zh":"你好吗？","pinyin":"Nǐ hǎo ma?","vi":"Bạn khỏe không?"},{"zh":"我不忙。","pinyin":"Wǒ bù máng.","vi":"Tôi không bận."}]'::jsonb, 2),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'Mở đầu câu hỏi lịch sự với 请问', '请问，+ Câu hỏi？',
     'Đặt 请问 (xin hỏi) ở đầu câu để hỏi thăm người khác một cách lịch sự, tự nhiên.',
     '[{"zh":"请问，你贵姓？","pinyin":"Qǐngwèn, nǐ guìxìng?","vi":"Xin hỏi quý danh của bạn là gì?"},{"zh":"请问，你忙吗？","pinyin":"Qǐngwèn, nǐ máng ma?","vi":"Xin hỏi bạn có bận không?"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'Câu hỏi với đại từ nghi vấn 什么', 'Chủ ngữ + Động từ + 什么 (+ Danh từ)？',
     'Đại từ nghi vấn 什么 đứng đúng vị trí thông tin cần hỏi và KHÔNG dùng thêm trợ từ 吗 ở cuối câu.',
     '[{"zh":"你叫什么名字？","pinyin":"Nǐ jiào shénme míngzi?","vi":"Bạn tên là gì?"},{"zh":"你姓什么？","pinyin":"Nǐ xìng shénme?","vi":"Bạn họ gì?"}]'::jsonb, 2),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'Câu chữ 是 (là) & Phủ định 不是', 'A + 是 / 不是 + B',
     'Dùng 是 để giới thiệu quốc tịch, nghề nghiệp hoặc danh tính. Phủ định là 不是 (lưu ý biến điệu bú shì).',
     '[{"zh":"我是越南人。","pinyin":"Wǒ shì Yuènán rén.","vi":"Tôi là người Việt Nam."},{"zh":"他不是学生，他是老师。","pinyin":"Tā bú shì xuésheng, tā shì lǎoshī.","vi":"Anh ấy không phải học sinh, anh ấy là giáo viên."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'Phó từ 也 (cũng) & Câu hỏi với 哪', 'Chủ ngữ + 也 + Động từ... / 哪 + Quốc gia/Danh từ',
     'Phó từ 也 luôn đứng TRƯỚC động từ (khác tiếng Việt đôi khi đảo vị trí). Dùng 哪 để hỏi "nào".',
     '[{"zh":"你是哪国人？","pinyin":"Nǐ shì nǎ guó rén?","vi":"Bạn là người nước nào?"},{"zh":"我也是学生。","pinyin":"Wǒ yě shì xuésheng.","vi":"Tôi cũng là học sinh."}]'::jsonb, 2),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'Trợ từ kết cấu 的 (của)', 'Định ngữ + 的 + Danh từ trung tâm',
     'Thành phần bổ nghĩa (định ngữ) luôn đứng TRƯỚC 的 và danh từ trung tâm (ngược với tiếng Việt).',
     '[{"zh":"我的汉语老师","pinyin":"wǒ de Hànyǔ lǎoshī","vi":"giáo viên tiếng Hán của tôi"},{"zh":"我的好朋友","pinyin":"wǒ de hǎo péngyou","vi":"bạn tốt của tôi"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'Mức độ nhẹ nhàng với 不太 (không ... lắm)', 'Chủ ngữ + 不太 + Tính từ',
     'Dùng 不太 trước tính từ (ví dụ 不太难, 不太忙) để diễn đạt nhẹ nhàng, tự nhiên hơn phủ định hoàn toàn.',
     '[{"zh":"汉语不太难。","pinyin":"Hànyǔ bú tài nán.","vi":"Tiếng Hán không khó lắm."},{"zh":"写汉字不太难。","pinyin":"Xiě Hànzì bú tài nán.","vi":"Viết chữ Hán không khó lắm."}]'::jsonb, 2),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'Từ nối danh từ 和 (và) & Phó từ 都 (đều)', 'A + 和 + B + 都 + Động từ / Tính từ',
     '和 chỉ dùng để nối danh từ/đại từ (không nối hai vế câu). Phó từ 都 luôn đứng TRƯỚC động từ/tính từ và sau chủ ngữ số nhiều.',
     '[{"zh":"爸爸和妈妈都很忙。","pinyin":"Bàba hé māma dōu hěn máng.","vi":"Bố và mẹ đều rất bận."},{"zh":"哥哥和妹妹都学习汉语。","pinyin":"Gēge hé mèimei dōu xuéxí Hànyǔ.","vi":"Anh trai và em gái đều học tiếng Hán."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'Động từ 有 (có) & Đại từ chỉ thị 这 (đây)', 'Chủ ngữ + 有 + Tân ngữ / 这是 + ...',
     'Dùng 有 để nói sở hữu hoặc thành viên gia đình; dùng 这是 để giới thiệu người hoặc vật gần mình.',
     '[{"zh":"我有哥哥和妹妹。","pinyin":"Wǒ yǒu gēge hé mèimei.","vi":"Tôi có anh trai và em gái."},{"zh":"这是我的家。","pinyin":"Zhè shì wǒ de jiā.","vi":"Đây là nhà của tôi."}]'::jsonb, 2),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'Giới từ 在 (làm gì ở đâu)', 'Chủ ngữ + 在 + Địa điểm + Động từ (+ Tân ngữ)',
     'KHÁC với tiếng Việt ("học ở thư viện"), trong tiếng Trung cụm "在 + Địa điểm" phải đặt TRƯỚC động từ.',
     '[{"zh":"我在图书馆学习汉语。","pinyin":"Wǒ zài túshūguǎn xuéxí Hànyǔ.","vi":"Tôi học tiếng Hán ở thư viện."},{"zh":"哥哥在家吃米饭。","pinyin":"Gēge zài jiā chī mǐfàn.","vi":"Anh trai ăn cơm ở nhà."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'Số nhiều với 们 & Câu hỏi rút gọn với 呢', '我们 / 你们 / 他们 · Chủ ngữ + 呢？',
     'Thêm 们 sau đại từ nhân xưng để thành số nhiều. Dùng 呢 cuối câu ngắn để hỏi ngược lại ("Còn bạn thì sao?").',
     '[{"zh":"我们都去图书馆。","pinyin":"Wǒmen dōu qù túshūguǎn.","vi":"Chúng tôi đều đi thư viện."},{"zh":"我喝茶，你呢？","pinyin":"Wǒ hē chá, nǐ ne?","vi":"Tôi uống trà, còn bạn thì sao?"}]'::jsonb, 2);

-- Seed Exercises (REORDER, CLOZE, TRANSLATION, SENTENCE_WRITE, ESSAY) for ALL 6 lessons
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- Lesson 1 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi thăm sức khỏe","tokens":["吗","好","你"],"pinyin":"Nǐ hǎo ma?","meaningVi":"Bạn khỏe không?"}'::jsonb, '["你好吗"]'::jsonb, '[]'::jsonb, 1, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi rất khỏe, không bận.","tokens":["不","很","我","忙","好"],"pinyin":"Wǒ hěn hǎo, bù máng.","meaningVi":"Tôi rất khỏe, không bận."}'::jsonb, '["我很好不忙","我不忙很好"]'::jsonb, '[]'::jsonb, 1, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"我____忙，谢谢你！","options":["不","吗","你","好"],"pinyin":"Wǒ bù máng, xièxie nǐ!","meaningVi":"Tôi không bận, cảm ơn bạn!"}'::jsonb, '["不","很"]'::jsonb, '[]'::jsonb, 1, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'TRANSLATION', 1, '{"meaningVi":"Bạn bận không? Tôi không bận.","pinyin":"Nǐ máng ma? Wǒ bù máng."}'::jsonb, '["你忙吗我不忙"]'::jsonb, '[]'::jsonb, 1, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你好吗？","pinyin":"Nǐ hǎo ma?","meaningVi":"Bạn khỏe không?","highlightVocab":["你","好","吗"]}'::jsonb, '["你好吗"]'::jsonb, '[]'::jsonb, 1, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我很好，谢谢你！","pinyin":"Wǒ hěn hǎo, xièxie nǐ!","meaningVi":"Tôi rất khỏe, cảm ơn bạn!","highlightVocab":["我","很","好","谢谢"]}'::jsonb, '["我很好谢谢你"]'::jsonb, '[]'::jsonb, 1, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'ESSAY', 1, '{"topicVi":"Viết một đoạn hội thoại ngắn (2–3 câu) chào hỏi, hỏi thăm có bận không và cảm ơn bằng từ vựng Bài 1.","requiredWords":["你好","吗","很","不","忙","谢谢"],"grammarHints":["Chủ ngữ + 很 + Tính từ","Câu hỏi Có/Không với 吗"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 1, 7),

    -- Lesson 2 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi họ lịch sự","tokens":["贵姓","你","请问"],"pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi quý danh của bạn là gì?"}'::jsonb, '["请问你贵姓"]'::jsonb, '[]'::jsonb, 2, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi tên","tokens":["名字","叫","什么","他"],"pinyin":"Tā jiào shénme míngzi?","meaningVi":"Anh ấy tên là gì?"}'::jsonb, '["他叫什么名字"]'::jsonb, '[]'::jsonb, 2, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"请问，你____什么名字？","options":["叫","贵姓","吗","再见"],"pinyin":"Qǐngwèn, nǐ jiào shénme míngzi?","meaningVi":"Xin hỏi bạn tên là gì?"}'::jsonb, '["叫"]'::jsonb, '[]'::jsonb, 2, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'TRANSLATION', 1, '{"meaningVi":"Xin hỏi bạn họ gì?","pinyin":"Qǐngwèn, nǐ xìng shénme?"}'::jsonb, '["请问你姓什么","请问你贵姓"]'::jsonb, '[]'::jsonb, 2, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"请问，你贵姓？","pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi quý danh của bạn là gì?","highlightVocab":["请问","贵姓"]}'::jsonb, '["请问你贵姓"]'::jsonb, '[]'::jsonb, 2, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你叫什么名字？","pinyin":"Nǐ jiào shénme míngzi?","meaningVi":"Bạn tên là gì?","highlightVocab":["叫","什么","名字"]}'::jsonb, '["你叫什么名字"]'::jsonb, '[]'::jsonb, 2, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'ESSAY', 1, '{"topicVi":"Viết 3 câu hỏi thăm lịch sự tên họ của bạn và người thứ ba (他), kèm lời tạm biệt.","requiredWords":["请问","贵姓","叫","什么","名字","再见"],"grammarHints":["Mở đầu lịch sự với 请问","Câu hỏi với 什么 (không dùng 吗)"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 2, 7),

    -- Lesson 3 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi quốc tịch","tokens":["人","哪","是","国","你"],"pinyin":"Nǐ shì nǎ guó rén?","meaningVi":"Bạn là người nước nào?"}'::jsonb, '["你是哪国人"]'::jsonb, '[]'::jsonb, 3, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi cũng là học sinh Việt Nam.","tokens":["学生","越南","也","是","我"],"pinyin":"Wǒ yě shì Yuènán xuésheng.","meaningVi":"Tôi cũng là học sinh Việt Nam."}'::jsonb, '["我也是越南学生"]'::jsonb, '[]'::jsonb, 3, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"他是中国人，我____是中国人。","options":["也","哪","吗","什么"],"pinyin":"Tā shì Zhōngguó rén, wǒ yě shì Zhōngguó rén.","meaningVi":"Anh ấy là người Trung Quốc, tôi cũng là người Trung Quốc."}'::jsonb, '["也"]'::jsonb, '[]'::jsonb, 3, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'TRANSLATION', 1, '{"meaningVi":"Tôi là người Việt Nam, tôi là học sinh.","pinyin":"Wǒ shì Yuènán rén, wǒ shì xuésheng."}'::jsonb, '["我是越南人我是学生"]'::jsonb, '[]'::jsonb, 3, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你是哪国人？","pinyin":"Nǐ shì nǎ guó rén?","meaningVi":"Bạn là người nước nào?","highlightVocab":["是","哪","国","人"]}'::jsonb, '["你是哪国人"]'::jsonb, '[]'::jsonb, 3, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我是越南学生。","pinyin":"Wǒ shì Yuènán xuésheng.","meaningVi":"Tôi là học sinh Việt Nam.","highlightVocab":["越南","学生"]}'::jsonb, '["我是越南学生"]'::jsonb, '[]'::jsonb, 3, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'ESSAY', 2, '{"topicVi":"Viết đoạn văn ngắn giới thiệu quốc tịch, nghề nghiệp của bạn và một người khác (giáo viên hoặc học sinh).","requiredWords":["是","越南","中国","老师","学生","也"],"grammarHints":["A + 是 / 不是 + B","Phó từ 也 đứng trước động từ 是"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 3, 7),

    -- Lesson 4 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Thầy giáo tiếng Hán của tôi rất tốt.","tokens":["老师","好","我","汉语","很","的"],"pinyin":"Wǒ de Hànyǔ lǎoshī hěn hǎo.","meaningVi":"Thầy giáo tiếng Hán của tôi rất tốt."}'::jsonb, '["我的汉语老师很好","我汉语老师很好"]'::jsonb, '[]'::jsonb, 4, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Viết chữ Hán không khó lắm.","tokens":["难","太","写","汉字","不"],"pinyin":"Xiě Hànzì bú tài nán.","meaningVi":"Viết chữ Hán không khó lắm."}'::jsonb, '["写汉字不太难"]'::jsonb, '[]'::jsonb, 4, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"他是我____好朋友。","options":["的","也","吗","不"],"pinyin":"Tā shì wǒ de hǎo péngyou.","meaningVi":"Anh ấy là bạn tốt của tôi."}'::jsonb, '["的"]'::jsonb, '[]'::jsonb, 4, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'TRANSLATION', 1, '{"meaningVi":"Tôi học tiếng Hán, tôi viết chữ Hán.","pinyin":"Wǒ xuéxí Hànyǔ, wǒ xiě Hànzì."}'::jsonb, '["我学习汉语我写汉字","我学习汉语写汉字"]'::jsonb, '[]'::jsonb, 4, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我学习汉语。","pinyin":"Wǒ xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán.","highlightVocab":["学习","汉语"]}'::jsonb, '["我学习汉语"]'::jsonb, '[]'::jsonb, 4, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"写汉字不太难。","pinyin":"Xiě Hànzì bú tài nán.","meaningVi":"Viết chữ Hán không khó lắm.","highlightVocab":["写","汉字","太","难"]}'::jsonb, '["写汉字不太难"]'::jsonb, '[]'::jsonb, 4, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'ESSAY', 2, '{"topicVi":"Kể ngắn (3–4 câu) về việc học tiếng Hán, cảm nhận về đọc/viết chữ Hán và thầy giáo hoặc bạn của bạn.","requiredWords":["的","学习","汉语","汉字","写","读","朋友"],"grammarHints":["Định ngữ + 的 + Danh từ","不太 + Tính từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 4, 7),

    -- Lesson 5 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bố và mẹ đều rất bận.","tokens":["忙","都","妈妈","和","很","爸爸"],"pinyin":"Bàba hé māma dōu hěn máng.","meaningVi":"Bố và mẹ đều rất bận."}'::jsonb, '["爸爸和妈妈都很忙","妈妈和爸爸都很忙"]'::jsonb, '[]'::jsonb, 5, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đây là anh trai và em gái của tôi.","tokens":["妹妹","哥哥","的","是","这","和","我"],"pinyin":"Zhè shì wǒ de gēge hé mèimei.","meaningVi":"Đây là anh trai và em gái của tôi."}'::jsonb, '["这是我的哥哥和妹妹","这是我哥哥和妹妹","这是我的妹妹和哥哥"]'::jsonb, '[]'::jsonb, 5, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"哥哥和妹妹____学习汉语。","options":["都","和","有","这"],"pinyin":"Gēge hé mèimei dōu xuéxí Hànyǔ.","meaningVi":"Anh trai và em gái đều học tiếng Hán."}'::jsonb, '["都"]'::jsonb, '[]'::jsonb, 5, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'TRANSLATION', 1, '{"meaningVi":"Tôi yêu gia đình của tôi.","pinyin":"Wǒ ài wǒ de jiā."}'::jsonb, '["我爱我的家","我爱我家"]'::jsonb, '[]'::jsonb, 5, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我爱我的家。","pinyin":"Wǒ ài wǒ de jiā.","meaningVi":"Tôi yêu gia đình của tôi.","highlightVocab":["爱","的","家"]}'::jsonb, '["我爱我的家"]'::jsonb, '[]'::jsonb, 5, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"爸爸和妈妈都很忙。","pinyin":"Bàba hé māma dōu hěn máng.","meaningVi":"Bố và mẹ đều rất bận.","highlightVocab":["爸爸","和","妈妈","都"]}'::jsonb, '["爸爸和妈妈都很忙"]'::jsonb, '[]'::jsonb, 5, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'ESSAY', 2, '{"topicVi":"Giới thiệu gia đình của bạn (4–5 câu): nhà có những ai, nghề nghiệp hoặc việc học của anh/em, và tình cảm với gia đình.","requiredWords":["有","和","都","爸爸","妈妈","家","爱"],"grammarHints":["A 和 B + 都 + ...","Chủ ngữ + 有 + ..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 5, 7),

    -- Lesson 6 Exercises
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi học tiếng Hán ở thư viện.","tokens":["汉语","在","图书馆","我","学习"],"pinyin":"Wǒ zài túshūguǎn xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán ở thư viện."}'::jsonb, '["我在图书馆学习汉语"]'::jsonb, '[]'::jsonb, 6, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi đều thích uống trà.","tokens":["喝","都","我们","茶","爱"],"pinyin":"Wǒmen dōu ài hē chá.","meaningVi":"Chúng tôi đều thích uống trà."}'::jsonb, '["我们都爱喝茶"]'::jsonb, '[]'::jsonb, 6, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"我____家吃米饭，你呢？","options":["在","去","呢","们"],"pinyin":"Wǒ zài jiā chī mǐfàn, nǐ ne?","meaningVi":"Tôi ăn cơm ở nhà, còn bạn thì sao?"}'::jsonb, '["在"]'::jsonb, '[]'::jsonb, 6, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'TRANSLATION', 2, '{"meaningVi":"Chúng tôi đều đi thư viện đọc sách.","pinyin":"Wǒmen dōu qù túshūguǎn dúshū."}'::jsonb, '["我们都去图书馆读书"]'::jsonb, '[]'::jsonb, 6, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我去图书馆。","pinyin":"Wǒ qù túshūguǎn.","meaningVi":"Tôi đi thư viện.","highlightVocab":["去","图书馆"]}'::jsonb, '["我去图书馆"]'::jsonb, '[]'::jsonb, 6, 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我在图书馆学习汉语。","pinyin":"Wǒ zài túshūguǎn xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán ở thư viện.","highlightVocab":["在","图书馆","学习","汉语"]}'::jsonb, '["我在图书馆学习汉语"]'::jsonb, '[]'::jsonb, 6, 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'ESSAY', 2, '{"topicVi":"Viết đoạn văn (4–5 câu) kể về một ngày của bạn và bạn bè/gia đình: đi đâu, học gì ở đâu, ăn uống gì.","requiredWords":["我们","去","在","图书馆","书","吃","喝"],"grammarHints":["Chủ ngữ + 在 + Địa điểm + Động từ","我们 + 都 + ..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 6, 7);
