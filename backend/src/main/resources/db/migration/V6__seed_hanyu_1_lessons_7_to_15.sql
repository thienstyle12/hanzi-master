-- V6: Expand HANYU_1A from 6 lessons to the complete 15-lesson Hanyu 1 curriculum (Lessons 7-15)
-- Balanced progression: 10 -> 10 -> 10 -> 11 -> 11 -> 11 -> 12 -> 12 -> 12 vocabularies per lesson (153 total vocabs, 180 Hanzi)
-- Every example sentence, grammar example, sentence drill, and 3-lesson cumulative reading passage
-- strictly uses ONLY Hanzi characters introduced in Lessons 1..N.

UPDATE courses
SET title = 'Giáo trình Hán ngữ 3.0 – Quyển 1 (Trọn bộ 15 bài)',
    description = 'Lộ trình trọn bộ 15 bài Hán ngữ 1 cân đối (8 → 12 từ/bài, tổng 153 từ vựng, 180 chữ Hán cốt lõi), kèm 5 cột mốc đọc hiểu dịch đoạn văn tổng hợp sau mỗi 3 bài (Bài 3, 6, 9, 12, 15).'
WHERE code = 'HANYU_1A';

-- Upsert Lessons 7-15
INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 7, 7, '买苹果 (Số đếm & Mua sắm)', 'STANDARD', '10 từ vựng về số đếm cơ bản (1, 2, 3, 5, 10), hỏi giá tiền 多少钱 và giao tiếp mua sắm.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 8, 8, '今天星期几 (Thời gian & Ngày tháng)', 'STANDARD', '10 từ vựng về thứ, ngày, tháng, năm giúp hỏi lịch trình và nói về hôm nay/ngày mai.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 9, 9, '现在几点 (Giờ giấc & Mong muốn 想/要)', 'STANDARD', '10 từ vựng diễn đạt giờ giấc (点, 分, 半), buổi và động từ năng nguyện 想, 要.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 10, 10, '她在学校工作 (Nơi làm việc & Nhân quả)', 'STANDARD', '11 từ vựng về nghề nghiệp, địa điểm (学校, 医院, 商店) và cặp liên từ nhân quả 因为...所以....'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 11, 11, '你会说汉语吗 (Kỹ năng & Chuyển ý 但是)', 'STANDARD', '11 từ vựng chỉ kỹ năng (会, 能, 说, 听, 做菜), đại từ chỉ nơi chốn 哪儿/这儿 và từ nối 但是.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 12, 12, '桌子上面有什么 (Phương vị từ & Lượng từ)', 'STANDARD', '11 từ vựng chỉ vị trí không gian (上面, 下面, 里面, 前面, 后面), đồ vật và lượng từ 个, 本, 两.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 13, 13, '今天天气怎么样 (Thời tiết & Cảm thán 太...了)', 'STANDARD', '12 từ vựng miêu tả thời tiết (冷, 热, 下雨, 风), tính chất 大小 và mẫu câu cảm thán với 了.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 14, 14, '我坐车去学校 (Phương tiện & Cùng làm 一起)', 'STANDARD', '12 từ vựng về phương tiện đi lại (坐车, 出租车, 飞机), khoảng cách 远/近 và cấu trúc 一起 / 给.'),
    ((SELECT id FROM courses WHERE code = 'HANYU_1A'), 15, 15, '我们的周末 (Cuối tuần & Tổng kết Quyển 1)', 'STANDARD', '12 từ vựng về hoạt động cuối tuần (电影, 玩, 帮忙, 希望, 可以) giúp viết và đọc hiểu đoạn văn dài.')
ON CONFLICT (course_id, lesson_number) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    title = EXCLUDED.title,
    lesson_type = EXCLUDED.lesson_type,
    summary = EXCLUDED.summary;

-- Clear old child records for HANYU_1A Lessons 7-15 if any exist
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 7 AND 15
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 7 AND 15
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 7 AND 15
);

