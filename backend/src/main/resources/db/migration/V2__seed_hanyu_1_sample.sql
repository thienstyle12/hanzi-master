-- Seed sample curriculum following Giao trinh Han ngu 3.0 (Hanyu Jiaocheng - Quyen 1, Bai 1-6)
-- All example sentences and mnemonics are original Vietnamese learning content.

INSERT INTO courses (code, title, description, order_index)
VALUES (
    'HANYU_1A',
    'Giáo trình Hán ngữ 3.0 – Quyển 1 (Thượng)',
    'Lộ trình 15 bài đầu tiên: 5 bài ngữ âm nền tảng và 10 bài giao tiếp sơ cấp, tập trung nhận diện mặt chữ Hán và bộ thủ.',
    1
);

INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 1, 1, '你好 (Xin chào)', 'PHONETICS', 'Làm quen thanh mẫu, vận mẫu cơ bản, thanh điệu và 5 chữ Hán đầu tiên.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 2, 2, '汉语不太难 (Tiếng Hán không khó lắm)', 'PHONETICS', 'Luyện thanh nhẹ, ghép âm và các chữ Hán mô tả tính chất cơ bản.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 3, 3, '谢谢你 (Cảm ơn bạn)', 'PHONETICS', 'Nhóm âm mặt lưỡi j, q, x và các chữ giao tiếp lịch sự hằng ngày.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 4, 4, '你去哪儿 (Bạn đi đâu đấy)', 'PHONETICS', 'Nhóm âm uốn lưỡi zh, ch, sh, r và chữ chỉ hướng, đại từ nhân xưng.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 5, 5, '这是王老师 (Đây là thầy Vương)', 'PHONETICS', 'Tổng kết ngữ âm, giới thiệu người khác và các chữ xưng hô.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 6, 6, '我学习汉语 (Tôi học tiếng Hán)', 'STANDARD', 'Bài học chuẩn đầu tiên: tự giới thiệu tên, quốc tịch và việc học tiếng Hán.');

-- Hanzi characters introduced across Lessons 1-6 (34 core characters)
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    ('你', 'nǐ', '亻', 7, '⿰亻尔', 'bạn / anh / chị', 'Bộ Nhân đứng (亻) bên trái chỉ người đối diện với mình.', '["您","称"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('好', 'hǎo', '女', 6, '⿰女子', 'tốt / khỏe', 'Bên trái là phụ nữ (女), bên phải là con nhỏ (子) → mẹ con sum vầy là điều tốt đẹp.', '["如","妈"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('一', 'yī', '一', 1, '一', 'một', 'Một nét ngang duy nhất tượng trưng cho số 1.', '["二","十"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('五', 'wǔ', '二', 4, '⿱一⿱丨𠃍', 'năm (số 5)', 'Gồm 4 nét đan chéo gọn trong khung hình vuông.', '["正","丑"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('八', 'bā', '八', 2, '⿰丿丶', 'tám (số 8)', 'Hai nét tách ra hai bên như chia đôi (nghĩa gốc là phân chia).', '["入","人"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('大', 'dà', '大', 3, '⿱一人', 'to / lớn', 'Hình người (人) dang rộng hai tay biểu thị kích thước to lớn.', '["太","天","犬"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('不', 'bù', '一', 4, '⿱一不', 'không', 'Nét ngang ở trên chắn lại, mang ý nghĩa phủ định.', '["下","木"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('口', 'kǒu', '口', 3, '口', 'miệng', 'Hình vuông giống cái miệng đang mở.', '["日","田"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('白', 'bái', '白', 5, '⿱丿日', 'trắng', 'Chữ Nhật (日) có thêm nét phẩy ở trên đầu như tia nắng trắng.', '["百","自","日"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('女', 'nǚ', '女', 3, '女', 'nữ / phụ nữ', 'Dáng người phụ nữ ngồi khoanh tay duyên dáng.', '["好","母"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('马', 'mǎ', '马', 3, '马', 'ngựa', 'Dáng con ngựa đang phi với lưng và đuôi uốn cong.', '["鸟","乌","吗"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),

    ('吗', 'ma', '口', 6, '⿰口马', 'không? (trợ từ nghi vấn)', 'Miệng (口) hỏi + chữ mượn âm 马 (mǎ) → tạo thành từ hỏi cuối câu.', '["妈","马","骂"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('很', 'hěn', '彳', 9, '⿰彳艮', 'rất', 'Bộ Sách (彳 - bước đi) kết hợp với 艮 (cấn).', '["跟","银","根"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('忙', 'máng', '忄', 6, '⿰忄亡', 'bận rộn', 'Tâm đứng (忄 - lòng) + Vong (亡 - mất) → bận quá đến mức đánh mất cả tâm trí.', '["忘","盲","茫"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('太', 'tài', '大', 4, '⿱大丶', 'quá / lắm', 'Chữ Đại (大) thêm một chấm ở dưới → vượt quá mức lớn.', '["大","犬","天"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('难', 'nán', '又', 10, '⿰又隹', 'khó', 'Bên trái là tay (又), bên phải là chim (隹) → bắt chim bằng tay rất khó.', '["谁","准","推"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('汉', 'hàn', '氵', 5, '⿰氵又', 'Hán (tiếng Hán, sông Hán)', 'Ba chấm thủy (氵) + 又 → vốn chỉ dòng sông Hán Thủy.', '["叹","仅","汗"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('语', 'yǔ', '讠', 9, '⿰讠吾', 'ngôn ngữ / tiếng', 'Bộ Ngôn (讠 - lời nói) + 吾 (âm ngô) → lời nói thành ngôn ngữ.', '["话","说","请"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),

    ('谢', 'xiè', '讠', 12, '⿰讠射', 'cảm ơn', 'Bộ Ngôn (讠 - lời nói) + 射 (bắn/thân) → nói lời cảm tạ.', '["射","语"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 3 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('见', 'jiàn', '见', 4, '见', 'gặp / thấy', 'Hình con mắt ở trên đôi chân → đi đến để nhìn thấy, gặp gỡ.', '["贝","风"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 3 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('再', 'zài', '冂', 6, '⿱一冉', 'lại / hẹn lại', 'Dùng trong 再见 (tạm biệt = hẹn gặp lại).', '["在","存"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 3 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),

    ('我', 'wǒ', '戈', 7, '⿰扌戈', 'tôi / mình', 'Tay cầm vũ khí bảo vệ bản thân → tôi.', '["找","钱"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 4 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('去', 'qù', '厶', 5, '⿱土厶', 'đi', 'Trên là Thổ (土), dưới là Khư (厶) → rời khỏi nơi đang đứng để đi.', '["丢","云"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 4 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('哪', 'nǎ', '口', 9, '⿰口那', 'nào / đâu', 'Bộ Khẩu (口 - hỏi) + 那 (kia) → hỏi chỗ nào, cái nào.', '["那","喝"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 4 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),

    ('这', 'zhè', '辶', 7, '⿺辶文', 'đây / này', 'Bộ Quai xước (辶 - bước đi) + Văn (文) → đi tới chỗ này.', '["进","远","还"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 5 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('是', 'shì', '日', 9, '⿱日疋', 'là / đúng', 'Trên là Nhật (日 - mặt trời sáng rõ), dưới là Chính → rõ ràng là đúng.', '["足","走"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 5 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('老', 'lǎo', '耂', 6, '⿱耂匕', 'già / thầy (kính trọng)', 'Người lớn tuổi chống gậy, ghép trong 老师 (thầy/cô giáo).', '["考","孝","者"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 5 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('师', 'shī', '巾', 6, '⿰刂币', 'thầy / sư phụ', 'Người truyền dạy kiến thức.', '["帅","归"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 5 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),

    ('请', 'qǐng', '讠', 10, '⿰讠青', 'xin / mời', 'Bộ Ngôn (讠 - lời nói) + 青 (thanh) → mở lời mời một cách lịch sự.', '["清","情","晴"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('问', 'wèn', '门', 6, '⿵门口', 'hỏi', 'Cái miệng (口) thò vào cánh cửa (门) để hỏi thăm.', '["间","闻","闷"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('贵', 'guì', '贝', 9, '⿱中一贝', 'quý / đắt', 'Dưới có bộ Bối (贝 - tiền/vỏ sò quý) → vật có giá trị cao, hoặc dùng hỏi họ một cách kính trọng.', '["费","遗"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('姓', 'xìng', '女', 8, '⿰女生', 'họ (tên họ)', 'Bộ Nữ (女) + Sinh (生) → thời cổ họ theo dòng mẹ sinh ra.', '["性","星"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('叫', 'jiào', '口', 5, '⿰口丩', 'gọi / tên là', 'Dùng miệng (口) để gọi lớn.', '["收","纠"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('什', 'shén', '亻', 4, '⿰亻十', 'cái gì (trong 什么)', 'Bộ Nhân đứng (亻) + số mười (十).', '["汁","叶"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('么', 'me', '丿', 3, '⿱丿厶', '(trợ từ trong 什么)', 'Chữ 3 nét đơn giản, luôn đi sau 什 tạo thành 什么.', '["公","去"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('名', 'míng', '口', 6, '⿱夕口', 'tên / danh tiếng', 'Trời tối (夕 - tịch) không thấy mặt nên phải dùng miệng (口) gọi tên nhau.', '["各","多"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('字', 'zì', '宀', 6, '⿱宀子', 'chữ / văn tự', 'Dưới mái nhà (宀) nuôi dạy đứa con (子) học chữ.', '["学","子"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('国', 'guó', '囗', 8, '⿴囗玉', 'nước / quốc gia', 'Trong biên giới (囗) có ngọc quý (玉) bảo vệ → đất nước.', '["园","图","因"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('人', 'rén', '人', 2, '人', 'người', 'Hai nét chống vào nhau như dáng người đang đứng bước đi.', '["入","八"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('学', 'xué', '子', 8, '⿱⺍子', 'học / học tập', 'Đứa trẻ (子) dưới mái nhà chăm chỉ học hành.', '["字","觉"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('习', 'xí', '乙', 3, '习', 'ôn tập / thực hành', 'Hình cánh chim non tập bay đi bay lại nhiều lần.', '["刀","刁"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A'))),
    ('的', 'de', '白', 8, '⿰白勺', 'của (trợ từ kết cấu)', 'Bộ Bạch (白) + Thược (勺) → trợ từ nối định ngữ và trung tâm ngữ.', '["地","得"]'::jsonb, (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')));

-- Vocabularies for Lesson 1, Lesson 2, and Lesson 6
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    ((SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '你', 'nǐ', 'Đại từ', 'bạn, anh, chị', '你好！', 'Nǐ hǎo!', 'Xin chào!', 1),
    ((SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '好', 'hǎo', 'Tính từ', 'tốt, khỏe', '你好！', 'Nǐ hǎo!', 'Xin chào!', 2),
    ((SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '大', 'dà', 'Tính từ', 'to, lớn', '不大', 'Bú dà', 'Không lớn', 3),
    ((SELECT id FROM lessons WHERE lesson_number = 1 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '不', 'bù', 'Phó từ', 'không', '不好', 'Bù hǎo', 'Không tốt', 4),

    ((SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '吗', 'ma', 'Trợ từ', 'không? (đặt cuối câu hỏi)', '你好吗？', 'Nǐ hǎo ma?', 'Bạn khỏe không?', 1),
    ((SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '很', 'hěn', 'Phó từ', 'rất', '很好。', 'Hěn hǎo.', 'Rất khỏe.', 2),
    ((SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '忙', 'máng', 'Tính từ', 'bận', '你忙吗？我很忙。', 'Nǐ máng ma? Wǒ hěn máng.', 'Bạn bận không? Tôi rất bận.', 3),
    ((SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '汉语', 'Hànyǔ', 'Danh từ', 'tiếng Hán / tiếng Trung', '汉语不太难。', 'Hànyǔ bú tài nán.', 'Tiếng Hán không khó lắm.', 4),
    ((SELECT id FROM lessons WHERE lesson_number = 2 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '难', 'nán', 'Tính từ', 'khó', '汉语难吗？不太难。', 'Hànyǔ nán ma? Bú tài nán.', 'Tiếng Hán khó không? Không khó lắm.', 5),

    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '请问', 'qǐngwèn', 'Động từ', 'xin hỏi', '请问，你贵姓？', 'Qǐngwèn, nǐ guìxìng?', 'Xin hỏi, quý danh của bạn là gì?', 1),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '贵姓', 'guìxìng', 'Động từ', 'quý danh (hỏi họ lịch sự)', '请问，你贵姓？', 'Qǐngwèn, nǐ guìxìng?', 'Xin hỏi bạn họ gì?', 2),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '姓', 'xìng', 'Động từ', 'họ (tên họ)', '我姓王。', 'Wǒ xìng Wáng.', 'Tôi họ Vương.', 3),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '叫', 'jiào', 'Động từ', 'tên là, gọi là', '你叫什么名字？', 'Nǐ jiào shénme míngzi?', 'Bạn tên là gì?', 4),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '什么', 'shénme', 'Đại từ', 'gì, cái gì', '你学习什么？', 'Nǐ xuéxí shénme?', 'Bạn học cái gì?', 5),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '名字', 'míngzi', 'Danh từ', 'tên', '我的名字叫小明。', 'Wǒ de míngzi jiào Xiǎomíng.', 'Tên của tôi là Tiểu Minh.', 6),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '哪', 'nǎ', 'Đại từ', 'nào', '你是哪国人？', 'Nǐ shì nǎ guó rén?', 'Bạn là người nước nào?', 7),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '国', 'guó', 'Danh từ', 'nước, quốc gia', '我是中国人。', 'Wǒ shì Zhōngguó rén.', 'Tôi là người Trung Quốc.', 8),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '学习', 'xuéxí', 'Động từ', 'học, học tập', '我学习汉语。', 'Wǒ xuéxí Hànyǔ.', 'Tôi học tiếng Hán.', 9),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '汉字', 'Hànzì', 'Danh từ', 'chữ Hán', '汉字难吗？', 'Hànzì nán ma?', 'Chữ Hán khó không?', 10),
    ((SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')), '的', 'de', 'Trợ từ', 'của', '我的汉语老师很好。', 'Wǒ de Hànyǔ lǎoshī hěn hǎo.', 'Thầy/cô giáo tiếng Hán của tôi rất tốt.', 11);

-- Map vocabularies to individual hanzi_characters
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch;

-- Grammar points for Lesson 6
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    (
        (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')),
        'Câu hỏi với đại từ nghi vấn (什么, 哪)',
        'Chủ ngữ + Động từ + 什么 / 哪 (+ Danh từ)?',
        'Trong tiếng Trung, đại từ nghi vấn (什么: cái gì, 哪: nào) đứng đúng tại vị trí của thành phần cần hỏi, KHÔNG đảo lên đầu câu như tiếng Anh và không dùng thêm trợ từ 吗 ở cuối câu.',
        '[{"zh":"你叫什么名字？","pinyin":"Nǐ jiào shénme míngzi?","vi":"Bạn tên là gì?"},{"zh":"你是哪国人？","pinyin":"Nǐ shì nǎ guó rén?","vi":"Bạn là người nước nào?"},{"zh":"你学习什么？","pinyin":"Nǐ xuéxí shénme?","vi":"Bạn học môn gì?"}]'::jsonb,
        1
    ),
    (
        (SELECT id FROM lessons WHERE lesson_number = 6 AND course_id = (SELECT id FROM courses WHERE code = 'HANYU_1A')),
        'Trợ từ kết cấu 的 (biểu thị sở hữu)',
        'Định ngữ + 的 + Danh từ trung tâm',
        'Định ngữ luôn đứng TRƯỚC danh từ trung tâm (ngược với tiếng Việt). Khi diễn đạt quan hệ thân thiết hoặc gia đình, 的 có thể lược bỏ.',
        '[{"zh":"我的名字","pinyin":"wǒ de míngzi","vi":"tên của tôi"},{"zh":"我的汉语老师","pinyin":"wǒ de Hànyǔ lǎoshī","vi":"giáo viên tiếng Hán của tôi"}]'::jsonb,
        2
    );