-- Upsert all 116 new Hanzi characters for Lessons 7-15 (total 64 + 116 = 180 Hanzi across HANYU_1A)
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 7 (12 chars)
    ('一', 'yī', '一', 1, '一', 'một (số 1)', 'Một nét ngang duy nhất tượng trưng cho số 1.', '["二","十"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('二', 'èr', '二', 2, '二', 'hai (số 2)', 'Hai nét ngang song song biểu thị số 2.', '["一","三","土"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('三', 'sān', '一', 3, '三', 'ba (số 3)', 'Ba nét ngang xếp chồng tượng trưng cho số 3.', '["二","王","川"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('五', 'wǔ', '二', 4, '⿱一⿱丨𠃍', 'năm (số 5)', 'Gồm 4 nét đan chéo gọn trong khung hình vuông.', '["正","丑"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('十', 'shí', '十', 2, '十', 'mười (số 10)', 'Một nét ngang và một nét sổ cắt vuông góc thành chữ thập (số 10).', '["千","土","士"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('买', 'mǎi', '乛', 6, '⿱乛头', 'mua', 'Nét móc ở trên giống chiếc lưới/giỏ xách trên đầu (头) đi chợ mua đồ.', '["卖","读","实"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('苹', 'píng', '艹', 8, '⿱艹平', 'cây bình (trong 苹果 táo)', 'Trên có bộ Thảo (艹 - thực vật) + chữ Bình (平).', '["平","评"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('果', 'guǒ', '木', 8, '⿱田木', 'quả / trái cây', 'Trên là ruộng/hạt (田) treo trên cành cây (木) → kết quả.', '["棵","课"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('多', 'duō', '夕', 6, '⿱夕夕', 'nhiều / bao nhiêu', 'Hai chữ 夕 (buổi tối) chồng lên nhau → ngày qua ngày tích lại thành nhiều.', '["少","名","夕"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('少', 'shǎo', '小', 4, '⿱小丿', 'ít', 'Chữ Tiểu (小) cắt thêm một nét phẩy → vốn đã nhỏ lại bớt đi thành ít.', '["小","多","沙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('钱', 'qián', '钅', 10, '⿰钅戋', 'tiền / đồng tiền', 'Bộ Kim (钅 - kim loại) + 戋 → tiền xu thời xưa đúc bằng kim loại.', '["浅","线","我"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),
    ('块', 'kuài', '土', 7, '⿰土夬', 'miếng / đồng (tệ)', 'Bộ Thổ (土 - cục đất) + 夬 → từng cục, từng đồng tiền.', '["快","决"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7)),

    -- Lesson 8 (12 chars)
    ('今', 'jīn', '人', 4, '⿱人丶', 'nay / hiện tại', 'Mái che (人) phủ xuống thời khắc hiện tại → hôm nay (今天).', '["令","冷"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('天', 'tiān', '大', 4, '⿱一大', 'trời / ngày', 'Trên đầu người lớn (大) là bầu trời (一) cao rộng.', '["夫","太","大"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('明', 'míng', '日', 8, '⿰日月', 'sáng / ngày mai', 'Mặt trời (日) và mặt trăng (月) cùng chiếu sáng → sáng sủa, ngày mai.', '["朋","期"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('昨', 'zuó', '日', 9, '⿰日乍', 'hôm qua', 'Bộ Nhật (日 - ngày) + 乍 → ngày hôm qua đã qua (昨天).', '["作","怎","炸"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('星', 'xīng', '日', 9, '⿱日生', 'ngôi sao / tuần', 'Mặt trời (日) sinh ra ngàn vạn tinh tú lấp lánh (星).', '["姓","醒","性"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('期', 'qī', '月', 12, '⿰其月', 'kỳ / thời hạn', 'Chữ 其 + bộ Nguyệt (月 - mặt trăng) → chu kỳ trăng tròn, tuần lễ (星期).', '["明","欺"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('几', 'jǐ', '几', 2, '几', 'mấy (hỏi số < 10)', 'Hình cái bàn nhỏ gọn 2 nét dùng để hỏi số lượng ít (mấy).', '["儿","机","风"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('四', 'sì', '囗', 5, '⿴囗儿', 'bốn (số 4)', 'Khung vuông (囗) khép kín bên trong có 2 nét chia đều → số 4.', '["西","回","田"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('六', 'liù', '八', 4, '⿱亠八', 'sáu (số 6)', 'Trên có chấm đầu mái, dưới là chân chữ Bát (八) → số 6.', '["大","兴","文"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('月', 'yuè', '月', 4, '月', 'tháng / mặt trăng', 'Hình vầng trăng khuyết có hai vạch mây ngang qua → tháng.', '["日","用","明"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('号', 'hào', '口', 5, '⿱口丂', 'ngày (dương lịch) / số hiệu', 'Cái miệng (口) hô to số hiệu / ngày trong tháng.', '["吃","叫","另"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),
    ('年', 'nián', '干', 6, '年', 'năm', 'Hình bó lúa trĩu hạt vào mùa thu hoạch mỗi năm một lần.', '["午","牛","手"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8)),

    -- Lesson 9 (11 chars)
    ('现', 'xiàn', '王', 8, '⿰王见', 'hiện tại / bây giờ', 'Bộ Ngọc/Vương (王) + Kiến (见) → ngọc quý lộ ra ngay trước mắt (hiện tại).', '["见","观","视"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('点', 'diǎn', '灬', 9, '⿱占灬', 'giờ / chấm / chút', 'Dưới có 4 chấm lửa (灬) đốm nhỏ → chấm, điểm, đồng hồ điểm giờ.', '["占","站","热"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('分', 'fēn', '刀', 4, '⿱八刀', 'phút / chia', 'Con dao (刀) ở dưới tách làm đôi (八) → chia thành phút.', '["份","粉","半"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('半', 'bàn', '十', 5, '半', 'một nửa / rưỡi', 'Nét sổ chia đôi làm hai phần bằng nhau → nửa, 30 phút (giờ rưỡi).', '["羊","伴","平"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('上', 'shàng', '一', 3, '上', 'trên / lên / trước', 'Nét sổ đứng chỉ hướng đi lên trên đường chân trời.', '["下","卡","止"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('下', 'xià', '一', 3, '下', 'dưới / xuống / sau', 'Nét gạch ngang ở trên, nét sổ chúc xuống bên dưới → xuống/dưới.', '["上","不","卡"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('午', 'wǔ', '十', 4, '午', 'buổi trưa', 'Hình cái chày giã gạo giữa trưa → dùng trong 上午 (sáng), 下午 (chiều).', '["牛","年","千"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('想', 'xiǎng', '心', 13, '⿱相心', 'muốn / nghĩ / nhớ', 'Trong lòng (心) hình dung ra hình ảnh (相) → suy nghĩ, mong muốn.', '["相","箱"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('要', 'yào', '覀', 9, '⿱覀女', 'cần / muốn / phải', 'Chữ Tây (覀) trên bộ Nữ (女) → cần thiết, mong muốn làm gì.', '["耍","腰"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('回', 'huí', '囗', 6, '⿴囗口', 'về / quay lại', 'Vòng xoáy đi ra rồi vòng ngược trở về tâm ban đầu → trở về nhà (回家).', '["四","国","图"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),
    ('看', 'kàn', '目', 9, '⿱手目', 'xem / nhìn / đọc', 'Lấy tay (手) che trên mắt (目) nhìn ra xa → xem, nhìn.', '["着","春","着"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9)),

    -- Lesson 10 (14 chars)
    ('她', 'tā', '女', 6, '⿰女也', 'cô ấy / bà ấy', 'Bộ Nữ (女 - phụ nữ) + 也 → đại từ ngôi ba chỉ nữ giới.', '["他","地","也"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('校', 'xiào', '木', 10, '⿰木交', 'trường học (学校)', 'Bộ Mộc (木 - nhà gỗ cổ) + 交 (giao lưu) → nơi thầy trò gặp gỡ giảng dạy.', '["效","较"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('工', 'gōng', '工', 3, '工', 'công việc / thợ', 'Hình thước thợ mộc cổ → công việc, lao động (工作).', '["土","士","上"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('作', 'zuò', '亻', 7, '⿰亻乍', 'làm việc / tác phẩm', 'Bộ Nhân đứng (亻 - người) + 乍 → con người bắt tay làm việc (工作).', '["昨","做","怎"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('医', 'yī', '匚', 7, '⿷匚矢', 'y học / bác sĩ', 'Mũi tên (矢) đựng trong hộp thuốc (匚) → chữa bệnh cứu người (医生, 医院).', '["区","匹"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('院', 'yuàn', '阝', 9, '⿰阝完', 'viện / sân (医院)', 'Bộ Ấp/Phụ (阝 - bức tường) + 完 (trọn vẹn) → khuôn viên rộng như bệnh viện.', '["完","园","玩"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('商', 'shāng', '口', 11, '⿱亠冏', 'thương mại / cửa hàng', 'Nơi trao đổi buôn bán hàng hóa → cửa hàng (商店).', '["高","南"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('店', 'diàn', '广', 8, '⿸广占', 'cửa hàng / tiệm', 'Mái hiên (广) + 占 (bày hàng) → cửa hàng, tiệm (商店).', '["点","站","饭"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('因', 'yīn', '囗', 6, '⿴囗大', 'nguyên nhân / bởi vì', 'Người lớn (大) nằm trên tấm đệm (囗) → nguyên nhân gốc rễ (因为).', '["国","园","图"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('为', 'wèi', '丶', 4, '为', 'vì / làm', 'Dùng trong 因为 (bởi vì) và 为什么 (tại sao).', '["办","力"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('所', 'suǒ', '户', 8, '⿰户斤', 'nơi chốn / cho nên', 'Cánh cửa (户) + cái rìu (斤) → dùng trong 所以 (cho nên).', '["听","近"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('以', 'yǐ', '人', 4, '以', 'lấy / để / nên', 'Dùng trong 所以 (cho nên) và 可以 (có thể).', '["似","已"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('没', 'méi', '氵', 7, '⿰氵殳', 'không có / chưa', 'Ba chấm thủy (氵) + 殳 → chìm mất không còn thấy gì → 没有 (không có).', '["设","投","水"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),
    ('那', 'nà', '阝', 6, '⿰冄阝', 'đó / kia', 'Không có bộ Khẩu như 哪 (nào) → chỉ nơi chốn hoặc vật ở xa "kia".', '["哪","都","部"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10)),

    -- Lesson 11 (11 chars)
    ('会', 'huì', '人', 6, '⿱人云', 'biết (kỹ năng) / sẽ', 'Người (人) tụ họp bàn chuyện (云) → học được kỹ năng, biết làm.', '["云","去"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('能', 'néng', '月', 10, '⿰⿱厶月⿱匕匕', 'có thể (năng lực)', 'Hình con gấu khỏe mạnh → có khả năng, có thể (能).', '["熊","态"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('说', 'shuō', '讠', 9, '⿰讠兑', 'nói / kể', 'Bộ Ngôn (讠 - lời nói) + 兑 → cất lời nói chuyện (说话).', '["话","语","读"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('听', 'tīng', '口', 7, '⿰口斤', 'nghe', 'Cái miệng (口) kề bên nghe rõ âm thanh (斤) → lắng nghe.', '["所","近","叫"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('话', 'huà', '讠', 8, '⿰讠舌', 'lời nói / tiếng', 'Bộ Ngôn (讠) + cái lưỡi (舌) → lời nói ra (说话).', '["说","语","活"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('做', 'zuò', '亻', 11, '⿰亻故', 'làm / nấu (món ăn)', 'Bộ Nhân đứng (亻) + 故 → làm ra sản phẩm cụ thể, nấu món ăn (做菜).', '["作","昨","故"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('菜', 'cài', '艹', 11, '⿱艹采', 'rau / món ăn', 'Trên là bộ Thảo (艹 - rau cỏ), dưới là tay hái (采) → rau, món ăn.', '["采","茶","果"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('水', 'shuǐ', '水', 4, '水', 'nước', 'Hình dòng nước chảy uốn lượn với những giọt nước bắn hai bên.', '["冰","永","水果"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('英', 'yīng', '艹', 8, '⿱艹央', 'Anh / hoa anh (trong 英语)', 'Bộ Thảo (艹) + 央 → dùng để phiên âm tiếng Anh (英语).', '["央","菜","茶"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('儿', 'ér', '儿', 2, '儿', 'con / âm uốn lưỡi (哪儿)', 'Hai nét gọn nhẹ đặt sau 哪, 这, 那 tạo thành 哪儿, 这儿, 那儿.', '["几","兄"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),
    ('但', 'dàn', '亻', 7, '⿰亻旦', 'nhưng (trong 但是)', 'Bộ Nhân đứng (亻) + 旦 (buổi sáng) → từ nối chuyển ý "nhưng" (但是).', '["担","胆"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11)),

    -- Lesson 12 (15 chars)
    ('里', 'lǐ', '里', 7, '⿱曰土', 'trong / bên trong', 'Ruộng (田) trên đất (土) là làng xóm ở bên trong → ở trong (里面).', '["重","果","黑"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('前', 'qián', '刂', 9, '⿱䒑⿰月刂', 'trước / phía trước', 'Đi thuyền vượt về phía trước (前面).', '["剪","箭"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('面', 'miàn', '面', 9, '面', 'mặt / phía (bên)', 'Khuôn mặt người có sống mũi ở giữa → ghép phương vị từ 上面, 下面, 里面.', '["回","西"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('后', 'hòu', '口', 6, '⿸厂一口', 'sau / phía sau', 'Phía sau vách đá (厂) → ở đằng sau, sau này (后面).', '["石","右","左"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('桌', 'zhuō', '木', 10, '⿱占木', 'cái bàn', 'Dưới có bộ Mộc (木 - gỗ) → đồ vật đóng bằng gỗ có mặt phẳng là cái bàn (桌子).', '["掉","点"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('子', 'zǐ', '子', 3, '子', 'hậu tố danh từ / con', 'Hình em bé quấn tã dang tay → hậu tố quen thuộc trong 桌子, 椅子, 杯子.', '["字","了","好"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('椅', 'yǐ', '木', 12, '⿰木奇', 'cái ghế (椅子)', 'Bộ Mộc (木 - gỗ) + 奇 (âm kỉ) → ghế tựa bằng gỗ (椅子).', '["桌","骑","奇"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('电', 'diàn', '田', 5, '电', 'điện / tia chớp', 'Hình tia sét lóe sáng dài → dùng trong 电脑 (máy tính), 电影 (phim).', '["田","用","由"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('脑', 'nǎo', '月', 10, '⿰月凶', 'não / bộ óc', 'Bộ Nguyệt/Nhục (月 - cơ thể) → bộ óc, ghép với 电 thành 电脑 (máy tính).', '["恼","凶"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('手', 'shǒu', '手', 4, '手', 'bàn tay', 'Bàn tay xòe 5 ngón → ghép trong 手机 (điện thoại cầm tay).', '["毛","年","看"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('机', 'jī', '木', 6, '⿰木几', 'máy móc / cơ hội', 'Bộ Mộc (木 - khung máy) + 几 → máy móc, dùng trong 手机, 飞机.', '["几","极","椅"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('杯', 'bēi', '木', 8, '⿰木不', 'cái cốc / chén', 'Bộ Mộc (木 - gỗ/nhựa) + 不 (âm bồi) → cái cốc uống nước (杯子).', '["坏","怀","不"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('本', 'běn', '木', 5, '本', 'quyển / cuốn (lượng từ)', 'Cây (木) có gạch đánh dấu ở gốc → gốc rễ, lượng từ cho sách vở (一本书).', '["木","体","米"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('个', 'gè', '人', 3, '⿱人丨', 'cái / chiếc (lượng từ chung)', 'Mái che trên một nét sổ đứng → lượng từ thông dụng nhất (一个).', '["人","今"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),
    ('两', 'liǎng', '一', 7, '两', 'hai (đi với lượng từ)', 'Hai người ngồi đối xứng dưới mái nhà → dùng trước lượng từ: 两个人, 两本书.', '["雨","西","满"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12)),

    -- Lesson 13 (15 chars)
    ('气', 'qì', '气', 4, '气', 'khí / không khí', 'Hình làn hơi bốc lên cuộn tròn → khí trời, thời tiết (天气).', '["汽","吃"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('怎', 'zěn', '心', 9, '⿱乍心', 'thế nào (trong 怎么)', 'Trên là 乍 (tạm), dưới là Tâm (心) → trong lòng băn khoăn hỏi "thế nào".', '["作","昨","您"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('样', 'yàng', '木', 10, '⿰木羊', 'dáng vẻ / kiểu', 'Bộ Mộc (木) + con dê (羊) → hình dáng, dùng trong 怎么样 (như thế nào).', '["洋","详","羊"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('冷', 'lěng', '冫', 7, '⿰冫令', 'lạnh / rét', 'Hai chấm băng (冫 - nước đá) + 令 → thời tiết lạnh giá.', '["今","零","凉"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('热', 'rè', '灬', 10, '⿱执灬', 'nóng / nhiệt', 'Dưới có 4 chấm lửa (灬 - lửa cháy) → nóng bức.', '["熟","点","势"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('雨', 'yǔ', '雨', 8, '雨', 'mưa', 'Khung mây trời trên cao với bốn giọt mưa rơi xuống → mưa (下雨).', '["两","雪","雷"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('风', 'fēng', '风', 4, '风', 'gió', 'Cánh buồm căng tròn đón ngọn gió thổi → gió.', '["凤","几","飞"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('大', 'dà', '大', 3, '⿱一人', 'to / lớn', 'Hình người (人) dang rộng hai tay biểu thị kích thước to lớn.', '["太","天","犬"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('小', 'xiǎo', '小', 3, '小', 'nhỏ / bé', 'Ba giọt cát nhỏ xíu ở cạnh nhau → nhỏ bé.', '["少","水","心"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('高', 'gāo', '高', 10, '高', 'cao', 'Hình ngôi lầu cao nhiều tầng → cao, dùng trong 高兴 (vui vẻ).', '["亮","商"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('兴', 'xīng', '八', 6, '兴', 'hứng khởi / vui', 'Dùng trong 高兴 (vui mừng, phấn khởi).', '["六","举"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('觉', 'jué', '见', 9, '⿱⺍冖见', 'cảm thấy', 'Cùng đầu với chữ Học (学) + Kiến (见) → nhận ra, cảm thấy (觉得).', '["学","视"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('得', 'de', '彳', 11, '⿰彳㝵', 'cảm thấy / được (bổ ngữ)', 'Bộ Sách (彳 - bước đi) + 㝵 → đạt được, dùng trong 觉得 (cảm thấy).', '["的","地","很"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('了', 'le', '乙', 2, '了', 'rồi (trợ từ ngữ khí)', 'Chỉ sự thay đổi trạng thái hoặc hoàn thành: 太好了! 下雨了!', '["子","飞"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),
    ('真', 'zhēn', '目', 10, '真', 'thật / quá (phó từ mức độ)', 'Thẳng thắn rõ ràng trước mắt → thật là, quá mức (真好, 真冷).', '["直","具"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13)),

    -- Lesson 14 (13 chars)
    ('坐', 'zuò', '土', 7, '⿱从土', 'ngồi / đi (bằng xe)', 'Hai người (人) cùng ngồi trên mô đất (土) → ngồi, đi xe (坐车).', '["座","从"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('车', 'chē', '车', 4, '车', 'xe cộ', 'Hình chiếc xe nhìn từ trên xuống với trục và bánh xe.', '["东","连"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('出', 'chū', '凵', 5, '出', 'ra ngoài / xuất phát', 'Mầm cây vươn ra khỏi hố đất → đi ra ngoài, dùng trong 出租车.', '["山","击"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('租', 'zū', '禾', 10, '⿰禾且', 'thuê / cho thuê', 'Cây lúa (禾) + 且 → trả tiền thuê đất hoặc thuê xe (出租车 - taxi).', '["组","姐","祖"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('飞', 'fēi', '飞', 3, '飞', 'bay', 'Hình đôi cánh chim đang sải cánh bay vút lên trời (飞机 - máy bay).', '["风","气","了"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('走', 'zǒu', '走', 7, '⿱土龰', 'đi bộ / rời đi', 'Người sải bước chạy trên mặt đất → đi bộ (走路).', '["足","起","超"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('路', 'lù', '足', 13, '⿰足各', 'con đường / tuyến đường', 'Bộ Túc (足 - bàn chân) + 各 → dấu chân đi qua tạo thành con đường (走路).', '["客","落","露"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('远', 'yuǎn', '辶', 7, '⿺辶元', 'xa', 'Bộ Quai xước (辶 - bước đi) + 元 → đi một quãng đường dài, rất xa.', '["近","园","运"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('近', 'jìn', '辶', 7, '⿺辶斤', 'gần', 'Bộ Quai xước (辶) + 斤 → bước chân ở ngay gần bên.', '["远","听","进"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('快', 'kuài', '忄', 7, '⿰忄夬', 'nhanh / sắp', 'Tâm đứng (忄) + 夬 → tâm trạng háo hức làm việc nhanh (phân biệt với 块).', '["块","决","慢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('慢', 'màn', '忄', 14, '⿰忄曼', 'chậm', 'Tâm đứng (忄) + 曼 → thong thả, chậm rãi.', '["漫","快","忙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('起', 'qǐ', '走', 10, '⿺走己', 'cùng nhau / đứng dậy', 'Bộ Tẩu (走) + 己 → cùng đứng lên làm việc (一起 - cùng nhau).', '["越","走","记"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),
    ('给', 'gěi', '纟', 9, '⿰纟合', 'cho / tặng / gửi cho', 'Bộ Mịch (纟 - sợi tơ) + 合 (gặp nhau) → trao tặng cho ai.', '["合","拿","结"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14)),

    -- Lesson 15 (13 chars)
    ('周', 'zhōu', '口', 8, '周', 'tuần lễ / chu vi', 'Khung vuông bao kín xung quanh → một vòng tuần hoàn, tuần (周末 - cuối tuần).', '["同","用"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('末', 'mò', '木', 5, '末', 'cuối cùng (ngọn cây)', 'Gạch dài ở ngọn cây (trên chữ 木) chỉ phần cuối → cuối tuần (周末).', '["未","本","味"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('时', 'shí', '日', 7, '⿰日寸', 'thời gian / lúc', 'Mặt trời (日) đo bằng tấc (寸) → thời gian (时候 - khi/lúc).', '["对","村"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('候', 'hòu', '亻', 10, '候', 'lúc / đợi (时候)', 'Người đứng quan sát chờ thời khắc → ghép trong 时候 (lúc, khi).', '["侯","猴","后"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('影', 'yǐng', '彡', 15, '⿰景彡', 'hình ảnh / bóng / phim', 'Cảnh sắc (景) có tia sáng chiếu (彡) → bóng hình, phim ảnh (电影).', '["景","彩","形"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('玩', 'wán', '王', 8, '⿰王元', 'chơi / dạo chơi', 'Bộ Ngọc/Vương (王) + 元 → cầm viên ngọc chơi đùa vui vẻ.', '["完","院","远"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('常', 'cháng', '巾', 11, '常', 'thường xuyên', 'Thường lặp đi lặp lại thành thói quen hằng ngày → 常常 (thường xuyên).', '["尝","堂","当"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('新', 'xīn', '斤', 13, '⿰亲斤', 'mới', 'Dùng rìu (斤) đốn cành tươi (亲) → cái mới mẻ (新书, 新电影).', '["亲","听","近"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('帮', 'bāng', '巾', 9, '⿱邦巾', 'giúp đỡ (帮忙)', 'Trên có 邦, dưới có bộ Cân (巾) → chung tay giúp đỡ bạn bè.', '["旁","忙","常"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('希', 'xī', '巾', 7, '希', 'hy vọng (希望)', 'Dùng trong từ 希望 (mong muốn, hy vọng).', '["布","右"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('望', 'wàng', '月', 11, '望', 'nhìn xa / mong mỏi', 'Ngẩng nhìn trăng xa mong ước → ghép với 希 thành 希望 (hy vọng).', '["忘","忙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('可', 'kě', '口', 5, '丁口', 'có thể / nhưng', 'Dùng trong 可以 (có thể) và 可是 (nhưng mà).', '["哥","何","河"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15)),
    ('最', 'zuì', '曰', 12, '⿱曰取', 'nhất (mức độ cao nhất)', 'Trên chữ Nhật (曰), dưới chữ Thủ (取) → đạt tới mức cao nhất (最好, 最爱).', '["取","聚"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15))
ON CONFLICT (char_value) DO UPDATE SET
    pinyin_default = EXCLUDED.pinyin_default,
    radical = EXCLUDED.radical,
    stroke_count = EXCLUDED.stroke_count,
    decomposition = EXCLUDED.decomposition,
    meaning_vi = EXCLUDED.meaning_vi,
    mnemonic_vi = EXCLUDED.mnemonic_vi,
    confusable_chars = EXCLUDED.confusable_chars,
    first_lesson_id = EXCLUDED.first_lesson_id;

-- Insert balanced Vocabularies for Lessons 7-15 (10, 10, 10, 11, 11, 11, 12, 12, 12 = 99 vocabularies)
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 7 (10)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '一', 'yī', 'Số từ', 'một (1)', '一块钱。', 'Yí kuài qián.', 'Một đồng.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '二', 'èr', 'Số từ', 'hai (2)', '二和十。', 'Èr hé shí.', 'Số hai và số mười.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '三', 'sān', 'Số từ', 'ba (3)', '苹果三块钱。', 'Píngguǒ sān kuài qián.', 'Táo ba đồng.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '五', 'wǔ', 'Số từ', 'năm (5)', '茶五块钱。', 'Chá wǔ kuài qián.', 'Trà năm đồng.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '十', 'shí', 'Số từ', 'mười (10)', '书十块钱。', 'Shū shí kuài qián.', 'Sách mười đồng.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '买', 'mǎi', 'Động từ', 'mua', '妈妈去买茶和米饭。', 'Māma qù mǎi chá hé mǐfàn.', 'Mẹ đi mua trà và cơm.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '苹果', 'píngguǒ', 'Danh từ', 'quả táo', '爸爸和妹妹都爱吃苹果。', 'Bàba hé mèimei dōu ài chī píngguǒ.', 'Bố và em gái đều thích ăn táo.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '多少', 'duōshao', 'Đại từ', 'bao nhiêu', '你买多少苹果？', 'Nǐ mǎi duōshao píngguǒ?', 'Bạn mua bao nhiêu táo?', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '钱', 'qián', 'Danh từ', 'tiền', '请问，多少钱？', 'Qǐngwèn, duōshao qián?', 'Xin hỏi, bao nhiêu tiền?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7), '块', 'kuài', 'Lượng từ', 'đồng (đơn vị tiền)', '汉语书十五块钱。', 'Hànyǔ shū shíwǔ kuài qián.', 'Sách tiếng Hán mười lăm đồng.', 10),

    -- Lesson 8 (10)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '今天', 'jīntiān', 'Danh từ', 'hôm nay', '今天你去图书馆吗？', 'Jīntiān nǐ qù túshūguǎn ma?', 'Hôm nay bạn có đi thư viện không?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '明天', 'míngtiān', 'Danh từ', 'ngày mai', '明天我们去买书。', 'Míngtiān wǒmen qù mǎi shū.', 'Ngày mai chúng tôi đi mua sách.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '昨天', 'zuótiān', 'Danh từ', 'hôm qua', '昨天我在家学习汉语。', 'Zuótiān wǒ zài jiā xuéxí Hànyǔ.', 'Hôm qua tôi học tiếng Hán ở nhà.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '星期', 'xīngqī', 'Danh từ', 'tuần, thứ', '今天星期几？', 'Jīntiān xīngqī jǐ?', 'Hôm nay là thứ mấy?', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '几', 'jǐ', 'Đại từ', 'mấy', '明天几号？', 'Míngtiān jǐ hào?', 'Ngày mai mùng mấy?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '四', 'sì', 'Số từ', 'bốn (4)', '今天星期四。', 'Jīntiān xīngqīsì.', 'Hôm nay là thứ Năm.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '六', 'liù', 'Số từ', 'sáu (6)', '星期六我去图书馆。', 'Xīngqīliù wǒ qù túshūguǎn.', 'Thứ Bảy tôi đi thư viện.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '月', 'yuè', 'Danh từ', 'tháng', '今天是五月六号。', 'Jīntiān shì wǔ yuè liù hào.', 'Hôm nay là ngày 6 tháng 5.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '号', 'hào', 'Danh từ', 'ngày (dương lịch), số', '昨天是十月二十四号。', 'Zuótiān shì shí yuè èrshísì hào.', 'Hôm qua là ngày 24 tháng 10.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8), '年', 'nián', 'Danh từ', 'năm', '明年我学习汉语。', 'Míngnián wǒ xuéxí Hànyǔ.', 'Năm sau tôi học tiếng Hán.', 10),

    -- Lesson 9 (10)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '现在', 'xiànzài', 'Danh từ', 'bây giờ, hiện tại', '现在几点？', 'Xiànzài jǐ diǎn?', 'Bây giờ là mấy giờ?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '点', 'diǎn', 'Danh từ / Lượng từ', 'giờ (đồng hồ)', '现在上午十点。', 'Xiànzài shàngwǔ shí diǎn.', 'Bây giờ là 10 giờ sáng.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '分', 'fēn', 'Danh từ / Lượng từ', 'phút', '现在五点二十分。', 'Xiànzài wǔ diǎn èrshí fēn.', 'Bây giờ là 5 giờ 20 phút.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '半', 'bàn', 'Số từ', 'rưỡi, một nửa', '我们六点半吃饭。', 'Wǒmen liù diǎn bàn chīfàn.', 'Chúng tôi ăn cơm lúc 6 giờ rưỡi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '上午', 'shàngwǔ', 'Danh từ', 'buổi sáng', '今天上午我去图书馆看书。', 'Jīntiān shàngwǔ wǒ qù túshūguǎn kànshū.', 'Sáng nay tôi đi thư viện đọc sách.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '下午', 'xiàwǔ', 'Danh từ', 'buổi chiều', '下午四点我回家。', 'Xiàwǔ sì diǎn wǒ huí jiā.', '4 giờ chiều tôi về nhà.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '想', 'xiǎng', 'Động từ', 'muốn, nghĩ, nhớ', '我想去买苹果。', 'Wǒ xiǎng qù mǎi píngguǒ.', 'Tôi muốn đi mua táo.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '要', 'yào', 'Động từ', 'cần, muốn, phải', '我要喝茶，你呢？', 'Wǒ yào hē chá, nǐ ne?', 'Tôi muốn uống trà, còn bạn?', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '回', 'huí', 'Động từ', 'về, quay lại', '你几点回家？', 'Nǐ jǐ diǎn huí jiā?', 'Mấy giờ bạn về nhà?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9), '看', 'kàn', 'Động từ', 'xem, đọc, thăm', '明天下午我看我的好朋友。', 'Míngtiān xiàwǔ wǒ kàn wǒ de hǎo péngyou.', 'Chiều mai tôi đi thăm bạn tốt của tôi.', 10),

    -- Lesson 10 (11)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '她', 'tā', 'Đại từ', 'cô ấy, chị ấy', '她是我的好朋友。', 'Tā shì wǒ de hǎo péngyou.', 'Cô ấy là bạn tốt của tôi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '学校', 'xuéxiào', 'Danh từ', 'trường học', '我们在学校学习汉语。', 'Wǒmen zài xuéxiào xuéxí Hànyǔ.', 'Chúng tôi học tiếng Hán ở trường học.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '工作', 'gōngzuò', 'Động từ / Danh từ', 'làm việc, công việc', '她在学校工作。', 'Tā zài xuéxiào gōngzuò.', 'Cô ấy làm việc ở trường học.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '医生', 'yīshēng', 'Danh từ', 'bác sĩ', '爸爸和哥哥都是医生。', 'Bàba hé gēge dōu shì yīshēng.', 'Bố và anh trai đều là bác sĩ.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '医院', 'yīyuàn', 'Danh từ', 'bệnh viện', '妈妈在医院工作。', 'Māma zài yīyuàn gōngzuò.', 'Mẹ làm việc ở bệnh viện.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '商店', 'shāngdiàn', 'Danh từ', 'cửa hàng', '我去商店买苹果和书。', 'Wǒ qù shāngdiàn mǎi píngguǒ hé shū.', 'Tôi đi cửa hàng mua táo và sách.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '因为', 'yīnwèi', 'Liên từ', 'bởi vì', '因为我忙，所以我现在不回家。', 'Yīnwèi wǒ máng, suǒyǐ wǒ xiànzài bù huí jiā.', 'Bởi vì tôi bận nên bây giờ tôi không về nhà.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '所以', 'suǒyǐ', 'Liên từ', 'cho nên', '因为今天我不忙，所以我想去看书。', 'Yīnwèi jīntiān wǒ bù máng, suǒyǐ wǒ xiǎng qù kànshū.', 'Vì hôm nay tôi không bận nên tôi muốn đi đọc sách.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '没', 'méi', 'Phó từ', 'không, chưa', '昨天她没去学校。', 'Zuótiān tā méi qù xuéxiào.', 'Hôm qua cô ấy không đi học.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '没有', 'méiyǒu', 'Động từ', 'không có', '我现在没有钱。', 'Wǒ xiànzài méiyǒu qián.', 'Bây giờ tôi không có tiền.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10), '那', 'nà', 'Đại từ', 'kia, đó, vậy thì', '那我们明天去商店！', 'Nà wǒmen míngtiān qù shāngdiàn!', 'Vậy thì ngày mai chúng ta đi cửa hàng!', 11),

    -- Lesson 11 (11)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '会', 'huì', 'Động từ', 'biết (do học), sẽ', '你会说汉语吗？', 'Nǐ huì shuō Hànyǔ ma?', 'Bạn biết nói tiếng Hán không?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '能', 'néng', 'Động từ', 'có thể (điều kiện)', '明天上午你能去学校吗？', 'Míngtiān shàngwǔ nǐ néng qù xuéxiào ma?', 'Sáng mai bạn có thể tới trường không?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '说', 'shuō', 'Động từ', 'nói', '他会说汉语，也会说英语。', 'Tā huì shuō Hànyǔ, yě huì shuō Yīngyǔ.', 'Anh ấy biết nói tiếng Hán, cũng biết nói tiếng Anh.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '听', 'tīng', 'Động từ', 'nghe', '我听老师说话。', 'Wǒ tīng lǎoshī shuōhuà.', 'Tôi nghe thầy giáo nói chuyện.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '说话', 'shuōhuà', 'Động từ', 'nói chuyện', '老师和学生都在说话。', 'Lǎoshī hé xuésheng dōu zài shuōhuà.', 'Thầy giáo và học sinh đều đang nói chuyện.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '做菜', 'zuòcài', 'Động từ', 'nấu ăn, làm món ăn', '妈妈会做中国菜。', 'Māma huì zuò Zhōngguó cài.', 'Mẹ biết nấu món Trung Quốc.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '水果', 'shuǐguǒ', 'Danh từ', 'hoa quả, trái cây', '我在商店买水果。', 'Wǒ zài shāngdiàn mǎi shuǐguǒ.', 'Tôi mua hoa quả ở cửa hàng.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '水', 'shuǐ', 'Danh từ', 'nước', '我想喝水。', 'Wǒ xiǎng hē shuǐ.', 'Tôi muốn uống nước.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '英语', 'Yīngyǔ', 'Danh từ', 'tiếng Anh', '她不会说英语，但是会说汉语。', 'Tā bú huì shuō Yīngyǔ, dànshì huì shuō Hànyǔ.', 'Cô ấy không biết nói tiếng Anh, nhưng biết nói tiếng Hán.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '哪儿', 'nǎr', 'Đại từ', 'ở đâu', '你去哪儿？我在学校这儿。', 'Nǐ qù nǎr? Wǒ zài xuéxiào zhèr.', 'Bạn đi đâu đấy? Tôi đang ở chỗ trường học đây.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11), '但是', 'dànshì', 'Liên từ', 'nhưng mà', '我爱做菜，但是不会做中国菜。', 'Wǒ ài zuòcài, dànshì bú huì zuò Zhōngguó cài.', 'Tôi thích nấu ăn, nhưng không biết nấu món Trung.', 11),

    -- Lesson 12 (11)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '里面', 'lǐmiàn', 'Phương vị từ', 'bên trong', '学校里面有图书馆。', 'Xuéxiào lǐmiàn yǒu túshūguǎn.', 'Bên trong trường học có thư viện.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '前面', 'qiánmiàn', 'Phương vị từ', 'phía trước', '图书馆前面是商店。', 'Túshūguǎn qiánmiàn shì shāngdiàn.', 'Phía trước thư viện là cửa hàng.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '后面', 'hòumiàn', 'Phương vị từ', 'phía sau', '图书馆后面有商店，也有学校。', 'Túshūguǎn hòumiàn yǒu shāngdiàn, yě yǒu xuéxiào.', 'Phía sau thư viện có cửa hàng, cũng có trường học.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '桌子', 'zhuōzi', 'Danh từ', 'cái bàn', '桌子上面有电脑和手机。', 'Zhuōzi shàngmiàn yǒu diànnǎo hé shǒujī.', 'Trên mặt bàn có máy tính và điện thoại.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '椅子', 'yǐzi', 'Danh từ', 'cái ghế', '桌子下面有两个椅子。', 'Zhuōzi xiàmiàn yǒu liǎng gè yǐzi.', 'Dưới gầm bàn có hai cái ghế.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '电脑', 'diànnǎo', 'Danh từ', 'máy vi tính', '我在家学习，桌子上有电脑。', 'Wǒ zài jiā xuéxí, zhuōzi shàng yǒu diànnǎo.', 'Tôi học ở nhà, trên bàn có máy tính.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '手机', 'shǒujī', 'Danh từ', 'điện thoại di động', '我的手机在桌子上。', 'Wǒ de shǒujī zài zhuōzi shàng.', 'Điện thoại của tôi ở trên bàn.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '杯子', 'bēizi', 'Danh từ', 'cái cốc, ly', '杯子里面有茶和水。', 'Bēizi lǐmiàn yǒu chá hé shuǐ.', 'Trong cốc có trà và nước.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '本', 'běn', 'Lượng từ', 'quyển, cuốn (sách)', '我有两本汉语书。', 'Wǒ yǒu liǎng běn Hànyǔ shū.', 'Tôi có hai cuốn sách tiếng Hán.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '个', 'gè', 'Lượng từ', 'cái, người (lượng từ chung)', '桌子上面有三个苹果。', 'Zhuōzi shàngmiàn yǒu sān gè píngguǒ.', 'Trên bàn có ba quả táo.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12), '两', 'liǎng', 'Số từ', 'hai (đi trước lượng từ)', '我有两本书和两个杯子。', 'Wǒ yǒu liǎng běn shū hé liǎng gè bēizi.', 'Tôi có hai cuốn sách và hai cái cốc.', 11),

    -- Lesson 13 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '天气', 'tiānqì', 'Danh từ', 'thời tiết', '今天天气很好！', 'Jīntiān tiānqì hěn hǎo!', 'Hôm nay thời tiết rất đẹp!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '怎么样', 'zěnmeyàng', 'Đại từ', 'như thế nào', '今天天气怎么样？', 'Jīntiān tiānqì zěnmeyàng?', 'Thời tiết hôm nay thế nào?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '冷', 'lěng', 'Tính từ', 'lạnh', '今天很冷，我想喝热茶。', 'Jīntiān hěn lěng, wǒ xiǎng hē rè chá.', 'Hôm nay rất lạnh, tôi muốn uống trà nóng.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '热', 'rè', 'Tính từ', 'nóng', '明天天气太热了！', 'Míngtiān tiānqì tài rè le!', 'Thời tiết ngày mai nóng quá rồi!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '下雨', 'xiàyǔ', 'Động từ', 'đổ mưa, trời mưa', '昨天下午下雨了。', 'Zuótiān xiàwǔ xiàyǔ le.', 'Chiều hôm qua trời đã mưa rồi.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '风', 'fēng', 'Danh từ', 'gió', '今天有大风，真冷！', 'Jīntiān yǒu dà fēng, zhēn lěng!', 'Hôm nay có gió lớn, lạnh thật!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '大', 'dà', 'Tính từ', 'to, lớn', '这个苹果真大！', 'Zhè gè píngguǒ zhēn dà!', 'Quả táo này to thật!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '小', 'xiǎo', 'Tính từ', 'nhỏ, bé', '那个商店很小，但是水果很好。', 'Nà gè shāngdiàn hěn xiǎo, dànshì shuǐguǒ hěn hǎo.', 'Cửa hàng kia rất nhỏ, nhưng hoa quả rất ngon.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '高兴', 'gāoxìng', 'Tính từ', 'vui mừng, phấn khởi', '今天我很高兴！', 'Jīntiān wǒ hěn gāoxìng!', 'Hôm nay tôi rất vui!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '觉得', 'juéde', 'Động từ', 'cảm thấy, cho rằng', '我觉得汉语不太难。', 'Wǒ juéde Hànyǔ bú tài nán.', 'Tôi cảm thấy tiếng Hán không khó lắm.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '了', 'le', 'Trợ từ', 'rồi (biểu thị biến đổi)', '天冷了，我不喝冷水。', 'Tiān lěng le, wǒ bù hē lěng shuǐ.', 'Trời lạnh rồi, tôi không uống nước lạnh nữa.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13), '真', 'zhēn', 'Phó từ', 'thật là, quá', '今天的天气真好！', 'Jīntiān de tiānqì zhēn hǎo!', 'Thời tiết hôm nay thật là đẹp!', 12),

    -- Lesson 14 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '坐', 'zuò', 'Động từ', 'ngồi, đi (xe, tàu)', '我们坐车去学校！', 'Wǒmen zuòchē qù xuéxiào!', 'Chúng tôi ngồi xe đi học!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '车', 'chē', 'Danh từ', 'xe cộ', '学校前面有很多车。', 'Xuéxiào qiánmiàn yǒu hěn duō chē.', 'Phía trước trường học có rất nhiều xe.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '出租车', 'chūzūchē', 'Danh từ', 'xe taxi', '因为下雨了，所以我坐出租车回家。', 'Yīnwèi xiàyǔ le, suǒyǐ wǒ zuò chūzūchē huí jiā.', 'Vì trời mưa rồi nên tôi đi taxi về nhà.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '飞机', 'fēijī', 'Danh từ', 'máy bay', '明天上午他坐飞机去中国。', 'Míngtiān shàngwǔ tā zuò fēijī qù Zhōngguó.', 'Sáng mai anh ấy đi máy bay sang Trung Quốc.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '走', 'zǒu', 'Động từ', 'đi, rời khỏi', '现在六点了，我们走！', 'Xiànzài liù diǎn le, wǒmen zǒu!', 'Sáu giờ rồi, chúng ta đi thôi!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '走路', 'zǒulù', 'Động từ', 'đi bộ', '商店很近，我走路去买水果。', 'Shāngdiàn hěn jìn, wǒ zǒulù qù mǎi shuǐguǒ.', 'Cửa hàng rất gần, tôi đi bộ đi mua hoa quả.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '远', 'yuǎn', 'Tính từ', 'xa', '医院很远，坐出租车去！', 'Yīyuàn hěn yuǎn, zuò chūzūchē qù!', 'Bệnh viện rất xa, đi taxi tới nhé!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '近', 'jìn', 'Tính từ', 'gần', '图书馆很近，我走路去。', 'Túshūguǎn hěn jìn, wǒ zǒulù qù.', 'Thư viện rất gần, tôi đi bộ tới.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '快', 'kuài', 'Tính từ', 'nhanh', '坐飞机很快！', 'Zuò fēijī hěn kuài!', 'Đi máy bay rất nhanh!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '慢', 'màn', 'Tính từ', 'chậm', '走路有一点慢。', 'Zǒulù yǒu yìdiǎn màn.', 'Đi bộ hơi chậm một chút.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '一起', 'yìqǐ', 'Phó từ', 'cùng nhau', '我们一起去学校学习汉语！', 'Wǒmen yìqǐ qù xuéxiào xuéxí Hànyǔ!', 'Chúng ta cùng nhau đến trường học tiếng Hán nhé!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14), '给', 'gěi', 'Động từ / Giới từ', 'cho, tặng, đưa cho', '我给妈妈买了一杯热茶。', 'Wǒ gěi māma mǎi le yì bēi rè chá.', 'Tôi mua cho mẹ một cốc trà nóng.', 12),

    -- Lesson 15 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '周末', 'zhōumò', 'Danh từ', 'cuối tuần', '周末你常常去哪儿玩？', 'Zhōumò nǐ chángcháng qù nǎr wán?', 'Cuối tuần bạn thường đi đâu chơi?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '时候', 'shíhou', 'Danh từ', 'lúc, khi', '不忙的时候我常常看书。', 'Bù máng de shíhou wǒ chángcháng kànshū.', 'Lúc không bận tôi thường xuyên đọc sách.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '电影', 'diànyǐng', 'Danh từ', 'phim điện ảnh', '我们周末一起去看新电影！', 'Wǒmen zhōumò yìqǐ qù kàn xīn diànyǐng!', 'Cuối tuần chúng ta cùng đi xem phim mới nhé!', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '玩', 'wán', 'Động từ', 'chơi, đi chơi', '妹妹在前面玩。', 'Mèimei zài qiánmiàn wán.', 'Em gái đang chơi ở phía trước.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '常常', 'chángcháng', 'Phó từ', 'thường xuyên', '我常常在图书馆学习汉语。', 'Wǒ chángcháng zài túshūguǎn xuéxí Hànyǔ.', 'Tôi thường xuyên học tiếng Hán ở thư viện.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '新', 'xīn', 'Tính từ', 'mới', '这是我买的新电脑。', 'Zhè shì wǒ mǎi de xīn diànnǎo.', 'Đây là chiếc máy tính mới tôi mua.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '帮忙', 'bāngmáng', 'Động từ', 'giúp đỡ', '谢谢你今天帮忙！', 'Xièxie nǐ jīntiān bāngmáng!', 'Cảm ơn bạn hôm nay đã giúp đỡ!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '希望', 'xīwàng', 'Động từ', 'hy vọng, mong', '我希望明天天气很好。', 'Wǒ xīwàng míngtiān tiānqì hěn hǎo.', 'Tôi hy vọng ngày mai thời tiết thật đẹp.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '可以', 'kěyǐ', 'Động từ', 'có thể, được phép', '你可以给我读一下吗？', 'Nǐ kěyǐ gěi wǒ dú yíxià ma?', 'Bạn có thể đọc giúp tôi một chút được không?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '可是', 'kěshì', 'Liên từ', 'nhưng mà', '我想去玩，可是今天工作太忙了。', 'Wǒ xiǎng qù wán, kěshì jīntiān gōngzuò tài máng le.', 'Tôi muốn đi chơi, nhưng mà hôm nay công việc bận quá rồi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '最', 'zuì', 'Phó từ', 'nhất', '我最爱吃中国菜和苹果。', 'Wǒ zuì ài chī Zhōngguó cài hé píngguǒ.', 'Tôi thích ăn nhất là món Trung Quốc và táo.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15), '好看', 'hǎokàn', 'Tính từ', 'hay, đẹp', '这个新电影真好看！', 'Zhè gè xīn diànyǐng zhēn hǎokàn!', 'Bộ phim mới này hay thật đấy!', 12);

-- Build vocab_hanzi_map for Lessons 7-15
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HANYU_1A' AND l.lesson_number BETWEEN 7 AND 15
ON CONFLICT DO NOTHING;

-- Grammar points for Lessons 7-15 (2 per lesson = 18 grammar points)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    -- Lesson 7
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'Hỏi giá tiền và số lượng với 多少', '多少 + Danh từ？ / 多少钱？',
     'Dùng 多少 để hỏi số lượng trên 10 hoặc hỏi giá tiền (多少钱？). Đơn vị tiền tệ nói thường ngày là 块 (kuài).',
     '[{"zh":"苹果多少钱？","pinyin":"Píngguǒ duōshao qián?","vi":"Táo bao nhiêu tiền?"},{"zh":"三块钱。","pinyin":"Sān kuài qián.","vi":"Ba đồng."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'Động từ liên tiếp 去 + Hành động', 'Chủ ngữ + 去 (+ Địa điểm) + Động từ + Tân ngữ',
     'Dùng để diễn tả đi đâu đó để làm việc gì, không cần từ nối "để" ở giữa hai động từ.',
     '[{"zh":"我去买苹果。","pinyin":"Wǒ qù mǎi píngguǒ.","vi":"Tôi đi mua táo."},{"zh":"妈妈去买茶和米饭。","pinyin":"Māma qù mǎi chá hé mǐfàn.","vi":"Mẹ đi mua trà và cơm."}]'::jsonb, 2),

    -- Lesson 8
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'Cách nói Năm → Tháng → Ngày → Thứ', 'Số + 年 + Số + 月 + Số + 号 + 星期 + Số',
     'NGƯỢC hoàn toàn với tiếng Việt: tiếng Trung xếp đơn vị lớn trước, nhỏ sau (Năm -> Tháng -> Ngày).',
     '[{"zh":"今天五月六号，星期四。","pinyin":"Jīntiān wǔ yuè liù hào, xīngqīsì.","vi":"Hôm nay là ngày 6 tháng 5, thứ Năm."},{"zh":"昨天十月三号。","pinyin":"Zuótiān shí yuè sān hào.","vi":"Hôm qua là ngày 3 tháng 10."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'Vị trí trạng ngữ chỉ thời gian', 'Thời gian + Chủ ngữ + Động từ / Chủ ngữ + Thời gian + Động từ',
     'Từ chỉ thời gian (今天, 明天, 昨天) luôn đứng TRƯỚC động từ (có thể đứng đầu câu hoặc ngay sau chủ ngữ).',
     '[{"zh":"明天我去图书馆。","pinyin":"Míngtiān wǒ qù túshūguǎn.","vi":"Ngày mai tôi đi thư viện."},{"zh":"昨天我在家学习汉语。","pinyin":"Zuótiān wǒ zài jiā xuéxí Hànyǔ.","vi":"Hôm qua tôi học tiếng Hán ở nhà."}]'::jsonb, 2),

    -- Lesson 9
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'Cách nói giờ & phút với 点, 分, 半', 'Giờ + 点 + (Phút + 分 / 半)',
     'Dùng 点 cho giờ tròn, thêm 分 cho phút (nói tắt nửa giờ là 半). Buổi sáng/chiều đặt TRƯỚC giờ.',
     '[{"zh":"现在上午十点二十分。","pinyin":"Xiànzài shàngwǔ shí diǎn èrshí fēn.","vi":"Bây giờ là 10 giờ 20 sáng."},{"zh":"我们下午六点半回家。","pinyin":"Wǒmen xiàwǔ liù diǎn bàn huí jiā.","vi":"6 giờ rưỡi chiều chúng tôi về nhà."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'Động từ năng nguyện 想 (muốn) & 要 (cần/muốn)', 'Chủ ngữ + 想 / 要 + Động từ + Tân ngữ',
     '想 diễn tả dự định hoặc mong muốn nhẹ nhàng; 要 thể hiện ý muốn dứt khoát hoặc cần làm gì.',
     '[{"zh":"我想买苹果。","pinyin":"Wǒ xiǎng mǎi píngguǒ.","vi":"Tôi muốn mua táo."},{"zh":"我要回家看书。","pinyin":"Wǒ yào huí jiā kànshū.","vi":"Tôi cần về nhà đọc sách."}]'::jsonb, 2),

    -- Lesson 10
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'Cặp liên từ nhân quả 因为... 所以...', '因为 + Nguyên nhân，所以 + Kết quả',
     'Thường dùng trọn cặp 因为 (bởi vì)... 所以 (cho nên)... để liên kết câu phức rành mạch.',
     '[{"zh":"因为今天我不忙，所以去看朋友。","pinyin":"Yīnwèi jīntiān wǒ bù máng, suǒyǐ qù kàn péngyou.","vi":"Vì hôm nay tôi không bận nên đi thăm bạn."},{"zh":"因为没有钱，所以没买书。","pinyin":"Yīnwèi méiyǒu qián, suǒyǐ méi mǎi shū.","vi":"Vì không có tiền nên không mua sách."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'Phủ định quá khứ & sở hữu với 没 / 没有', 'Chủ ngữ + 没有 + Danh từ / Chủ ngữ + 没 + Động từ',
     'Dùng 没有 để phủ định 有 ("không có"), và dùng 没 trước động từ để phủ định hành động đã không xảy ra.',
     '[{"zh":"她没有汉语书。","pinyin":"Tā méiyǒu Hànyǔ shū.","vi":"Cô ấy không có sách tiếng Hán."},{"zh":"昨天我没去学校。","pinyin":"Zuótiān wǒ méi qù xuéxiào.","vi":"Hôm qua tôi không đi học."}]'::jsonb, 2),

    -- Lesson 11
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'Phân biệt 会 (biết do học) & 能 (có thể)', 'Chủ ngữ + 会 / 能 + Động từ',
     '会 chỉ kỹ năng học được (nói ngoại ngữ, nấu ăn); 能 chỉ khả năng hoặc điều kiện cho phép.',
     '[{"zh":"我会说汉语。","pinyin":"Wǒ huì shuō Hànyǔ.","vi":"Tôi biết nói tiếng Hán."},{"zh":"今天下午你能去学校吗？","pinyin":"Jīntiān xiàwǔ nǐ néng qù xuéxiào ma?","vi":"Chiều nay bạn có thể đến trường không?"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'Câu chuyển ý với 但是 (nhưng mà)', 'Mệnh đề 1，但是 + Mệnh đề 2',
     'Dùng 但是 ở đầu vế hai để nối hai ý đối lập một cách tự nhiên.',
     '[{"zh":"我会说汉语，但是不会写汉字。","pinyin":"Wǒ huì shuō Hànyǔ, dànshì bú huì xiě Hànzì.","vi":"Tôi biết nói tiếng Hán, nhưng chưa biết viết chữ Hán."},{"zh":"我想买水果，但是我没有钱。","pinyin":"Wǒ xiǎng mǎi shuǐguǒ, dànshì wǒ méiyǒu qián.","vi":"Tôi muốn mua hoa quả, nhưng tôi không có tiền."}]'::jsonb, 2),

    -- Lesson 12
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'Phương vị từ & Câu tồn tại với 有', 'Địa điểm / Vật + Phương vị từ (上面/下面/里面) + 有 + Danh từ',
     'Vị trí luôn đặt TRƯỚC động từ 有 ("ở chỗ A có B"). Phương vị từ đứng SAU danh từ.',
     '[{"zh":"桌子上面有电脑和手机。","pinyin":"Zhuōzi shàngmiàn yǒu diànnǎo hé shǒujī.","vi":"Trên bàn có máy tính và điện thoại."},{"zh":"杯子里面有茶。","pinyin":"Bēizi lǐmiàn yǒu chá.","vi":"Trong cốc có trà."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'Phân biệt 二 vs 两 & Lượng từ 个, 本', 'Số từ / 两 + Lượng từ (个, 本) + Danh từ',
     'Khi đếm số lượng (2 cái, 2 quyển) phải dùng 两 thay cho 二 và bắt buộc có lượng từ đứng trước danh từ.',
     '[{"zh":"我有两本汉语书。","pinyin":"Wǒ yǒu liǎng běn Hànyǔ shū.","vi":"Tôi có hai quyển sách tiếng Hán."},{"zh":"桌子上有三个苹果和两个杯子。","pinyin":"Zhuōzi shàng yǒu sān gè píngguǒ hé liǎng gè bēizi.","vi":"Trên bàn có ba quả táo và hai cái cốc."}]'::jsonb, 2),

    -- Lesson 13
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'Hỏi tình trạng với 怎么样 & Cảm thán 太...了 / 真', 'Chủ ngữ + 怎么样？ / 太 + Tính từ + 了！',
     'Dùng 怎么样 hỏi tính chất/tình hình ("thế nào"); dùng 太...了 hoặc 真 để nhấn mạnh cảm xúc.',
     '[{"zh":"今天天气怎么样？","pinyin":"Jīntiān tiānqì zěnmeyàng?","vi":"Thời tiết hôm nay thế nào?"},{"zh":"今天太冷了！苹果真大！","pinyin":"Jīntiān tài lěng le! Píngguǒ zhēn dà!","vi":"Hôm nay lạnh quá! Quả táo to thật!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'Bày tỏ quan điểm với 觉得 (cảm thấy)', 'Chủ ngữ + 觉得 + Nhận định / Mệnh đề',
     'Đưa ra cảm nhận chủ quan về thời tiết, độ khó hay một sự việc.',
     '[{"zh":"我觉得今天有点冷。","pinyin":"Wǒ juéde jīntiān yǒu diǎn lěng.","vi":"Tôi cảm thấy hôm nay hơi lạnh một chút."},{"zh":"我觉得说汉语不太难。","pinyin":"Wǒ juéde shuō Hànyǔ bú tài nán.","vi":"Tôi thấy nói tiếng Hán không khó lắm."}]'::jsonb, 2),

    -- Lesson 14
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'Cách thức di chuyển: 坐 / 走路 + 去 + Địa điểm', 'Chủ ngữ (+ 一起) + Phương tiện + 去 + Địa điểm',
     'Cụm chỉ phương tiện (坐车, 坐飞机, 走路) luôn đứng TRƯỚC động từ chính 去 / 回.',
     '[{"zh":"我们一起坐出租车去医院。","pinyin":"Wǒmen yìqǐ zuò chūzūchē qù yīyuàn.","vi":"Chúng ta cùng ngồi taxi đến bệnh viện."},{"zh":"学校很近，我走路去。","pinyin":"Xuéxiào hěn jìn, wǒ zǒulù qù.","vi":"Trường rất gần, tôi đi bộ tới."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'Giới từ 给 (làm gì cho ai)', 'Chủ ngữ + 给 + Người nhận + Động từ + Tân ngữ',
     'Khi làm hành động hướng tới ai, cụm "给 + Người nhận" đặt TRƯỚC động từ.',
     '[{"zh":"我给爸爸买苹果。","pinyin":"Wǒ gěi bàba mǎi píngguǒ.","vi":"Tôi mua táo cho bố."},{"zh":"她给我做中国菜。","pinyin":"Tā gěi wǒ zuò Zhōngguó cài.","vi":"Cô ấy nấu món Trung Quốc cho tôi."}]'::jsonb, 2),

    -- Lesson 15
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'Mệnh đề chỉ thời điểm với ...的时候', '(Mệnh đề / Thời gian) + 的时候，Chủ ngữ + ...',
     'Cụm ...的时候 đặt cuối vế phụ để chỉ mốc thời gian ("vào lúc...", "khi...").',
     '[{"zh":"不忙的时候我常常看电影。","pinyin":"Bù máng de shíhou wǒ chángcháng kàn diànyǐng.","vi":"Lúc không bận tôi thường xem phim."},{"zh":"下雨的时候我们坐车去学校。","pinyin":"Xiàyǔ de shíhou wǒmen zuòchē qù xuéxiào.","vi":"Lúc trời mưa chúng tôi đi xe đến trường."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'Diễn đạt mong muốn 希望 & xin phép 可以', 'Chủ ngữ + 希望 + ... / 可以 + Động từ + 吗？',
     '希望 dùng để nói kỳ vọng tích cực; 可以 dùng để hỏi phép hoặc khả năng thực hiện.',
     '[{"zh":"我希望周末和朋友一起看新电影。","pinyin":"Wǒ xīwàng zhōumò hé péngyou yìqǐ kàn xīn diànyǐng.","vi":"Tôi hy vọng cuối tuần cùng bạn xem phim mới."},{"zh":"我可以看你的新书吗？","pinyin":"Wǒ kěyǐ kàn nǐ de xīn shū ma?","vi":"Tôi có thể xem cuốn sách mới của bạn không?"}]'::jsonb, 2);

-- Insert full Exercises for Lessons 7-15
-- Each lesson: 5 REORDER (1..5), 3 CLOZE (10..12), 3 TRANSLATION (20..22), 2 SENTENCE_WRITE (25..26), 1 ESSAY (40)
-- Plus 2 PASSAGE_TRANSLATION (30..31) at Lessons 9, 12, 15
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- LESSON 7 (Allowed: L1-6 + 一 二 三 五 十 买 苹 果 多 少 钱 块)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi giá tiền của táo","tokens":["多少钱","苹果","请问"],"pinyin":"Qǐngwèn, píngguǒ duōshao qián?","meaningVi":"Xin hỏi táo bao nhiêu tiền?"}'::jsonb, '["请问苹果多少钱"]'::jsonb, '[]'::jsonb, 7, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mẹ đi mua táo và trà.","tokens":["苹果","去买","和茶","妈妈"],"pinyin":"Māma qù mǎi píngguǒ hé chá.","meaningVi":"Mẹ đi mua táo và trà."}'::jsonb, '["妈妈去买苹果和茶","妈妈去买茶和苹果"]'::jsonb, '[]'::jsonb, 7, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Sách tiếng Hán mười lăm đồng.","tokens":["十五块钱","汉语书"],"pinyin":"Hànyǔ shū shíwǔ kuài qián.","meaningVi":"Sách tiếng Hán mười lăm đồng."}'::jsonb, '["汉语书十五块钱"]'::jsonb, '[]'::jsonb, 7, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Bạn mua bao nhiêu táo?","tokens":["苹果","买","你","多少"],"pinyin":"Nǐ mǎi duōshao píngguǒ?","meaningVi":"Bạn mua bao nhiêu táo?"}'::jsonb, '["你买多少苹果"]'::jsonb, '[]'::jsonb, 7, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bố và em gái đều thích ăn táo.","tokens":["吃苹果","爸爸和妹妹","爱","都"],"pinyin":"Bàba hé mèimei dōu ài chī píngguǒ.","meaningVi":"Bố và em gái đều thích ăn táo."}'::jsonb, '["爸爸和妹妹都爱吃苹果"]'::jsonb, '[]'::jsonb, 7, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"请问，苹果____钱？","options":["多少","什么","哪","好"],"pinyin":"Qǐngwèn, píngguǒ duōshao qián?","meaningVi":"Xin hỏi táo bao nhiêu tiền?"}'::jsonb, '["多少"]'::jsonb, '[]'::jsonb, 7, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"汉语书十____钱。","options":["块","多少","爱","在"],"pinyin":"Hànyǔ shū shí kuài qián.","meaningVi":"Sách tiếng Hán mười đồng."}'::jsonb, '["块"]'::jsonb, '[]'::jsonb, 7, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"妈妈去____苹果和茶。","options":["买","吃","喝","读"],"pinyin":"Māma qù mǎi píngguǒ hé chá.","meaningVi":"Mẹ đi mua táo và trà."}'::jsonb, '["买"]'::jsonb, '[]'::jsonb, 7, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'TRANSLATION', 1, '{"meaningVi":"Xin hỏi táo bao nhiêu tiền? Ba đồng.","pinyin":"Qǐngwèn, píngguǒ duōshao qián? Sān kuài qián."}'::jsonb, '["请问苹果多少钱三块钱","苹果多少钱三块钱"]'::jsonb, '[]'::jsonb, 7, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'TRANSLATION', 1, '{"meaningVi":"Tôi đi mua sách tiếng Hán.","pinyin":"Wǒ qù mǎi Hànyǔ shū."}'::jsonb, '["我去买汉语书"]'::jsonb, '[]'::jsonb, 7, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'TRANSLATION', 2, '{"meaningVi":"Trà năm đồng, cơm mười hai đồng.","pinyin":"Chá wǔ kuài qián, mǐfàn shí èr kuài qián."}'::jsonb, '["茶五块钱米饭十二块钱"]'::jsonb, '[]'::jsonb, 7, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"请问，苹果多少钱？","pinyin":"Qǐngwèn, píngguǒ duōshao qián?","meaningVi":"Xin hỏi táo bao nhiêu tiền?","highlightVocab":["苹果","多少","钱"]}'::jsonb, '["请问苹果多少钱"]'::jsonb, '[]'::jsonb, 7, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我买苹果和汉语书。","pinyin":"Wǒ mǎi píngguǒ hé Hànyǔ shū.","meaningVi":"Tôi mua táo và sách tiếng Hán.","highlightVocab":["买","苹果","书"]}'::jsonb, '["我买苹果和汉语书"]'::jsonb, '[]'::jsonb, 7, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 7),
     'ESSAY', 2, '{"topicVi":"Viết đoạn hội thoại đi mua hàng (táo, trà, sách), hỏi giá tiền bằng 多少钱 và trả lời bằng 块钱.","requiredWords":["买","苹果","多少","钱","块","谢谢"],"grammarHints":["多少 + Danh từ / 多少钱？","Chủ ngữ + 去 + 买 + ..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 7, 40),

    -- =========================================================================
    -- LESSON 8 (Allowed: L1-7 + 今 天 明 昨 星 期 几 四 六 月 号 年)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Hôm nay là thứ mấy?","tokens":["几","今天","星期"],"pinyin":"Jīntiān xīngqī jǐ?","meaningVi":"Hôm nay là thứ mấy?"}'::jsonb, '["今天星期几"]'::jsonb, '[]'::jsonb, 8, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm nay là ngày 6 tháng 5.","tokens":["六号","五月","今天","是"],"pinyin":"Jīntiān shì wǔ yuè liù hào.","meaningVi":"Hôm nay là ngày 6 tháng 5."}'::jsonb, '["今天是五月六号","五月六号今天是"]'::jsonb, '[]'::jsonb, 8, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Ngày mai chúng tôi đi mua sách.","tokens":["去买书","我们","明天"],"pinyin":"Míngtiān wǒmen qù mǎi shū.","meaningVi":"Ngày mai chúng tôi đi mua sách."}'::jsonb, '["明天我们去买书","我们明天去买书"]'::jsonb, '[]'::jsonb, 8, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Hôm qua tôi học tiếng Hán ở nhà.","tokens":["学习汉语","在家","昨天","我"],"pinyin":"Zuótiān wǒ zài jiā xuéxí Hànyǔ.","meaningVi":"Hôm qua tôi học tiếng Hán ở nhà."}'::jsonb, '["昨天我在家学习汉语","我昨天在家学习汉语"]'::jsonb, '[]'::jsonb, 8, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Thứ Bảy chúng tôi đều đi thư viện.","tokens":["都去","星期六","图书馆","我们"],"pinyin":"Xīngqīliù wǒmen dōu qù túshūguǎn.","meaningVi":"Thứ Bảy chúng tôi đều đi thư viện."}'::jsonb, '["星期六我们都去图书馆","我们星期六都去图书馆"]'::jsonb, '[]'::jsonb, 8, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"今天____几？今天星期四。","options":["星期","月","号","年"],"pinyin":"Jīntiān xīngqī jǐ? Jīntiān xīngqīsì.","meaningVi":"Hôm nay thứ mấy? Hôm nay thứ Năm."}'::jsonb, '["星期"]'::jsonb, '[]'::jsonb, 8, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"明天是十月十五____。","options":["号","星期","天","块"],"pinyin":"Míngtiān shì shí yuè shíwǔ hào.","meaningVi":"Ngày mai là ngày 15 tháng 10."}'::jsonb, '["号"]'::jsonb, '[]'::jsonb, 8, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"____我去图书馆，今天在家学习。","options":["昨天","明天","明年","星期"],"pinyin":"Zuótiān wǒ qù túshūguǎn, jīntiān zài jiā xuéxí.","meaningVi":"Hôm qua tôi đi thư viện, hôm nay học ở nhà."}'::jsonb, '["昨天"]'::jsonb, '[]'::jsonb, 8, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'TRANSLATION', 1, '{"meaningVi":"Hôm nay là thứ mấy? Hôm nay là thứ Năm.","pinyin":"Jīntiān xīngqī jǐ? Jīntiān xīngqīsì."}'::jsonb, '["今天星期几今天星期四"]'::jsonb, '[]'::jsonb, 8, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'TRANSLATION', 2, '{"meaningVi":"Ngày mai ngày 6 tháng 5, tôi đi thư viện đọc sách.","pinyin":"Míngtiān wǔ yuè liù hào, wǒ qù túshūguǎn dúshū."}'::jsonb, '["明天五月六号我去图书馆读书"]'::jsonb, '[]'::jsonb, 8, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'TRANSLATION', 2, '{"meaningVi":"Năm nay tôi học tiếng Hán ở Việt Nam.","pinyin":"Jīnnián wǒ zài Yuènán xuéxí Hànyǔ."}'::jsonb, '["今年我在越南学习汉语"]'::jsonb, '[]'::jsonb, 8, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"今天星期几？","pinyin":"Jīntiān xīngqī jǐ?","meaningVi":"Hôm nay là thứ mấy?","highlightVocab":["今天","星期","几"]}'::jsonb, '["今天星期几"]'::jsonb, '[]'::jsonb, 8, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"明天五月六号我去图书馆。","pinyin":"Míngtiān wǔ yuè liù hào wǒ qù túshūguǎn.","meaningVi":"Ngày mai ngày 6 tháng 5 tôi đi thư viện.","highlightVocab":["明天","月","号"]}'::jsonb, '["明天五月六号我去图书馆"]'::jsonb, '[]'::jsonb, 8, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 8),
     'ESSAY', 2, '{"topicVi":"Kể lại lịch trình hôm qua, hôm nay và ngày mai của bạn (dùng đúng thứ tự Năm-Tháng-Ngày-Thứ).","requiredWords":["今天","明天","昨天","星期","月","号"],"grammarHints":["Năm + 年 + Tháng + 月 + Ngày + 号","Thời gian + Chủ ngữ + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 8, 40),

    -- =========================================================================
    -- LESSON 9 (Allowed: L1-8 + 现 点 分 半 上 下 午 想 要 回 看) + PASSAGE MILESTONE 3
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Bây giờ là mấy giờ?","tokens":["几点","现在"],"pinyin":"Xiànzài jǐ diǎn?","meaningVi":"Bây giờ là mấy giờ?"}'::jsonb, '["现在几点"]'::jsonb, '[]'::jsonb, 9, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bây giờ là 10 giờ 20 sáng.","tokens":["二十分","上午","现在","十点"],"pinyin":"Xiànzài shàngwǔ shí diǎn èrshí fēn.","meaningVi":"Bây giờ là 10 giờ 20 sáng."}'::jsonb, '["现在上午十点二十分","上午现在十点二十分"]'::jsonb, '[]'::jsonb, 9, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sáng nay tôi muốn đi thư viện đọc sách.","tokens":["看书","我想去","图书馆","今天上午"],"pinyin":"Jīntiān shàngwǔ wǒ xiǎng qù túshūguǎn kànshū.","meaningVi":"Sáng nay tôi muốn đi thư viện đọc sách."}'::jsonb, '["今天上午我想去图书馆看书","我想今天上午去图书馆看书"]'::jsonb, '[]'::jsonb, 9, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: 4 giờ rưỡi chiều anh ấy về nhà.","tokens":["回家","四点半","他","下午"],"pinyin":"Xiàwǔ sì diǎn bàn tā huí jiā.","meaningVi":"4 giờ rưỡi chiều anh ấy về nhà."}'::jsonb, '["下午四点半他回家","他下午四点半回家"]'::jsonb, '[]'::jsonb, 9, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Ngày mai tôi muốn đi thăm bạn tốt của tôi.","tokens":["好朋友","明天","看我的","我要去"],"pinyin":"Míngtiān wǒ yào qù kàn wǒ de hǎo péngyou.","meaningVi":"Ngày mai tôi muốn đi thăm bạn tốt của tôi."}'::jsonb, '["明天我要去看我的好朋友","我要明天去看我的好朋友"]'::jsonb, '[]'::jsonb, 9, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"____几点？现在五点半。","options":["现在","今天","上午","明天"],"pinyin":"Xiànzài jǐ diǎn? Xiànzài wǔ diǎn bàn.","meaningVi":"Bây giờ mấy giờ? Bây giờ năm giờ rưỡi."}'::jsonb, '["现在"]'::jsonb, '[]'::jsonb, 9, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"今天下午五点，我____家吃饭。","options":["回","看","要","在"],"pinyin":"Jīntiān xiàwǔ wǔ diǎn, wǒ huí jiā chīfàn.","meaningVi":"Năm giờ chiều nay tôi về nhà ăn cơm."}'::jsonb, '["回"]'::jsonb, '[]'::jsonb, 9, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"我____买苹果，多少钱？","options":["想","看","回","点"],"pinyin":"Wǒ xiǎng mǎi píngguǒ, duōshao qián?","meaningVi":"Tôi muốn mua táo, bao nhiêu tiền?"}'::jsonb, '["想","要"]'::jsonb, '[]'::jsonb, 9, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'TRANSLATION', 1, '{"meaningVi":"Bây giờ là mấy giờ? Bây giờ là 6 giờ rưỡi.","pinyin":"Xiànzài jǐ diǎn? Xiànzài liù diǎn bàn."}'::jsonb, '["现在几点现在六点半"]'::jsonb, '[]'::jsonb, 9, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'TRANSLATION', 2, '{"meaningVi":"Chiều mai tôi muốn đi thư viện đọc sách.","pinyin":"Míngtiān xiàwǔ wǒ xiǎng qù túshūguǎn kànshū."}'::jsonb, '["明天下午我想去图书馆看书","明天下午我想去图书馆读书"]'::jsonb, '[]'::jsonb, 9, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'TRANSLATION', 2, '{"meaningVi":"Mấy giờ bạn về nhà ăn cơm?","pinyin":"Nǐ jǐ diǎn huí jiā chī mǐfàn?"}'::jsonb, '["你几点回家吃米饭","你几点回家吃饭"]'::jsonb, '[]'::jsonb, 9, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"现在几点？现在十点半。","pinyin":"Xiànzài jǐ diǎn? Xiànzài shí diǎn bàn.","meaningVi":"Bây giờ mấy giờ? Bây giờ mười giờ rưỡi.","highlightVocab":["现在","点","半"]}'::jsonb, '["现在几点现在十点半"]'::jsonb, '[]'::jsonb, 9, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"今天下午五点我回家。","pinyin":"Jīntiān xiàwǔ wǔ diǎn wǒ huí jiā.","meaningVi":"Năm giờ chiều nay tôi về nhà.","highlightVocab":["下午","点","回"]}'::jsonb, '["今天下午五点我回家"]'::jsonb, '[]'::jsonb, 9, 26),

    -- Lesson 9 Cumulative Reading Passage 1 (Bài 1-9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Đi mua sắm & Lịch trình trong ngày",
       "milestoneLabel": "Tổng hợp sau Bài 9 (Phạm vi Bài 1–9)",
       "passageZh": "今天是五月六号，星期四。现在上午十点半，我妈妈在买苹果和茶。苹果三块钱，茶五块钱。今天下午四点我想去图书馆看汉语书，五点半回家吃米饭。明天星期五，你去图书馆看书吗？",
       "passagePinyin": "Jīntiān shì wǔ yuè liù hào, xīngqīsì. Xiànzài shàngwǔ shí diǎn bàn, wǒ māma zài mǎi píngguǒ hé chá. Píngguǒ sān kuài qián, chá wǔ kuài qián. Jīntiān xiàwǔ sì diǎn wǒ xiǎng qù túshūguǎn kàn Hànyǔ shū, wǔ diǎn bàn huí jiā chī mǐfàn. Míngtiān xīngqīwǔ, nǐ qù túshūguǎn kànshū ma?",
       "referenceVi": "Hôm nay là ngày 6 tháng 5, thứ Năm. Bây giờ là 10 giờ rưỡi sáng, mẹ tôi đang mua táo và trà. Táo ba đồng, trà năm đồng. 4 giờ chiều nay tôi muốn đi thư viện đọc sách tiếng Hán, 5 giờ rưỡi về nhà ăn cơm. Ngày mai là thứ Sáu, bạn có đi thư viện đọc sách không?",
       "keyPointsVi": ["Hôm nay ngày 6 tháng 5 thứ Năm", "10 giờ rưỡi sáng mẹ đang mua táo và trà", "Táo ba đồng, trà năm đồng", "4 giờ chiều muốn đi thư viện đọc sách tiếng Hán", "5 giờ rưỡi về nhà ăn cơm", "Ngày mai thứ Sáu hỏi bạn có đi thư viện không"],
       "vocabFocus": ["今天", "五月六号", "星期四", "现在", "上午", "买", "块钱", "下午", "想", "回"],
       "sentencePairs": [
         {"zh": "今天是五月六号，星期四。", "pinyin": "Jīntiān shì wǔ yuè liù hào, xīngqīsì.", "vi": "Hôm nay là ngày 6 tháng 5, thứ Năm."},
         {"zh": "现在上午十点半，我妈妈在买苹果和茶。", "pinyin": "Xiànzài shàngwǔ shí diǎn bàn, wǒ māma zài mǎi píngguǒ hé chá.", "vi": "Bây giờ là 10 giờ rưỡi sáng, mẹ tôi đang mua táo và trà."},
         {"zh": "苹果三块钱，茶五块钱。", "pinyin": "Píngguǒ sān kuài qián, chá wǔ kuài qián.", "vi": "Táo ba đồng, trà năm đồng."},
         {"zh": "今天下午四点我想去图书馆看汉语书，五点半回家吃米饭。", "pinyin": "Jīntiān xiàwǔ sì diǎn wǒ xiǎng qù túshūguǎn kàn Hànyǔ shū, wǔ diǎn bàn huí jiā chī mǐfàn.", "vi": "4 giờ chiều nay tôi muốn đi thư viện đọc sách tiếng Hán, 5 giờ rưỡi về nhà ăn cơm."},
         {"zh": "明天星期五，你去图书馆看书吗？", "pinyin": "Míngtiān xīngqīwǔ, nǐ qù túshūguǎn kànshū ma?", "vi": "Ngày mai thứ Sáu, bạn có đi thư viện đọc sách không?"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 9, 30),

    -- Lesson 9 Cumulative Reading Passage 2 (Bài 1-9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Thăm bạn & Mua sách tiếng Hán",
       "milestoneLabel": "Tổng hợp sau Bài 9 (Phạm vi Bài 1–9)",
       "passageZh": "昨天是星期三，我在家写汉字。我的哥哥也是学生，明天上午十点二十分他要去看他的好朋友。今天下午三点我要去买汉语书，书十五块钱。我不喝茶，我要买苹果回家和妹妹吃。",
       "passagePinyin": "Zuótiān shì xīngqīsān, wǒ zài jiā xiě Hànzì. Wǒ de gēge yě shì xuésheng, míngtiān shàngwǔ shí diǎn èrshí fēn tā yào qù kàn tā de hǎo péngyou. Jīntiān xiàwǔ sān diǎn wǒ yào qù mǎi Hànyǔ shū, shū shíwǔ kuài qián. Wǒ bù hē chá, wǒ yào mǎi píngguǒ huí jiā hé mèimei chī.",
       "referenceVi": "Hôm qua là thứ Tư, tôi viết chữ Hán ở nhà. Anh trai tôi cũng là học sinh, 10 giờ 20 sáng mai anh ấy sẽ đi thăm bạn tốt của anh ấy. 3 giờ chiều nay tôi muốn đi mua sách tiếng Hán, sách giá mười lăm đồng. Tôi không uống trà, tôi muốn mua táo về nhà ăn cùng em gái.",
       "keyPointsVi": ["Hôm qua thứ Tư viết chữ Hán ở nhà", "Anh trai là học sinh, 10 giờ 20 sáng mai đi thăm bạn tốt", "3 giờ chiều nay đi mua sách tiếng Hán giá 15 đồng", "Không uống trà, mua táo về nhà ăn với em gái"],
       "vocabFocus": ["昨天", "星期三", "明天", "上午", "点", "分", "要", "看", "块钱", "回家"],
       "sentencePairs": [
         {"zh": "昨天是星期三，我在家写汉字。", "pinyin": "Zuótiān shì xīngqīsān, wǒ zài jiā xiě Hànzì.", "vi": "Hôm qua là thứ Tư, tôi viết chữ Hán ở nhà."},
         {"zh": "我的哥哥也是学生，明天上午十点二十分他要去看他的好朋友。", "pinyin": "Wǒ de gēge yě shì xuésheng, míngtiān shàngwǔ shí diǎn èrshí fēn tā yào qù kàn tā de hǎo péngyou.", "vi": "Anh trai tôi cũng là học sinh, 10 giờ 20 sáng mai anh ấy đi thăm bạn tốt của anh ấy."},
         {"zh": "今天下午三点我要去买汉语书，书十五块钱。", "pinyin": "Jīntiān xiàwǔ sān diǎn wǒ yào qù mǎi Hànyǔ shū, shū shíwǔ kuài qián.", "vi": "3 giờ chiều nay tôi muốn đi mua sách tiếng Hán, sách mười lăm đồng."},
         {"zh": "我不喝茶，我要买苹果回家和妹妹吃。", "pinyin": "Wǒ bù hē chá, wǒ yào mǎi píngguǒ huí jiā hé mèimei chī.", "vi": "Tôi không uống trà, tôi muốn mua táo về nhà ăn cùng em gái."}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 9, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 9),
     'ESSAY', 2, '{"topicVi":"Kể về thời gian biểu trong ngày của bạn (mấy giờ sáng/chiều đi đâu, muốn mua gì, mấy giờ về nhà).","requiredWords":["现在","上午","下午","点","半","想","回"],"grammarHints":["Giờ + 点 + Phút + 分 / 半","Chủ ngữ + 想 / 要 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 9, 40),

    -- =========================================================================
    -- LESSON 10 (Allowed: L1-9 + 她 校 工 作 医 院 商 店 因 为 所 以 没 那)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cô ấy làm việc ở trường học.","tokens":["工作","在","她","学校"],"pinyin":"Tā zài xuéxiào gōngzuò.","meaningVi":"Cô ấy làm việc ở trường học."}'::jsonb, '["她在学校工作"]'::jsonb, '[]'::jsonb, 10, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bố và mẹ đều làm việc ở bệnh viện.","tokens":["在医院","爸爸和妈妈","工作","都"],"pinyin":"Bàba hé māma dōu zài yīyuàn gōngzuò.","meaningVi":"Bố và mẹ đều làm việc ở bệnh viện."}'::jsonb, '["爸爸和妈妈都在医院工作"]'::jsonb, '[]'::jsonb, 10, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Vì hôm nay tôi không bận nên đi cửa hàng mua táo.","tokens":["所以去商店买苹果","因为今天","我不忙"],"pinyin":"Yīnwèi jīntiān wǒ bù máng, suǒyǐ qù shāngdiàn mǎi píngguǒ.","meaningVi":"Vì hôm nay tôi không bận nên đi cửa hàng mua táo."}'::jsonb, '["因为今天我不忙所以去商店买苹果"]'::jsonb, '[]'::jsonb, 10, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm qua cô ấy không đi trường học.","tokens":["学校","没去","她","昨天"],"pinyin":"Zuótiān tā méi qù xuéxiào.","meaningVi":"Hôm qua cô ấy không đi trường học."}'::jsonb, '["昨天她没去学校","她昨天没去学校"]'::jsonb, '[]'::jsonb, 10, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Vì anh ấy không có tiền nên không mua sách.","tokens":["没买书","没有钱","所以","因为他"],"pinyin":"Yīnwèi tā méiyǒu qián, suǒyǐ méi mǎi shū.","meaningVi":"Vì anh ấy không có tiền nên không mua sách."}'::jsonb, '["因为他没有钱所以没买书"]'::jsonb, '[]'::jsonb, 10, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"____今天很忙，所以我没去图书馆。","options":["因为","所以","没有","什么"],"pinyin":"Yīnwèi jīntiān hěn máng, suǒyǐ wǒ méi qù túshūguǎn.","meaningVi":"Bởi vì hôm nay rất bận nên tôi không đi thư viện."}'::jsonb, '["因为"]'::jsonb, '[]'::jsonb, 10, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"妈妈是医生，她在____工作。","options":["医院","商店","图书馆","学校"],"pinyin":"Māma shì yīshēng, tā zài yīyuàn gōngzuò.","meaningVi":"Mẹ là bác sĩ, mẹ làm việc ở bệnh viện."}'::jsonb, '["医院"]'::jsonb, '[]'::jsonb, 10, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"我现在____钱，明天再去商店买。","options":["没有","不是","不要","不忙"],"pinyin":"Wǒ xiànzài méiyǒu qián...","meaningVi":"Bây giờ tôi không có tiền, ngày mai mới đi cửa hàng mua."}'::jsonb, '["没有"]'::jsonb, '[]'::jsonb, 10, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'TRANSLATION', 1, '{"meaningVi":"Chị ấy là bác sĩ, chị ấy làm việc ở bệnh viện.","pinyin":"Tā shì yīshēng, tā zài yīyuàn gōngzuò."}'::jsonb, '["她是医生她在医院工作"]'::jsonb, '[]'::jsonb, 10, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'TRANSLATION', 2, '{"meaningVi":"Bởi vì hôm nay không bận nên tôi đi cửa hàng mua táo.","pinyin":"Yīnwèi jīntiān bù máng, suǒyǐ wǒ qù shāngdiàn mǎi píngguǒ."}'::jsonb, '["因为今天不忙所以我去商店买苹果","因为今天我不忙所以我去商店买苹果"]'::jsonb, '[]'::jsonb, 10, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'TRANSLATION', 2, '{"meaningVi":"Hôm qua cô ấy không đi làm, cô ấy ở nhà đọc sách.","pinyin":"Zuótiān tā méi qù gōngzuò, tā zài jiā kànshū."}'::jsonb, '["昨天她没去工作她在家看书","昨天她没去工作她在家读书"]'::jsonb, '[]'::jsonb, 10, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"她在医院工作，她也是医生。","pinyin":"Tā zài yīyuàn gōngzuò, tā yě shì yīshēng.","meaningVi":"Cô ấy làm việc ở bệnh viện, cô ấy cũng là bác sĩ.","highlightVocab":["她","医院","工作","医生"]}'::jsonb, '["她在医院工作她也是医生"]'::jsonb, '[]'::jsonb, 10, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"因为今天很忙，所以我没去学校。","pinyin":"Yīnwèi jīntiān hěn máng, suǒyǐ wǒ méi qù xuéxiào.","meaningVi":"Bởi vì hôm nay rất bận nên tôi không đến trường.","highlightVocab":["因为","所以","没","学校"]}'::jsonb, '["因为今天很忙所以我没去学校"]'::jsonb, '[]'::jsonb, 10, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 10),
     'ESSAY', 2, '{"topicVi":"Giới thiệu nơi làm việc của các thành viên trong gia đình/bạn bè và dùng cặp 因为...所以... để nêu lý do.","requiredWords":["学校","工作","医院","商店","因为","所以","没有"],"grammarHints":["因为..., 所以...","没有 + Danh từ / 没 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 10, 40),

    -- =========================================================================
    -- LESSON 11 (Allowed: L1-10 + 会 能 说 听 话 做 菜 水 英 儿 但)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bạn biết nói tiếng Hán không?","tokens":["汉语","说","会","你","吗"],"pinyin":"Nǐ huì shuō Hànyǔ ma?","meaningVi":"Bạn biết nói tiếng Hán không?"}'::jsonb, '["你会说汉语吗"]'::jsonb, '[]'::jsonb, 11, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi muốn uống nước và ăn hoa quả.","tokens":["和吃水果","想","我","喝水"],"pinyin":"Wǒ xiǎng hē shuǐ hé chī shuǐguǒ.","meaningVi":"Tôi muốn uống nước và ăn hoa quả."}'::jsonb, '["我想喝水和吃水果"]'::jsonb, '[]'::jsonb, 11, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Cô ấy biết nói tiếng Hán nhưng không biết viết chữ Hán.","tokens":["不会写汉字","会说汉语","她","但是"],"pinyin":"Tā huì shuō Hànyǔ, dànshì bú huì xiě Hànzì.","meaningVi":"Cô ấy biết nói tiếng Hán nhưng không biết viết chữ Hán."}'::jsonb, '["她会说汉语但是不会写汉字"]'::jsonb, '[]'::jsonb, 11, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Ngày mai bạn đi đâu đấy?","tokens":["哪儿","去","明天","你"],"pinyin":"Míngtiān nǐ qù nǎr?","meaningVi":"Ngày mai bạn đi đâu?"}'::jsonb, '["明天你去哪儿","你明天去哪儿"]'::jsonb, '[]'::jsonb, 11, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Mẹ rất biết nấu món ăn Trung Quốc.","tokens":["中国菜","做","很会","妈妈"],"pinyin":"Māma hěn huì zuò Zhōngguó cài.","meaningVi":"Mẹ rất biết nấu món ăn Trung Quốc."}'::jsonb, '["妈妈很会做中国菜"]'::jsonb, '[]'::jsonb, 11, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"我会说汉语，____不会写汉字。","options":["但是","因为","所以","哪儿"],"pinyin":"Wǒ huì shuō Hànyǔ, dànshì bú huì xiě Hànzì.","meaningVi":"Tôi biết nói tiếng Hán, nhưng không biết viết chữ Hán."}'::jsonb, '["但是"]'::jsonb, '[]'::jsonb, 11, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"今天下午你____去商店买水果吗？","options":["能","说","听","做"],"pinyin":"Jīntiān xiàwǔ nǐ néng qù shāngdiàn mǎi shuǐguǒ ma?","meaningVi":"Chiều nay bạn có thể đi cửa hàng mua hoa quả không?"}'::jsonb, '["能","要","想"]'::jsonb, '[]'::jsonb, 11, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"请问，图书馆在____？","options":["哪儿","什么","多少","请问"],"pinyin":"Qǐngwèn, túshūguǎn zài nǎr?","meaningVi":"Xin hỏi thư viện ở đâu?"}'::jsonb, '["哪儿"]'::jsonb, '[]'::jsonb, 11, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'TRANSLATION', 1, '{"meaningVi":"Anh ấy biết nói tiếng Anh, cũng biết nói tiếng Hán.","pinyin":"Tā huì shuō Yīngyǔ, yě huì shuō Hànyǔ."}'::jsonb, '["他会说英语也会说汉语"]'::jsonb, '[]'::jsonb, 11, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'TRANSLATION', 2, '{"meaningVi":"Mẹ biết nấu món Trung Quốc, nhưng tôi không biết nấu ăn.","pinyin":"Māma huì zuò Zhōngguó cài, dànshì wǒ bú huì zuòcài."}'::jsonb, '["妈妈会做中国菜但是我不会做菜","妈妈会做中国菜但是我不会做"]'::jsonb, '[]'::jsonb, 11, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'TRANSLATION', 2, '{"meaningVi":"Xin hỏi bạn đi đâu đấy? Tôi đi cửa hàng mua hoa quả và nước.","pinyin":"Qǐngwèn nǐ qù nǎr? Wǒ qù shāngdiàn mǎi shuǐguǒ hé shuǐ."}'::jsonb, '["请问你去哪儿我去商店买水果和水","你去哪儿我去商店买水果和水"]'::jsonb, '[]'::jsonb, 11, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我会说汉语，但是不会做菜。","pinyin":"Wǒ huì shuō Hànyǔ, dànshì bú huì zuòcài.","meaningVi":"Tôi biết nói tiếng Hán, nhưng không biết nấu ăn.","highlightVocab":["会","说","但是","做菜"]}'::jsonb, '["我会说汉语但是不会做菜"]'::jsonb, '[]'::jsonb, 11, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"今天下午你去哪儿买水果？","pinyin":"Jīntiān xiàwǔ nǐ qù nǎr mǎi shuǐguǒ?","meaningVi":"Chiều nay bạn đi đâu mua hoa quả?","highlightVocab":["哪儿","水果"]}'::jsonb, '["今天下午你去哪儿买水果"]'::jsonb, '[]'::jsonb, 11, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 11),
     'ESSAY', 2, '{"topicVi":"Nói về những kỹ năng bạn biết và chưa biết (nói tiếng Hán, tiếng Anh, nấu ăn, đọc viết) dùng 会, 能 và 但是.","requiredWords":["会","能","说","做菜","英语","但是","哪儿"],"grammarHints":["Chủ ngữ + 会 / 不会 + Động từ","Mệnh đề 1, 但是 Mệnh đề 2"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 11, 40),

    -- =========================================================================
    -- LESSON 12 (Allowed: L1-11 + 里 前 面 后 桌 子 椅 电 脑 手 机 杯 本 个 两) + PASSAGE MILESTONE 4
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Trên bàn có máy tính và điện thoại.","tokens":["和手机","有电脑","上面","桌子"],"pinyin":"Zhuōzi shàngmiàn yǒu diànnǎo hé shǒujī.","meaningVi":"Trên bàn có máy tính và điện thoại."}'::jsonb, '["桌子上面有电脑和手机","桌子上面有手机和电脑"]'::jsonb, '[]'::jsonb, 12, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi có hai quyển sách tiếng Hán.","tokens":["汉语书","有","两本","我"],"pinyin":"Wǒ yǒu liǎng běn Hànyǔ shū.","meaningVi":"Tôi có hai quyển sách tiếng Hán."}'::jsonb, '["我有两本汉语书"]'::jsonb, '[]'::jsonb, 12, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Phía trước cửa hàng là trường học.","tokens":["学校","是","前面","商店"],"pinyin":"Shāngdiàn qiánmiàn shì xuéxiào.","meaningVi":"Phía trước cửa hàng là trường học."}'::jsonb, '["商店前面是学校"]'::jsonb, '[]'::jsonb, 12, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Trong cốc có nước và trà.","tokens":["和水","有茶","杯子","里面"],"pinyin":"Bēizi lǐmiàn yǒu chá hé shuǐ.","meaningVi":"Trong cốc có trà và nước."}'::jsonb, '["杯子里面有茶和水","杯子里面有水和茶"]'::jsonb, '[]'::jsonb, 12, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Phía sau thư viện có hai cái ghế.","tokens":["有两个椅子","后面","图书馆"],"pinyin":"Túshūguǎn hòumiàn yǒu liǎng gè yǐzi.","meaningVi":"Phía sau thư viện có hai cái ghế."}'::jsonb, '["图书馆后面有两个椅子"]'::jsonb, '[]'::jsonb, 12, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"我有____本汉语书和三个苹果。","options":["两","二","个","子"],"pinyin":"Wǒ yǒu liǎng běn Hànyǔ shū hé sān gè píngguǒ.","meaningVi":"Tôi có hai quyển sách tiếng Hán và ba quả táo."}'::jsonb, '["两"]'::jsonb, '[]'::jsonb, 12, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"桌子____面有我的手机和杯子。","options":["上","本","两","个"],"pinyin":"Zhuōzi shàngmiàn yǒu wǒ de shǒujī hé bēizi.","meaningVi":"Trên bàn có điện thoại và cái cốc của tôi."}'::jsonb, '["上","下"]'::jsonb, '[]'::jsonb, 12, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"学校____有图书馆和商店。","options":["里面","多少","汉语","什么"],"pinyin":"Xuéxiào lǐmiàn yǒu túshūguǎn hé shāngdiàn.","meaningVi":"Bên trong trường học có thư viện và cửa hàng."}'::jsonb, '["里面","前面","后面"]'::jsonb, '[]'::jsonb, 12, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'TRANSLATION', 1, '{"meaningVi":"Trên bàn có một cái máy tính và ba cái cốc.","pinyin":"Zhuōzi shàngmiàn yǒu yí gè diànnǎo hé sān gè bēizi."}'::jsonb, '["桌子上面有一个电脑和三个杯子","桌子上有一个电脑和三个杯子"]'::jsonb, '[]'::jsonb, 12, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'TRANSLATION', 2, '{"meaningVi":"Bên trong thư viện có hai quyển sách tiếng Anh.","pinyin":"Túshūguǎn lǐmiàn yǒu liǎng běn Yīngyǔ shū."}'::jsonb, '["图书馆里面有两本英语书"]'::jsonb, '[]'::jsonb, 12, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'TRANSLATION', 2, '{"meaningVi":"Phía trước bệnh viện là cửa hàng hoa quả.","pinyin":"Yīyuàn qiánmiàn shì shuǐguǒ shāngdiàn."}'::jsonb, '["医院前面是水果商店","医院前面是水果店"]'::jsonb, '[]'::jsonb, 12, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"桌子上面有两本汉语书。","pinyin":"Zhuōzi shàngmiàn yǒu liǎng běn Hànyǔ shū.","meaningVi":"Trên bàn có hai quyển sách tiếng Hán.","highlightVocab":["桌子","两","本"]}'::jsonb, '["桌子上面有两本汉语书"]'::jsonb, '[]'::jsonb, 12, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"学校前面有商店，里面有电脑。","pinyin":"Xuéxiào qiánmiàn yǒu shāngdiàn, lǐmiàn yǒu diànnǎo.","meaningVi":"Phía trước trường có cửa hàng, bên trong có máy tính.","highlightVocab":["前面","里面","电脑"]}'::jsonb, '["学校前面有商店里面有电脑"]'::jsonb, '[]'::jsonb, 12, 26),

    -- Lesson 12 Cumulative Reading Passage 1 (Bài 1-12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Góc học tập & Đồ dùng trong nhà",
       "milestoneLabel": "Tổng hợp sau Bài 12 (Phạm vi Bài 1–12)",
       "passageZh": "这是我的家。我妈妈是医生，她在医院工作。我家桌子上面有一个电脑、两本汉语书和两个杯子。一个杯子里面有茶，一个里面有水。桌子下面有两个椅子，但是没有水果。因为今天没有水果，所以我下午想去商店买五个苹果！",
       "passagePinyin": "Zhè shì wǒ de jiā. Wǒ māma shì yīshēng, tā zài yīyuàn gōngzuò. Wǒ jiā zhuōzi shàngmiàn yǒu yí gè diànnǎo, liǎng běn Hànyǔ shū hé liǎng gè bēizi. Yí gè bēizi lǐmiàn yǒu chá, yí gè lǐmiàn yǒu shuǐ. Zhuōzi xiàmiàn yǒu liǎng gè yǐzi, dànshì méiyǒu shuǐguǒ. Yīnwèi jīntiān méiyǒu shuǐguǒ, suǒyǐ wǒ xiàwǔ xiǎng qù shāngdiàn mǎi wǔ gè píngguǒ!",
       "referenceVi": "Đây là nhà của tôi. Mẹ tôi là bác sĩ, mẹ làm việc ở bệnh viện. Trên bàn nhà tôi có một chiếc máy tính, hai quyển sách tiếng Hán và hai cái cốc. Một cái cốc bên trong có trà, một cái bên trong có nước. Dưới bàn có hai cái ghế, nhưng không có hoa quả. Bởi vì hôm nay không có hoa quả nên chiều nay tôi muốn đi cửa hàng mua năm quả táo!",
       "keyPointsVi": ["Mẹ là bác sĩ làm việc ở bệnh viện", "Trên bàn có một máy tính, hai sách tiếng Hán, hai cái cốc", "Một cốc có trà, một cốc có nước", "Dưới bàn có hai cái ghế nhưng không có hoa quả", "Vì không có hoa quả nên chiều đi cửa hàng mua năm quả táo"],
       "vocabFocus": ["医院", "工作", "桌子", "里面", "电脑", "两本", "杯子", "椅子", "因为...所以", "但是"],
       "sentencePairs": [
         {"zh": "这是我的家。我妈妈是医生，她在医院工作。", "pinyin": "Zhè shì wǒ de jiā. Wǒ māma shì yīshēng, tā zài yīyuàn gōngzuò.", "vi": "Đây là nhà của tôi. Mẹ tôi là bác sĩ, mẹ làm việc ở bệnh viện."},
         {"zh": "我家桌子上面有一个电脑、两本汉语书和两个杯子。", "pinyin": "Wǒ jiā zhuōzi shàngmiàn yǒu yí gè diànnǎo, liǎng běn Hànyǔ shū hé liǎng gè bēizi.", "vi": "Trên bàn nhà tôi có một chiếc máy tính, hai quyển sách tiếng Hán và hai cái cốc."},
         {"zh": "一个杯子里面有茶，一个里面有水。", "pinyin": "Yí gè bēizi lǐmiàn yǒu chá, yí gè lǐmiàn yǒu shuǐ.", "vi": "Một cái cốc bên trong có trà, một cái bên trong có nước."},
         {"zh": "桌子下面有两个椅子，但是没有水果。", "pinyin": "Zhuōzi xiàmiàn yǒu liǎng gè yǐzi, dànshì méiyǒu shuǐguǒ.", "vi": "Dưới bàn có hai cái ghế, nhưng không có hoa quả."},
         {"zh": "因为今天没有水果，所以我下午想去商店买五个苹果！", "pinyin": "Yīnwèi jīntiān méiyǒu shuǐguǒ, suǒyǐ wǒ xiàwǔ xiǎng qù shāngdiàn mǎi wǔ gè píngguǒ!", "vi": "Bởi vì hôm nay không có hoa quả nên chiều nay tôi muốn đi cửa hàng mua năm quả táo!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 12, 30),

    -- Lesson 12 Cumulative Reading Passage 2 (Bài 1-12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Khả năng ngoại ngữ & Trường học của tôi",
       "milestoneLabel": "Tổng hợp sau Bài 12 (Phạm vi Bài 1–12)",
       "passageZh": "我的学校前面是图书馆，后面是一个商店。我是越南学生，我会说汉语，也会说一点儿英语，但是我不会做中国菜。我的中国朋友在学校工作，她很会做菜。今天上午她没工作，我们去图书馆读书！",
       "passagePinyin": "Wǒ de xuéxiào qiánmiàn shì túshūguǎn, hòumiàn shì yí gè shāngdiàn. Wǒ shì Yuènán xuésheng, wǒ huì shuō Hànyǔ, yě huì shuō yìdiǎnr Yīngyǔ, dànshì wǒ bú huì zuò Zhōngguó cài. Wǒ de Zhōngguó péngyou zài xuéxiào gōngzuò, tā hěn huì zuòcài. Jīntiān shàngwǔ tā méi gōngzuò, wǒmen qù túshūguǎn dúshū!",
       "referenceVi": "Phía trước trường học của tôi là thư viện, phía sau là một cửa hàng. Tôi là học sinh Việt Nam, tôi biết nói tiếng Hán, cũng biết nói một chút tiếng Anh, nhưng tôi không biết nấu món Trung Quốc. Bạn người Trung Quốc của tôi làm việc ở trường, cô ấy rất biết nấu ăn. Sáng nay cô ấy không phải đi làm, chúng tôi đi thư viện đọc sách!",
       "keyPointsVi": ["Trước trường là thư viện, sau trường là một cửa hàng", "Tôi biết nói tiếng Hán và một chút tiếng Anh, nhưng không biết nấu món Trung", "Bạn Trung Quốc làm việc ở trường và rất giỏi nấu ăn", "Sáng nay bạn không làm việc, chúng tôi đi thư viện đọc sách"],
       "vocabFocus": ["学校", "前面", "后面", "会", "说", "英语", "但是", "做菜", "工作"],
       "sentencePairs": [
         {"zh": "我的学校前面是图书馆，后面是一个商店。", "pinyin": "Wǒ de xuéxiào qiánmiàn shì túshūguǎn, hòumiàn shì yí gè shāngdiàn.", "vi": "Phía trước trường học của tôi là thư viện, phía sau là một cửa hàng."},
         {"zh": "我是越南学生，我会说汉语，也会说一点儿英语，但是我不会做中国菜。", "pinyin": "Wǒ shì Yuènán xuésheng, wǒ huì shuō Hànyǔ, yě huì shuō yìdiǎnr Yīngyǔ, dànshì wǒ bú huì zuò Zhōngguó cài.", "vi": "Tôi là học sinh Việt Nam, biết nói tiếng Hán và một chút tiếng Anh, nhưng không biết nấu món Trung."},
         {"zh": "我的中国朋友在学校工作，她很会做菜。", "pinyin": "Wǒ de Zhōngguó péngyou zài xuéxiào gōngzuò, tā hěn huì zuòcài.", "vi": "Bạn người Trung Quốc của tôi làm việc ở trường học, cô ấy rất biết nấu ăn."},
         {"zh": "今天上午她没工作，我们去图书馆读书！", "pinyin": "Jīntiān shàngwǔ tā méi gōngzuò, wǒmen qù túshūguǎn dúshū!", "vi": "Sáng nay cô ấy không đi làm, chúng tôi đi thư viện đọc sách!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 12, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 12),
     'ESSAY', 2, '{"topicVi":"Miêu tả căn phòng hoặc góc học tập của bạn bằng phương vị từ (上面, 下面, 里面) và lượng từ (个, 本, 两).","requiredWords":["桌子","上面","里面","两","本","电脑","手机"],"grammarHints":["Vật + Phương vị từ + 有 + ...","两 + Lượng từ + Danh từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 12, 40),

    -- =========================================================================
    -- LESSON 13 (Allowed: L1-12 + 气 怎 样 冷 热 雨 风 大 小 高 兴 觉 得 了 真)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi thời tiết hôm nay","tokens":["怎么样","天气","今天"],"pinyin":"Jīntiān tiānqì zěnmeyàng?","meaningVi":"Thời tiết hôm nay thế nào?"}'::jsonb, '["今天天气怎么样"]'::jsonb, '[]'::jsonb, 13, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu cảm thán: Thời tiết hôm nay nóng quá rồi!","tokens":["太热了","今天","天气"],"pinyin":"Jīntiān tiānqì tài rè le!","meaningVi":"Thời tiết hôm nay nóng quá rồi!"}'::jsonb, '["今天天气太热了"]'::jsonb, '[]'::jsonb, 13, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi cảm thấy hôm nay rất lạnh.","tokens":["很冷","今天","觉得","我"],"pinyin":"Wǒ juéde jīntiān hěn lěng.","meaningVi":"Tôi cảm thấy hôm nay rất lạnh."}'::jsonb, '["我觉得今天很冷"]'::jsonb, '[]'::jsonb, 13, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chiều hôm qua trời đã mưa rồi.","tokens":["下雨了","下午","昨天"],"pinyin":"Zuótiān xiàwǔ xiàyǔ le.","meaningVi":"Chiều hôm qua trời đã mưa rồi."}'::jsonb, '["昨天下午下雨了"]'::jsonb, '[]'::jsonb, 13, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi có một quả táo lớn và hai quả táo nhỏ.","tokens":["和两个小苹果","一个大苹果","我有"],"pinyin":"Wǒ yǒu yí gè dà píngguǒ hé liǎng gè xiǎo píngguǒ.","meaningVi":"Tôi có một quả táo lớn và hai quả táo nhỏ."}'::jsonb, '["我有一个大苹果和两个小苹果"]'::jsonb, '[]'::jsonb, 13, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"今天____怎么样？","options":["天气","高兴","桌子","电脑"],"pinyin":"Jīntiān tiānqì zěnmeyàng?","meaningVi":"Thời tiết hôm nay thế nào?"}'::jsonb, '["天气"]'::jsonb, '[]'::jsonb, 13, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"现在下午五点了，____了，我不去商店。","options":["下雨","手机","工作","电脑"],"pinyin":"Xiànzài xiàwǔ wǔ diǎn le, xiàyǔ le...","meaningVi":"5 giờ chiều rồi, trời mưa rồi nên tôi không đi cửa hàng."}'::jsonb, '["下雨"]'::jsonb, '[]'::jsonb, 13, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"我____说汉语不太难，写汉字真难。","options":["觉得","高兴","回家","多少"],"pinyin":"Wǒ juéde shuō Hànyǔ bú tài nán...","meaningVi":"Tôi cảm thấy nói tiếng Hán không khó lắm, viết chữ Hán thật khó."}'::jsonb, '["觉得"]'::jsonb, '[]'::jsonb, 13, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'TRANSLATION', 1, '{"meaningVi":"Thời tiết hôm nay thế nào? Hôm nay rất lạnh, có gió lớn.","pinyin":"Jīntiān tiānqì zěnmeyàng? Jīntiān hěn lěng, yǒu dà fēng."}'::jsonb, '["今天天气怎么样今天很冷有大风"]'::jsonb, '[]'::jsonb, 13, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'TRANSLATION', 2, '{"meaningVi":"Hôm nay tôi rất vui, quả táo này to thật!","pinyin":"Jīntiān wǒ hěn gāoxìng, zhè gè píngguǒ zhēn dà!"}'::jsonb, '["今天我很高兴这个苹果真大"]'::jsonb, '[]'::jsonb, 13, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'TRANSLATION', 2, '{"meaningVi":"Trời nóng quá rồi, tôi muốn uống một cốc nước lạnh.","pinyin":"Tiān tài rè le, wǒ xiǎng hē yì bēi lěng shuǐ."}'::jsonb, '["天太热了我想喝一杯冷水","天气太热了我想喝一杯冷水"]'::jsonb, '[]'::jsonb, 13, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"今天天气怎么样？太冷了！","pinyin":"Jīntiān tiānqì zěnmeyàng? Tài lěng le!","meaningVi":"Thời tiết hôm nay thế nào? Lạnh quá rồi!","highlightVocab":["天气","怎么样","冷","了"]}'::jsonb, '["今天天气怎么样太冷了"]'::jsonb, '[]'::jsonb, 13, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我觉得今天真好，我很高兴！","pinyin":"Wǒ juéde jīntiān zhēn hǎo, wǒ hěn gāoxìng!","meaningVi":"Tôi cảm thấy hôm nay thật tuyệt, tôi rất vui!","highlightVocab":["觉得","真","高兴"]}'::jsonb, '["我觉得今天真好我很高兴"]'::jsonb, '[]'::jsonb, 13, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 13),
     'ESSAY', 2, '{"topicVi":"Miêu tả thời tiết hôm qua, hôm nay và ngày mai, kèm cảm nhận 觉得 của bạn.","requiredWords":["天气","冷","热","下雨","风","觉得","高兴"],"grammarHints":["...怎么样？ / 太 + Tính từ + 了！","Chủ ngữ + 觉得 + ..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 13, 40),

    -- =========================================================================
    -- LESSON 14 (Allowed: L1-13 + 坐 车 出 租 飞 走 路 远 近 快 慢 起 给)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi cùng nhau đi taxi đến trường.","tokens":["去学校","坐出租车","一起","我们"],"pinyin":"Wǒmen yìqǐ zuò chūzūchē qù xuéxiào.","meaningVi":"Chúng tôi cùng nhau đi taxi đến trường."}'::jsonb, '["我们一起坐出租车去学校"]'::jsonb, '[]'::jsonb, 14, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đi máy bay rất nhanh!","tokens":["很快","坐飞机"],"pinyin":"Zuò fēijī hěn kuài!","meaningVi":"Đi máy bay rất nhanh!"}'::jsonb, '["坐飞机很快"]'::jsonb, '[]'::jsonb, 14, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Thư viện rất gần, tôi đi bộ tới.","tokens":["我走路去","很近","图书馆"],"pinyin":"Túshūguǎn hěn jìn, wǒ zǒulù qù.","meaningVi":"Thư viện rất gần, tôi đi bộ tới."}'::jsonb, '["图书馆很近我走路去"]'::jsonb, '[]'::jsonb, 14, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Vì bệnh viện rất xa nên đi bộ hơi chậm.","tokens":["有点慢","所以走路","很远","因为医院"],"pinyin":"Yīnwèi yīyuàn hěn yuǎn, suǒyǐ zǒulù yǒu diǎn màn.","meaningVi":"Vì bệnh viện rất xa nên đi bộ hơi chậm."}'::jsonb, '["因为医院很远所以走路有点慢"]'::jsonb, '[]'::jsonb, 14, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi mua cho mẹ một cốc trà nóng.","tokens":["买了一杯热茶","我","给妈妈"],"pinyin":"Wǒ gěi māma mǎi le yì bēi rè chá.","meaningVi":"Tôi mua cho mẹ một cốc trà nóng."}'::jsonb, '["我给妈妈买了一杯热茶"]'::jsonb, '[]'::jsonb, 14, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"中国很远，他坐____去中国。","options":["飞机","走路","椅子","杯子"],"pinyin":"Zhōngguó hěn yuǎn, tā zuò fēijī qù Zhōngguó.","meaningVi":"Trung Quốc rất xa, anh ấy đi máy bay sang Trung Quốc."}'::jsonb, '["飞机"]'::jsonb, '[]'::jsonb, 14, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"学校很____，我今天走路去。","options":["近","远","快","慢"],"pinyin":"Xuéxiào hěn jìn, wǒ jīntiān zǒulù qù.","meaningVi":"Trường rất gần, hôm nay tôi đi bộ tới."}'::jsonb, '["近"]'::jsonb, '[]'::jsonb, 14, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"今天天气很好，我们____去图书馆看书！","options":["一起","出租车","怎么样","前面"],"pinyin":"...wǒmen yìqǐ qù túshūguǎn kànshū!","meaningVi":"Hôm nay thời tiết đẹp, chúng ta cùng nhau đi thư viện đọc sách!"}'::jsonb, '["一起"]'::jsonb, '[]'::jsonb, 14, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'TRANSLATION', 1, '{"meaningVi":"Sáng mai chúng tôi cùng nhau đi taxi tới bệnh viện.","pinyin":"Míngtiān shàngwǔ wǒmen yìqǐ zuò chūzūchē qù yīyuàn."}'::jsonb, '["明天上午我们一起坐出租车去医院"]'::jsonb, '[]'::jsonb, 14, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'TRANSLATION', 2, '{"meaningVi":"Đi máy bay rất nhanh, đi bộ hơi chậm.","pinyin":"Zuò fēijī hěn kuài, zǒulù yǒu diǎn màn."}'::jsonb, '["坐飞机很快走路有点慢","坐飞机很快走路有一点慢"]'::jsonb, '[]'::jsonb, 14, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'TRANSLATION', 2, '{"meaningVi":"Anh ấy mua cho tôi hai quyển sách tiếng Hán.","pinyin":"Tā gěi wǒ mǎi le liǎng běn Hànyǔ shū."}'::jsonb, '["他给我买了两本汉语书"]'::jsonb, '[]'::jsonb, 14, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我们一起坐出租车去学校！","pinyin":"Wǒmen yìqǐ zuò chūzūchē qù xuéxiào!","meaningVi":"Chúng ta cùng đi taxi đến trường nhé!","highlightVocab":["一起","坐","出租车"]}'::jsonb, '["我们一起坐出租车去学校"]'::jsonb, '[]'::jsonb, 14, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我给妈妈买了一杯热茶。","pinyin":"Wǒ gěi māma mǎi le yì bēi rè chá.","meaningVi":"Tôi mua cho mẹ một cốc trà nóng.","highlightVocab":["给","杯","热"]}'::jsonb, '["我给妈妈买了一杯热茶"]'::jsonb, '[]'::jsonb, 14, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 14),
     'ESSAY', 2, '{"topicVi":"Kể cách bạn và người thân đi học/đi làm (坐出租车, 走路, 坐飞机), nơi nào 远/近 và bạn tặng/mua gì cho ai (给).","requiredWords":["坐","出租车","走路","远","近","一起","给"],"grammarHints":["Chủ ngữ + 坐车 / 走路 + 去 + Địa điểm","给 + Người nhận + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 14, 40),

    -- =========================================================================
    -- LESSON 15 (Allowed: L1-14 + 周 末 时 候 影 玩 常 新 帮 希 望 可 最) + PASSAGE MILESTONE 5
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cuối tuần tôi thường đi thư viện đọc sách.","tokens":["看书","在图书馆","常常","我","周末"],"pinyin":"Zhōumò wǒ chángcháng zài túshūguǎn kànshū.","meaningVi":"Cuối tuần tôi thường đọc sách ở thư viện."}'::jsonb, '["周末我常常在图书馆看书","我周末常常在图书馆看书"]'::jsonb, '[]'::jsonb, 15, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bộ phim mới này thật là hay!","tokens":["真好看","新电影","这个"],"pinyin":"Zhè gè xīn diànyǐng zhēn hǎokàn!","meaningVi":"Bộ phim mới này thật là hay!"}'::jsonb, '["这个新电影真好看"]'::jsonb, '[]'::jsonb, 15, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Lúc không bận chúng tôi cùng đi xem phim.","tokens":["看电影","一起去","我们","不忙的时候"],"pinyin":"Bù máng de shíhou, wǒmen yìqǐ qù kàn diànyǐng.","meaningVi":"Lúc không bận chúng tôi cùng đi xem phim."}'::jsonb, '["不忙的时候我们一起去看电影","我们不忙的时候一起去看电影"]'::jsonb, '[]'::jsonb, 15, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bạn có thể đọc sách mới giúp tôi không?","tokens":["新书吗","给我读","可以","你"],"pinyin":"Nǐ kěyǐ gěi wǒ dú xīn shū ma?","meaningVi":"Bạn có thể đọc sách mới cho tôi không?"}'::jsonb, '["你可以给我读新书吗"]'::jsonb, '[]'::jsonb, 15, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi hy vọng ngày mai thời tiết không lạnh.","tokens":["不冷","天气","明天","我希望"],"pinyin":"Wǒ xīwàng míngtiān tiānqì bù lěng.","meaningVi":"Tôi hy vọng ngày mai thời tiết không lạnh."}'::jsonb, '["我希望明天天气不冷"]'::jsonb, '[]'::jsonb, 15, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"____的时候，我常常去朋友家玩。","options":["周末","昨天","多少钱","飞机"],"pinyin":"Zhōumò de shíhou, wǒ chángcháng qù péngyou jiā wán.","meaningVi":"Vào cuối tuần, tôi thường đến nhà bạn chơi."}'::jsonb, '["周末"]'::jsonb, '[]'::jsonb, 15, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"我____明天不下雨，我们可以一起去玩！","options":["希望","帮忙","时候","桌子"],"pinyin":"Wǒ xīwàng míngtiān bú xiàyǔ, wǒmen kěyǐ yìqǐ qù wán!","meaningVi":"Tôi hy vọng ngày mai không mưa, chúng ta có thể cùng đi chơi!"}'::jsonb, '["希望"]'::jsonb, '[]'::jsonb, 15, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"这个新电影____好看，我最爱看！","options":["真","没","呢","块"],"pinyin":"Zhè gè xīn diànyǐng zhēn hǎokàn...","meaningVi":"Bộ phim mới này hay thật, tôi thích xem nhất!"}'::jsonb, '["真"]'::jsonb, '[]'::jsonb, 15, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'TRANSLATION', 2, '{"meaningVi":"Cuối tuần tôi thường xem phim mới cùng bạn bè.","pinyin":"Zhōumò wǒ chángcháng hé péngyou yìqǐ kàn xīn diànyǐng."}'::jsonb, '["周末我常常和朋友一起看新电影"]'::jsonb, '[]'::jsonb, 15, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'TRANSLATION', 2, '{"meaningVi":"Tôi rất muốn đi chơi, nhưng mà công việc hôm nay bận quá rồi.","pinyin":"Wǒ hěn xiǎng qù wán, kěshì jīntiān gōngzuò tài máng le."}'::jsonb, '["我很想去玩可是今天工作太忙了","我想去玩可是今天工作太忙了"]'::jsonb, '[]'::jsonb, 15, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'TRANSLATION', 2, '{"meaningVi":"Cảm ơn bạn thường xuyên giúp đỡ tôi học tiếng Hán!","pinyin":"Xièxie nǐ chángcháng bāng wǒ xuéxí Hànyǔ!"}'::jsonb, '["谢谢你常常帮我学习汉语","谢谢你常常帮忙我学习汉语"]'::jsonb, '[]'::jsonb, 15, 22),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"周末我常常和朋友一起看新电影。","pinyin":"Zhōumò wǒ chángcháng hé péngyou yìqǐ kàn xīn diànyǐng.","meaningVi":"Cuối tuần tôi thường cùng bạn xem phim mới.","highlightVocab":["周末","常常","电影","新"]}'::jsonb, '["周末我常常和朋友一起看新电影"]'::jsonb, '[]'::jsonb, 15, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我希望可以去中国学习汉语！","pinyin":"Wǒ xīwàng kěyǐ qù Zhōngguó xuéxí Hànyǔ!","meaningVi":"Tôi hy vọng có thể đi Trung Quốc học tiếng Hán!","highlightVocab":["希望","可以","汉语"]}'::jsonb, '["我希望可以去中国学习汉语"]'::jsonb, '[]'::jsonb, 15, 26),

    -- Lesson 15 Cumulative Capstone Passage 1 (Bài 1-15)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Kế hoạch cuối tuần & Thời tiết",
       "milestoneLabel": "Tổng kết Quyển 1 (Phạm vi Bài 1–15)",
       "passageZh": "昨天下午下雨了，天气很冷，但是今天天气真好！现在上午十点，我不忙。周末的时候我常常和朋友一起去玩，看新电影。但是今天妹妹在家写汉字，我觉得写汉字真难，所以我想给妹妹帮忙。希望明天也不下雨，我们可以坐车去吃中国菜！",
       "passagePinyin": "Zuótiān xiàwǔ xiàyǔ le, tiānqì hěn lěng, dànshì jīntiān tiānqì zhēn hǎo! Xiànzài shàngwǔ shí diǎn, wǒ bù máng. Zhōumò de shíhou wǒ chángcháng hé péngyou yìqǐ qù wán, kàn xīn diànyǐng. Dànshì jīntiān mèimei zài jiā xiě Hànzì, wǒ juéde xiě Hànzì zhēn nán, suǒyǐ wǒ xiǎng gěi mèimei bāngmáng. Xīwàng míngtiān yě bú xiàyǔ, wǒmen kěyǐ zuòchē qù chī Zhōngguó cài!",
       "referenceVi": "Chiều hôm qua trời đã mưa, thời tiết rất lạnh, nhưng hôm nay trời thật đẹp! Bây giờ là 10 giờ sáng, tôi không bận. Vào cuối tuần tôi thường đi chơi cùng bạn bè và xem phim mới. Nhưng hôm nay em gái ở nhà viết chữ Hán, tôi cảm thấy viết chữ Hán thật khó nên muốn giúp em gái một tay. Hy vọng ngày mai cũng không mưa, chúng tôi có thể đi xe đến ăn món Trung Quốc!",
       "keyPointsVi": ["Chiều qua mưa và rất lạnh, nhưng hôm nay trời đẹp", "10 giờ sáng tôi không bận", "Cuối tuần thường đi chơi và xem phim mới với bạn", "Hôm nay em gái viết chữ Hán ở nhà, muốn giúp em gái", "Hy vọng ngày mai không mưa để đi xe ăn món Trung Quốc"],
       "vocabFocus": ["天气", "下雨", "周末", "时候", "常常", "新电影", "觉得", "帮忙", "希望", "可以"],
       "sentencePairs": [
         {"zh": "昨天下午下雨了，天气很冷，但是今天天气真好！", "pinyin": "Zuótiān xiàwǔ xiàyǔ le, tiānqì hěn lěng, dànshì jīntiān tiānqì zhēn hǎo!", "vi": "Chiều hôm qua trời mưa, thời tiết rất lạnh, nhưng hôm nay trời thật đẹp!"},
         {"zh": "现在上午十点，我不忙。", "pinyin": "Xiànzài shàngwǔ shí diǎn, wǒ bù máng.", "vi": "Bây giờ là 10 giờ sáng, tôi không bận."},
         {"zh": "周末的时候我常常和朋友一起去玩，看新电影。", "pinyin": "Zhōumò de shíhou wǒ chángcháng hé péngyou yìqǐ qù wán, kàn xīn diànyǐng.", "vi": "Vào cuối tuần tôi thường đi chơi cùng bạn bè, xem phim mới."},
         {"zh": "但是今天妹妹在家写汉字，我觉得写汉字真难，所以我想给妹妹帮忙。", "pinyin": "Dànshì jīntiān mèimei zài jiā xiě Hànzì, wǒ juéde xiě Hànzì zhēn nán, suǒyǐ wǒ xiǎng gěi mèimei bāngmáng.", "vi": "Nhưng hôm nay em gái viết chữ Hán ở nhà, tôi thấy viết chữ Hán khó thật nên muốn giúp em gái."},
         {"zh": "希望明天也不下雨，我们可以坐车去吃中国菜！", "pinyin": "Xīwàng míngtiān yě bú xiàyǔ, wǒmen kěyǐ zuòchē qù chī Zhōngguó cài!", "vi": "Hy vọng ngày mai cũng không mưa, chúng tôi có thể ngồi xe đi ăn món Trung Quốc!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 15, 30),

    -- Lesson 15 Cumulative Capstone Passage 2 (Bài 1-15)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Ước mơ du học Trung Quốc (Tổng kết Quyển 1)",
       "milestoneLabel": "Tổng kết Quyển 1 (Phạm vi Bài 1–15)",
       "passageZh": "我学习汉语一年了。我会听，也会说汉语，但是我觉得读新书有一点慢。我最爱去学校前面的图书馆看书，因为那儿很近，可以走路去。我的汉语老师常给学生帮忙。我希望明年可以坐飞机去中国，和很多中国朋友一起说话、喝茶、吃中国菜！",
       "passagePinyin": "Wǒ xuéxí Hànyǔ yì nián le. Wǒ huì tīng, yě huì shuō Hànyǔ, dànshì wǒ juéde dú xīn shū yǒu yìdiǎn màn. Wǒ zuì ài qù xuéxiào qiánmiàn de túshūguǎn kànshū, yīnwèi nàr hěn jìn, kěyǐ zǒulù qù. Wǒ de Hànyǔ lǎoshī cháng gěi xuésheng bāngmáng. Wǒ xīwàng míngnián kěyǐ zuò fēijī qù Zhōngguó, hé hěn duō Zhōngguó péngyou yìqǐ shuōhuà, hē chá, chī Zhōngguó cài!",
       "referenceVi": "Tôi đã học tiếng Hán được một năm rồi. Tôi biết nghe và cũng biết nói tiếng Hán, nhưng tôi thấy đọc sách mới hơi chậm một chút. Tôi thích nhất đến thư viện phía trước trường đọc sách, vì chỗ đó rất gần, có thể đi bộ tới. Thầy giáo tiếng Hán của tôi thường xuyên giúp đỡ học sinh. Tôi hy vọng năm sau có thể đi máy bay sang Trung Quốc, cùng thật nhiều bạn Trung Quốc nói chuyện, uống trà và ăn món Trung Quốc!",
       "keyPointsVi": ["Đã học tiếng Hán một năm rồi", "Biết nghe và nói tiếng Hán nhưng đọc sách mới còn hơi chậm", "Thích nhất đến thư viện trước trường đọc sách vì rất gần, đi bộ được", "Thầy giáo tiếng Hán thường giúp đỡ học sinh", "Hy vọng năm sau đi máy bay sang Trung Quốc", "Cùng bạn Trung Quốc nói chuyện, uống trà, ăn món Trung"],
       "vocabFocus": ["一年了", "会", "慢", "最", "前面", "近", "走路", "帮忙", "希望", "坐飞机"],
       "sentencePairs": [
         {"zh": "我学习汉语一年了。", "pinyin": "Wǒ xuéxí Hànyǔ yì nián le.", "vi": "Tôi đã học tiếng Hán được một năm rồi."},
         {"zh": "我会听，也会说汉语，但是我觉得读新书有一点慢。", "pinyin": "Wǒ huì tīng, yě huì shuō Hànyǔ, dànshì wǒ juéde dú xīn shū yǒu yìdiǎn màn.", "vi": "Tôi biết nghe, cũng biết nói tiếng Hán, nhưng tôi thấy đọc sách mới hơi chậm một chút."},
         {"zh": "我最爱去学校前面的图书馆看书，因为那儿很近，可以走路去。", "pinyin": "Wǒ zuì ài qù xuéxiào qiánmiàn de túshūguǎn kànshū, yīnwèi nàr hěn jìn, kěyǐ zǒulù qù.", "vi": "Tôi thích nhất đến thư viện phía trước trường đọc sách, vì chỗ đó rất gần, có thể đi bộ tới."},
         {"zh": "我的汉语老师常给学生帮忙。", "pinyin": "Wǒ de Hànyǔ lǎoshī cháng gěi xuésheng bāngmáng.", "vi": "Thầy giáo tiếng Hán của tôi thường xuyên giúp đỡ học sinh."},
         {"zh": "我希望明年可以坐飞机去中国，和很多中国朋友一起说话、喝茶、吃中国菜！", "pinyin": "Wǒ xīwàng míngnián kěyǐ zuò fēijī qù Zhōngguó, hé hěn duō Zhōngguó péngyou yìqǐ shuōhuà, hē chá, chī Zhōngguó cài!", "vi": "Tôi hy vọng năm sau có thể đi máy bay sang Trung Quốc, cùng thật nhiều bạn Trung Quốc nói chuyện, uống trà, ăn món Trung Quốc!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 15, 31),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 15),
     'ESSAY', 3, '{"topicVi":"Bài viết tổng kết Quyển 1 (5–7 câu): Kể về việc học tiếng Hán, hoạt động cuối tuần của bạn và dự định/hy vọng tương lai.","requiredWords":["周末","时候","常常","电影","新","帮忙","希望","可以","最"],"grammarHints":["...的时候，Chủ ngữ + 常常 + ...","Chủ ngữ + 希望 + 可以 + ..."]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 15, 40);
