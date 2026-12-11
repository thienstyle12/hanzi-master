-- V12: Complete 100% PREP HSK 2 ver 3.0 Vocabulary & Hanzi Coverage (Lessons 16-27)
-- Extends HSK2_V3 from 15 lessons (180 vocab) to 27 structured lessons (330 cumulative HSK 2 vocab),
-- adding the remaining 150 unique HSK 2 ver 3.0 vocabularies, 47 new Hanzi characters,
-- 24 Grammar Points, and 140 Exercises (including 4 cumulative Reading-Translation Milestones at Lessons 18, 21, 24, 27).

UPDATE courses
SET title = 'HSK 2 Chuẩn 3.0 — Trọn bộ từ vựng (27 Bài)',
    description = 'Lộ trình 27 bài phủ 100% trọn bộ 277 mục từ vựng HSK 2 phiên bản 3.0 (330 từ vựng tích lũy, 54 điểm ngữ pháp trọng tâm, luyện viết câu và 9 cột mốc đọc dịch tổng hợp sau mỗi 3 bài).'
WHERE code = 'HSK2_V3';

-- Upsert Lessons 16-27 for HSK2_V3
INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 16, 16, '方向与趋向 (Xu hướng Ra & Vào)', 'STANDARD', '13 từ vựng bổ ngữ xu hướng đơn & kép (出, 出来, 出去, 出门, 出国, 进, 进来, 进去, 回来, 回去, 过来, 起来, 门口).'),
    ((SELECT l.course_id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), 17, 17, '上下与方位 (Lên xuống & Phương vị đầy đủ)', 'STANDARD', '13 từ vựng lên xuống & phương vị (上来, 上去, 下来, 下去, 上面, 下面, 外面, 面, 左, 右, 楼, 路, 路上).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 18, 18, '车站、机场与出行 (Bến xe, Sân bay, Vé & Lưu trú)', 'STANDARD', '13 từ vựng ga tàu, bến xe, vé và lưu trú (站, 车站, 火车站, 公交车, 打车, 机场, 机票, 票, 门票, 飞, 宾馆, 酒店, 外国) + Cột mốc đọc hiểu #6.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 19, 19, '家庭与成长 (Ông bà, Vợ chồng & Thời thơ ấu)', 'STANDARD', '12 từ vựng gia đình và tuổi thơ (爷爷, 奶奶, 丈夫, 妻子, 姐姐, 男孩儿, 女孩儿, 小孩儿, 小时候, 从小, 自己, 姓名).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 20, 20, '教室、文具与学习 (Lớp học, Văn phòng phẩm & Thi cử)', 'STANDARD', '13 từ vựng học đường và thi cử (教室, 高中, 班, 开学, 教, 笔, 铅笔, 本子, 书包, 词, 题, 考, 第一).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 21, 21, '结果、状态与数字 (Bổ ngữ kết quả, Trạng thái & Số lớn)', 'STANDARD', '13 từ vựng bổ ngữ, trợ từ và số lớn (完, 懂, 错, 坏, 不错, 得, 地, 着, 正, 千, 万, 位, 名) + Cột mốc đọc hiểu #7.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 22, 22, '商场、饭馆与美食 (Trung tâm thương mại, Quán ăn & Trà)', 'STANDARD', '12 từ vựng địa điểm mua sắm và món ăn (商场, 饭馆, 药店, 肉, 羊肉, 鱼, 西瓜, 面条, 红茶, 绿茶, 奶茶, 条).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 23, 23, '生活、上网与休闲 (Đồ dùng, Lướt mạng, Tết & Sinh nhật)', 'STANDARD', '12 từ vựng sinh hoạt hằng ngày (手表, 包, 报纸, 床, 洗, 上网, 网上, 事情, 生日, 过年, 唱歌, 快乐).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 24, 24, '身体、自然与颜色 (Cơ thể, Thiên nhiên & Màu sắc đơn)', 'STANDARD', '12 từ vựng bộ phận cơ thể, thiên nhiên và màu đơn âm tiết (头, 眼睛, 手, 疼, 个子, 高, 鸟, 花, 画, 白, 黑, 红) + Cột mốc đọc hiểu #8.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 25, 25, '运动、天气与日常动作 (Thể thao, Thời tiết & Hành động)', 'STANDARD', '12 từ vựng động tác đơn và thể thao thời tiết (跑, 踢, 游, 球, 篮球, 足球, 晴, 阴, 打, 打开, 拿, 动).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 26, 26, '态度、社交与日常沟通 (Cảm xúc, Chờ đợi, Nhờ vả & Tặng quà)', 'STANDARD', '13 từ vựng biểu cảm và tương tác (笑, 不好意思, 没意思, 别, 让, 帮, 跟, 等, 送, 忘, 啊, 但, 间).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 27, 27, '时间、程度与逻辑表达 (Hỏi lý do, Chỉ định & Thời gian)', 'STANDARD', '12 từ vựng hoàn thiện HSK 2 ver 3.0 (为什么, 从, 快要, 一会儿, 这么, 这样, 那么, 那样, 周, 时, 日, 开始) + Cột mốc đọc hiểu #9.')
ON CONFLICT (course_id, lesson_number) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    title = EXCLUDED.title,
    lesson_type = EXCLUDED.lesson_type,
    summary = EXCLUDED.summary;

-- Wait: clean Lesson 17 course_id expression above in case Lesson 1 wasn't used uniformly — let's make sure all 12 rows use (SELECT id FROM courses WHERE code = 'HSK2_V3')
-- Already safe since Lesson 1 belongs to HSK2_V3, and V11 guaranteed Lesson 1 exists!

-- Clear prior child rows for HSK2_V3 Lessons 16-27 so migration is idempotent
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3' AND l.lesson_number BETWEEN 16 AND 27
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3' AND l.lesson_number BETWEEN 16 AND 27
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3' AND l.lesson_number BETWEEN 16 AND 27
);

-- Insert all 47 new HSK 2 ver 3.0 Hanzi characters (ON CONFLICT DO NOTHING preserves earlier first_lesson_id)
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 16
    ('进', 'jìn', '辶', 7, '⿺辶井', 'tiến vào, đi vào', 'Bước đi (辶) tiến về giếng nước (井) bên trong.', '["近","远","送"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16)),

    -- Lesson 17
    ('楼', 'lóu', '木', 13, '⿰木娄', 'tầng, lầu, tòa nhà', 'Ngôi nhà nhiều tầng làm bằng cột gỗ (木).', '["数","树","校"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17)),

    -- Lesson 18
    ('站', 'zhàn', '立', 10, '⿰立占', 'đứng; trạm, bến, nhà ga (车站)', 'Đứng (立) chờ tại điểm cố định (占) — trạm xe buýt/ga tàu.', '["点","战","店"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18)),
    ('交', 'jiāo', '亠', 6, '交', 'giao nhau, giao thông (公交车)', 'Hai đường cắt chéo giao nhau như ngã tư giao thông.', '["校","较","文"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18)),
    ('场', 'chǎng', '土', 6, '⿰土𠃓', 'sân bãi, trung tâm (机场, 商场)', 'Mảnh đất (土) rộng rãi mở cửa đón mọi người.', '["汤","杨","易"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18)),
    ('票', 'piào', '示', 11, '票', 'tấm vé (机票, 门票)', 'Tờ giấy in ấn chính thức làm vé đi tàu xe.', '["要","漂","标"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18)),
    ('宾', 'bīn', '宀', 10, '⿱宀兵', 'khách quý (宾馆)', 'Mái nhà (宀) tiếp đón khách quý phương xa.', '["馆","客","兵"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18)),

    -- Lesson 19
    ('爷', 'yé', '父', 6, '⿱父卩', 'ông nội (爷爷)', 'Bộ Phụ (父 - cha) ở trên chỉ bậc ông cha lớn tuổi.', '["爸","节","它"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),
    ('丈', 'zhàng', '一', 3, '丈', 'trượng phu, chồng (丈夫)', 'Chữ 大 duỗi vững chãi — người chồng trụ cột.', '["夫","天","太"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),
    ('夫', 'fū', '大', 4, '夫', 'người chồng (丈夫)', 'Người trưởng thành (大) đội mũ gánh vác gia đình.', '["天","太","丈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),
    ('妻', 'qī', '女', 8, '妻', 'người vợ (妻子)', 'Người phụ nữ (女) đảm đang nắm giữ mái ấm.', '["要","安","姐"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),
    ('从', 'cóng', '人', 4, '从', 'từ, theo (从小)', 'Hai người nối bước đi theo nhau trên cùng con đường.', '["人","以","众"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),
    ('己', 'jǐ', '己', 3, '己', 'bản thân mình (自己)', 'Đường nét uốn khép lại quay về chính mình.', '["已","记","巴"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19)),

    -- Lesson 20
    ('教', 'jiāo', '攵', 11, '⿰孝攵', 'dạy học (教室)', 'Cầm roi thước (攵) giảng giải chữ nghĩa cho trò (孝).', '["学","考","效"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20)),
    ('笔', 'bǐ', '竹', 10, '⿱竹毛', 'cây bút (铅笔)', 'Thân bằng tre (竹) gắn chùm lông thú (毛) thành bút.', '["第","笑","毛"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20)),
    ('铅', 'qiān', '钅', 10, '⿰钅㕣', 'chì / bút chì (铅笔)', 'Kim loại (钅) mềm dùng làm lõi bút chì.', '["船","沿","钱"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20)),
    ('词', 'cí', '讠', 7, '⿰讠司', 'từ vựng, lời (词)', 'Bộ Ngôn (讠) + 司 → ghép chữ thành từ ngữ có nghĩa.', '["司","话","说"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20)),

    -- Lesson 21
    ('完', 'wán', '宀', 7, '⿱宀元', 'xong, hoàn thành', 'Mái nhà (宀) che chở trọn vẹn từ đầu (元) tới cuối.', '["定","家","玩"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('懂', 'dǒng', '忄', 15, '⿰忄董', 'hiểu, am hiểu', 'Tấm lòng (忄) thấu hiểu cặn kẽ sự việc.', '["重","想","念"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('错', 'cuò', '钅', 13, '⿰钅昔', 'sai, nhầm lẫn (不错)', 'Kim loại (钅) đặt sai chỗ từ xưa (昔) — sai sót; 不错 lại nghĩa là rất tốt!', '["借","惜","铁"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('坏', 'huài', '土', 7, '⿰土不', 'hỏng, xấu', 'Đất (土) không (不) còn dùng tốt được nữa — bị hỏng.', '["还","杯","怀"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('着', 'zhe', '目', 11, '着', 'đang (trợ từ tiếp diễn)', 'Đôi mắt (目) giữ trạng thái nhìn chăm chú kéo dài.', '["看","者","都"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('千', 'qiān', '十', 3, '千', 'một nghìn (1.000)', 'Một phẩy trên chữ thập (十) tạo hàng nghìn.', '["干","十","舌"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('万', 'wàn', '一', 3, '万', 'một vạn (10.000)', 'Nét ngang phủ rộng bao trùm mười nghìn.', '["方","百","千"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),
    ('位', 'wèi', '亻', 7, '⿰亻立', 'vị (lượng từ kính trọng người)', 'Con người (亻) đứng (立) ngay ngắn đáng kính.', '["立","拉","音"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21)),

    -- Lesson 22
    ('肉', 'ròu', '肉', 6, '肉', 'thịt (羊肉)', 'Miếng thịt tươi có hai đường vân thớ bên trong.', '["内","因","吃"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22)),
    ('羊', 'yáng', '羊', 6, '羊', 'con dê, cừu (羊肉)', 'Đầu dê với cặp sừng cong trên hai bên.', '["样","美","半"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22)),
    ('瓜', 'guā', '瓜', 5, '瓜', 'quả dưa (西瓜)', 'Dây leo rủ xuống quả dưa hấu tròn.', '["爪","西","果"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22)),

    -- Lesson 23
    ('表', 'biǎo', '衣', 8, '表', 'đồng hồ đeo tay / biểu thị (手表)', 'Vẻ bề ngoài (衣) hoặc chiếc đồng hồ đeo cổ tay.', '["手","衣","示"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23)),
    ('报', 'bào', '扌', 7, '⿰扌𠬝', 'báo, báo chí (报纸)', 'Tay (扌) cầm tờ tin tức báo cho mọi người biết.', '["服","纸","打"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23)),
    ('纸', 'zhǐ', '纟', 7, '⿰纟氏', 'tờ giấy (报纸)', 'Sợi tơ mịn (纟) cán mỏng thành tờ giấy trắng.', '["低","底","红"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23)),
    ('网', 'wǎng', '冂', 6, '网', 'mạng lưới, Internet (上网, 网上)', 'Hình tấm lưới đan chéo kết nối mọi nơi.', '["刚","门","冈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23)),
    ('情', 'qíng', '忄', 11, '⿰忄青', 'tình cảm, sự việc (事情)', 'Trái tim (忄) trong xanh (青) chứa cảm xúc và sự việc.', '["请","晴","清"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23)),

    -- Lesson 24
    ('眼', 'yǎn', '目', 11, '⿰目艮', 'con mắt (眼睛)', 'Bộ Mục (目 - mắt) + 艮 → đôi mắt sáng.', '["睛","很","银"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24)),
    ('睛', 'jīng', '目', 13, '⿰目青', 'tròng mắt (眼睛)', 'Con mắt (目) trong trẻo sáng ngời (青).', '["眼","晴","清"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24)),
    ('鸟', 'niǎo', '鸟', 5, '鸟', 'con chim', 'Hình chú chim có mỏ nhọn, mắt và đuôi xòe.', '["乌","马","鸡"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24)),
    ('花', 'huā', '艹', 7, '⿱艹化', 'bông hoa / tiêu tiền, tốn thời gian', 'Cỏ cây (艹) biến hóa (化) nở thành bông hoa rực rỡ.', '["草","菜","化"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24)),
    ('黑', 'hēi', '黑', 12, '黑', 'màu đen, tối (黑色)', 'Khói bốc lên trên bếp lửa (灬) làm đen sẫm.', '["墨","照","白"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24)),

    -- Lesson 25
    ('拿', 'ná', '手', 10, '⿱合手', 'cầm, nắm, lấy', 'Khép (合) bàn tay (手) lại để cầm lấy đồ vật.', '["合","手","给"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25)),

    -- Lesson 26
    ('笑', 'xiào', '竹', 10, '⿱竹夭', 'cười, mỉm cười', 'Cành tre (竹) rung rinh như khuôn mặt đang cười tươi.', '["哭","笔","算"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('别', 'bié', '刂', 7, '⿰另刂', 'đừng, không được / khác biệt', 'Dùng dao (刂) tách riêng ra — khuyên đừng làm thế.', '["到","利","另"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('让', 'ràng', '讠', 5, '⿰讠上', 'bảo, khiến, nhường', 'Lời nói (讠) đề nghị người khác làm gì.', '["认","计","上"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('跟', 'gēn', '足', 13, '⿰⻊艮', 'cùng, với, đi theo', 'Bước chân (足) đi sát theo gót (艮) — đi cùng nhau.', '["银","很","眼"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('等', 'děng', '竹', 12, '⿱竹寺', 'chờ, đợi', 'Ngồi dưới rừng trúc (竹) trước cổng chùa (寺) kiên nhẫn đợi.', '["算","笔","特"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('送', 'sòng', '辶', 9, '⿺辶关', 'tặng, gửi, tiễn đưa', 'Bước đi (辶) trao tận tay món quà thân tình.', '["进","远","迎"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),
    ('啊', 'a', '口', 10, '⿰口阿', 'a, à, ừ, ồ (thán từ)', 'Miệng (口) thốt lên âm thanh cảm thán tự nhiên.', '["吗","吧","呢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26)),

    -- Lesson 27
    ('始', 'shǐ', '女', 8, '⿰女台', 'bắt đầu (开始)', 'Người phụ nữ (女) mở đài (台) khởi đầu công việc mới.', '["台","姐","妈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27))
ON CONFLICT (char_value) DO NOTHING;

-- Insert all 150 remaining PREP HSK 2 ver 3.0 Vocabularies (Lessons 16-27)
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 16 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '出', 'chū', 'Động từ', 'ra, đi ra ngoài', '他刚从办公室出去了。', 'Tā gāng cóng bàngōngshì chūqù le.', 'Anh ấy vừa mới đi ra khỏi văn phòng rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '出来', 'chūlái', 'Động từ', 'đi ra, xuất hiện (hướng về người nói)', '太阳从云后面出来了。', 'Tàiyáng cóng yún hòumiàn chūlái le.', 'Mặt trời đã ló ra từ sau đám mây rồi.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '出去', 'chūqù', 'Động từ', 'đi ra ngoài (ra xa người nói)', '天气这么好，我们出去散散步吧！', 'Tiānqì zhème hǎo, wǒmen chūqù sànsanbù ba!', 'Thời tiết đẹp thế này, chúng ta ra ngoài đi dạo chút đi!', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '出门', 'chūmén', 'Động từ', 'ra khỏi nhà, ra ngoài', '早上七点半爸爸就出门上班了。', 'Zǎoshang qī diǎn bàn bàba jiù chūmén shàngbān le.', '7 giờ rưỡi sáng bố đã ra khỏi nhà đi làm rồi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '出国', 'chūguó', 'Động từ', 'xuất ngoại, ra nước ngoài', '姐姐明年打算出国留学。', 'Jiějie míngnián dǎsuàn chūguó liúxué.', 'Chị gái năm sau dự định đi du học nước ngoài.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '进', 'jìn', 'Động từ', 'tiến vào, bước vào', '请进！欢迎来我家做客。', 'Qǐng jìn! Huānyíng lái wǒ jiā zuòkè.', 'Mời vào! Hoan nghênh đến nhà tôi chơi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '进来', 'jìnlái', 'Động từ', 'bước vào đây (hướng về người nói)', '外面有点儿冷，快进来喝杯热茶！', 'Wàimiàn yǒudiǎnr lěng, kuài jìnlái hē bēi rè chá!', 'Bên ngoài hơi lạnh, mau vào đây uống cốc trà nóng đi!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '进去', 'jìnqù', 'Động từ', 'đi vào trong (ra xa người nói)', '里面正在开会，我们现在别进去。', 'Lǐmiàn zhèngzài kāihuì, wǒmen xiànzài bié jìnqù.', 'Bên trong đang họp, bây giờ chúng ta đừng đi vào.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '回来', 'huílái', 'Động từ', 'trở về (hướng về người nói)', '妈妈买菜回来了，我们帮忙拿一下吧。', 'Māma mǎicài huílái le, wǒmen bāngmáng ná yíxià ba.', 'Mẹ đi chợ về rồi, chúng ta giúp mẹ cầm đồ nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '回去', 'huíqù', 'Động từ', 'quay về (ra xa người nói)', '天黑了，我们也该回去了。', 'Tiān hēi le, wǒmen yě gāi huíqù le.', 'Trời tối rồi, chúng ta cũng nên quay về thôi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '过来', 'guòlái', 'Động từ', 'qua đây, sang đây', '你过来一下，我给你看这张照片。', 'Nǐ guòlái yíxià, wǒ gěi nǐ kàn zhè zhāng zhàopiàn.', 'Bạn qua đây một lát, tôi cho bạn xem bức ảnh này.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '起来', 'qǐlái', 'Động từ', 'đứng dậy, ngồi dậy; bắt đầu', '听到老师进来，同学们都站起来问好。', 'Tīngdào lǎoshī jìnlái, tóngxuémen dōu zhàn qǐlái wènhǎo.', 'Nghe thấy thầy giáo bước vào, các bạn học đều đứng dậy chào.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16), '门口', 'ménkǒu', 'Danh từ', 'cửa, cổng', '我们在学校门口集合吧！', 'Wǒmen zài xuéxiào ménkǒu jíhé ba!', 'Chúng ta tập trung ở cổng trường nhé!', 13),

    -- Lesson 17 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '上来', 'shànglái', 'Động từ', 'đi lên đây', '我在二楼，你上来吧！', 'Wǒ zài èr lóu, nǐ shànglái ba!', 'Tôi ở tầng hai, bạn lên đây đi!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '上去', 'shàngqù', 'Động từ', 'đi lên trên', '山顶的风景一定很美，我们上去看看吧。', 'Shāndǐng de fēngjǐng yídìng hěn měi, wǒmen shàngqù kànkan ba.', 'Phong cảnh đỉnh núi nhất định rất đẹp, chúng ta lên trên xem nhé.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '下来', 'xiàlái', 'Động từ', 'đi xuống đây', '我在楼下等你，快下来吧！', 'Wǒ zài lóuxià děng nǐ, kuài xiàlái ba!', 'Tôi đang đợi bạn dưới lầu, mau xuống đây đi!', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '下去', 'xiàqù', 'Động từ', 'đi xuống dưới', '电梯来了，我们一起下去吃午饭吧。', 'Diàntī lái le, wǒmen yìqǐ xiàqù chī wǔfàn ba.', 'Thang máy tới rồi, chúng ta cùng xuống ăn trưa nhé.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '上面', 'shàngmiàn', 'Danh từ', 'phía trên, bên trên', '桌子上面放着一本书和一支笔。', 'Zhuōzi shàngmiàn fàngzhe yì běn shū hé yì zhī bǐ.', 'Phía trên bàn có đặt một quyển sách và một cây bút.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '下面', 'xiàmiàn', 'Danh từ', 'phía dưới, bên dưới', '椅子下面有一只可爱的小猫。', 'Yǐzi xiàmiàn yǒu yì zhī kě''ài de xiǎo māo.', 'Phía dưới ghế có một chú mèo nhỏ đáng yêu.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '外面', 'wàimiàn', 'Danh từ', 'bên ngoài, phía ngoài', '外面正在下雪，多穿一点儿。', 'Wàimiàn zhèngzài xià xuě, duō chuān yìdiǎnr.', 'Bên ngoài đang có tuyết rơi, mặc ấm thêm chút nhé.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '面', 'miàn', 'Hậu tố / Danh từ', 'phía, mặt, bề mặt', '前面就是我们要找的书店。', 'Qiánmiàn jiù shì wǒmen yào zhǎo de shūdiàn.', 'Phía trước chính là hiệu sách chúng ta cần tìm.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '左', 'zuǒ', 'Danh từ', 'bên trái', '向左走五十米就能看到银行。', 'Xiàng zuǒ zǒu wǔshí mǐ jiù néng kàndào yínháng.', 'Đi về bên trái năm mươi mét là thấy ngân hàng.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '右', 'yòu', 'Danh từ', 'bên phải', '到了十字路口往右拐。', 'Dào le shízì lùkǒu wǎng yòu guǎi.', 'Tới ngã tư thì rẽ sang bên phải.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '楼', 'lóu', 'Danh từ', 'tầng, lầu, tòa nhà', '我们的教室在三楼。', 'Wǒmen de jiàoshì zài sān lóu.', 'Phòng học của chúng tôi ở tầng 3.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '路', 'lù', 'Danh từ', 'con đường', '这条路非常宽，也很干净。', 'Zhè tiáo lù fēicháng kuān, yě hěn gānjìng.', 'Con đường này rất rộng, lại rất sạch sẽ.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17), '路上', 'lùshang', 'Danh từ', 'trên đường đi', '回家路上注意安全，慢慢走。', 'Huí jiā lùshang zhùyì ānquán, mànman zǒu.', 'Trên đường về nhà chú ý an toàn, đi chậm thôi nhé.', 13),

    -- Lesson 18 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '站', 'zhàn', 'Danh từ / Động từ', 'trạm, ga; đứng', '下一站就是北京大学站了。', 'Xià yí zhàn jiù shì Běijīng Dàxué zhàn le.', 'Trạm tiếp theo chính là ga Đại học Bắc Kinh rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '车站', 'chēzhàn', 'Danh từ', 'bến xe, trạm xe', '车站前面有很多人正在等车。', 'Chēzhàn qiánmiàn yǒu hěn duō rén zhèngzài děngchē.', 'Phía trước bến xe có rất nhiều người đang đợi xe.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '火车站', 'huǒchēzhàn', 'Danh từ', 'nhà ga tàu hỏa', '坐地铁去火车站只需要十五分钟。', 'Zuò dìtiě qù huǒchēzhàn zhǐ xūyào shíwǔ fēnzhōng.', 'Đi tàu điện ngầm tới ga tàu hỏa chỉ mất 15 phút.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '公交车', 'gōngjiāochē', 'Danh từ', 'xe buýt (gọi tắt)', '坐十路公交车可以直接到医院门口。', 'Zuò shí lù gōngjiāochē kěyǐ zhíjiē dào yīyuàn ménkǒu.', 'Đi xe buýt tuyến số 10 có thể tới thẳng cổng bệnh viện.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '打车', 'dǎchē', 'Động từ', 'bắt xe (taxi)', '快要迟到了，我们还是打车去机场吧。', 'Kuàiyào chídào le, wǒmen háishi dǎchē qù jīchǎng ba.', 'Sắp muộn giờ rồi, chúng ta bắt taxi ra sân bay đi.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '机场', 'jīchǎng', 'Danh từ', 'sân bay', '爸爸开车送叔叔去机场了。', 'Bàba kāichē sòng shūshu qù jīchǎng le.', 'Bố lái xe đưa chú ra sân bay rồi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '机票', 'jīpiào', 'Danh từ', 'vé máy bay', '我在网上买好了下个月去北京的机票。', 'Wǒ zài wǎngshang mǎihǎo le xià gè yuè qù Běijīng de jīpiào.', 'Tôi đã mua xong vé máy bay đi Bắc Kinh tháng sau trên mạng rồi.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '票', 'piào', 'Danh từ', 'vé (tàu, xe, phim)', '这张火车票是明天早上八点的。', 'Zhè zhāng huǒchēpiào shì míngtiān zǎoshang bā diǎn de.', 'Tấm vé tàu hỏa này là chuyến 8 giờ sáng mai.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '门票', 'ménpiào', 'Danh từ', 'vé vào cửa', '这个公园不收门票，可以免费进去玩。', 'Zhège gōngyuán bù shōu ménpiào, kěyǐ miǎnfèi jìnqù wán.', 'Công viên này không thu vé vào cửa, có thể vào chơi miễn phí.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '飞', 'fēi', 'Động từ', 'bay', '这架飞机飞往上海，路上大约两个小时。', 'Zhè jià fēijī fēi wǎng Shànghǎi, lùshang dàyuē liǎng gè xiǎoshí.', 'Chuyến bay này bay tới Thượng Hải, mất khoảng hai tiếng đồng hồ.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '宾馆', 'bīnguǎn', 'Danh từ', 'nhà khách, khách sạn', '火车站旁边有一家很干净的宾馆。', 'Huǒchēzhàn pángbiān yǒu yì jiā hěn gānjìng de bīnguǎn.', 'Bên cạnh ga tàu có một khách sạn rất sạch sẽ.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '酒店', 'jiǔdiàn', 'Danh từ', 'khách sạn lớn', '我们预订的那家酒店离海边只有五分钟路。', 'Wǒmen yùdìng de nà jiā jiǔdiàn lí hǎibiān zhǐyǒu wǔ fēnzhōng lù.', 'Khách sạn chúng tôi đặt chỉ cách bờ biển năm phút đi bộ.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18), '外国', 'wàiguó', 'Danh từ', 'nước ngoài', '我在大学里认识了很多外国朋友。', 'Wǒ zài dàxué lǐ rènshi le hěn duō wàiguó péngyou.', 'Ở trường đại học tôi quen biết rất nhiều bạn nước ngoài.', 13),

    -- Lesson 19 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '爷爷', 'yéye', 'Danh từ', 'ông nội', '爷爷每天早上都去公园打太极拳。', 'Yéye měitiān zǎoshang dōu qù gōngyuán dǎ tàijíquán.', 'Ông nội mỗi sáng đều ra công viên tập thái cực quyền.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '奶奶', 'nǎinai', 'Danh từ', 'bà nội', '奶奶做的饺子全家人最喜欢吃！', 'Nǎinai zuò de jiǎozi quánjiārén zuì xǐhuan chī!', 'Sủi cảo bà nội làm cả nhà đều thích ăn nhất!', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '丈夫', 'zhàngfu', 'Danh từ', 'người chồng', '她丈夫是一家医院的医生。', 'Tā zhàngfu shì yì jiā yīyuàn de yīshēng.', 'Chồng của cô ấy là bác sĩ ở một bệnh viện.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '妻子', 'qīzi', 'Danh từ', 'người vợ', '王经理和妻子都是大学老师。', 'Wáng jīnglǐ hé qīzi dōu shì dàxué lǎoshī.', 'Giám đốc Vương và vợ đều là giảng viên đại học.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '姐姐', 'jiějie', 'Danh từ', 'chị gái', '我姐姐在北京的一家公司工作。', 'Wǒ jiějie zài Běijīng de yì jiā gōngsī gōngzuò.', 'Chị gái tôi làm việc ở một công ty tại Bắc Kinh.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '男孩儿', 'nánháir', 'Danh từ', 'cậu bé, bé trai', '那个踢足球的小男孩儿是我表弟。', 'Nàge tī zúqiú de xiǎo nánháir shì wǒ biǎodì.', 'Cậu bé đang đá bóng kia là em họ tôi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '女孩儿', 'nǚháir', 'Danh từ', 'cô bé, bé gái', '穿红色裙子的女孩儿画画画得很好。', 'Chuān hóngsè qúnzi de nǚháir huàhuà huà de hěn hǎo.', 'Cô bé mặc váy đỏ vẽ tranh rất đẹp.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '小孩儿', 'xiǎoháir', 'Danh từ', 'trẻ nhỏ, em bé', '周末公园里有很多小孩儿在玩儿。', 'Zhōumò gōngyuán lǐ yǒu hěn duō xiǎoháir zài wánr.', 'Cuối tuần trong công viên có rất nhiều em nhỏ đang vui chơi.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '小时候', 'xiǎoshíhou', 'Danh từ', 'hồi nhỏ, thời thơ ấu', '小时候爷爷经常给我讲很多好听的故事。', 'Xiǎoshíhou yéye jīngcháng gěi wǒ jiǎng hěn duō hǎotīng de gùshi.', 'Hồi nhỏ ông nội thường kể cho tôi nghe rất nhiều câu chuyện hay.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '从小', 'cóngxiǎo', 'Phó từ', 'từ nhỏ, từ bé', '她从小就对画画和中国书法很感兴趣。', 'Tā cóngxiǎo jiù duì huàhuà hé Zhōngguó shūfǎ hěn gǎn xìngqù.', 'Cô ấy từ bé đã rất hứng thú với hội họa và thư pháp Trung Quốc.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '自己', 'zìjǐ', 'Đại từ', 'tự mình, bản thân', '自己的事情应该自己做好，不要总麻烦别人。', 'Zìjǐ de shìqing yīnggāi zìjǐ zuò hǎo.', 'Việc của bản thân nên tự mình làm cho tốt.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19), '姓名', 'xìngmíng', 'Danh từ', 'họ và tên', '请在这张表格上面写上您的姓名和电话。', 'Qǐng zài zhè zhāng biǎogé shàngmiàn xiěshàng nín de xìngmíng hé diànhuà.', 'Xin vui lòng viết họ tên và số điện thoại của ngài lên bảng này.', 12),

    -- Lesson 20 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '教室', 'jiàoshì', 'Danh từ', 'phòng học, lớp học', '同学们都已经在教室里等老师上课了。', 'Tóngxuémen dōu yǐjīng zài jiàoshì lǐ děng lǎoshī shàngkè le.', 'Các bạn học đều đã ở trong lớp chờ thầy cô lên lớp rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '高中', 'gāozhōng', 'Danh từ', 'trung học phổ thông (cấp 3)', '妹妹今年十六岁，正在读高中一年级。', 'Mèimei jīnnián shíliù suì, zhèngzài dú gāozhōng yì niánjí.', 'Em gái năm nay 16 tuổi, đang học lớp 10 cấp 3.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '班', 'bān', 'Danh từ', 'lớp học; ca làm', '我们班一共有二十位同学学中文。', 'Wǒmen bān yígòng yǒu èrshí wèi tóngxué xué Zhōngwén.', 'Lớp chúng tôi có tổng cộng 20 bạn học tiếng Trung.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '开学', 'kāixué', 'Động từ', 'khai giảng, nhập học', '每年九月初学校就开学了。', 'Měi nián jiǔ yuè chū xuéxiào jiù kāixué le.', 'Đầu tháng 9 hằng năm trường học sẽ khai giảng.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '教', 'jiāo', 'Động từ', 'dạy học', '李老师教我们写汉字，教得非常清楚。', 'Lǐ lǎoshī jiāo wǒmen xiě Hànzì, jiāo de fēicháng qīngchu.', 'Cô Lý dạy chúng tôi viết chữ Hán, giảng cực kỳ rõ ràng.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '笔', 'bǐ', 'Danh từ', 'cây bút', '请问，谁有多余的笔借我用一下？', 'Qǐngwèn, shéi yǒu duōyú de bǐ jiè wǒ yòng yíxià?', 'Xin hỏi có ai thừa bút cho tôi mượn dùng chút không?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '铅笔', 'qiānbǐ', 'Danh từ', 'bút chì', '画画的时候，我先用铅笔打草稿。', 'Huàhuà de shíhou, wǒ xiān yòng qiānbǐ dǎ cǎogǎo.', 'Khi vẽ tranh, tôi dùng bút chì phác thảo trước.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '本子', 'běnzi', 'Danh từ', 'cuốn vở', '书包里放着两个本子和一本汉语书。', 'Shūbāo lǐ fàngzhe liǎng gè běnzi hé yì běn Hànyǔ shū.', 'Trong cặp sách có hai quyển vở và một quyển sách tiếng Hán.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '书包', 'shūbāo', 'Danh từ', 'cặp sách, ba lô', '弟弟的新书包是蓝色的，非常好看。', 'Dìdi de xīn shūbāo shì lánsè de, fēicháng hǎokàn.', 'Cặp sách mới của em trai màu xanh lam, rất đẹp.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '词', 'cí', 'Danh từ', 'từ ngữ, từ vựng', '请用今天学的新词造两个句子。', 'Qǐng yòng jīntiān xué de xīncí zào liǎng gè jùzi.', 'Hãy dùng từ mới học hôm nay đặt hai câu nhé.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '题', 'tí', 'Danh từ', 'câu hỏi, đề bài', '今天的考试一共有二十道题。', 'Jīntiān de kǎoshì yígòng yǒu èrshí dào tí.', 'Bài thi hôm nay có tổng cộng 20 câu hỏi.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '考', 'kǎo', 'Động từ', 'thi cử, kiểm tra', '这次期末考试他考得非常不错！', 'Zhè cì qīmò kǎoshì tā kǎo de fēicháng búcuò!', 'Kỳ thi cuối kỳ lần này cậu ấy làm bài rất tốt!', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20), '第一', 'dì yī', 'Số từ', 'thứ nhất', '她是班里汉语考第一的好学生！', 'Tā shì bān lǐ Hànyǔ kǎo dì yī de hǎo xuéshēng!', 'Bạn ấy là học sinh giỏi thi tiếng Hán đứng thứ nhất lớp!', 13),

    -- Lesson 21 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '完', 'wán', 'Động từ', 'xong, hết', '我已经写完今天所有的作业了。', 'Wǒ yǐjīng xiěwán jīntiān suǒyǒu de zuòyè le.', 'Tôi đã làm xong toàn bộ bài tập hôm nay rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '懂', 'dǒng', 'Động từ', 'hiểu rõ', '老师讲的很清楚，我全都听懂了。', 'Lǎoshī jiǎng de hěn qīngchu, wǒ quán dōu tīngdǒng le.', 'Thầy giáo giảng rất rõ ràng, tôi đều nghe hiểu cả rồi.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '错', 'cuò', 'Tính từ', 'sai, nhầm', '对不起，我刚才看错了你的名字。', 'Duìbuqǐ, wǒ gāngcái kàncuò le nǐ de míngzi.', 'Xin lỗi, vừa nãy tôi nhìn nhầm tên bạn rồi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '坏', 'huài', 'Tính từ', 'hỏng, xấu', '手机突然坏了，打不开网页了。', 'Shǒujī tūrán huài le, dǎbukāi wǎngyè le.', 'Điện thoại tự nhiên bị hỏng, không mở được trang web nữa.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '不错', 'búcuò', 'Tính từ', 'rất tốt, khá lắm, không tệ', '这家饭馆儿的味道很不错，价格也便宜。', 'Zhè jiā fànguǎnr de wèidào hěn búcuò, jiàgé yě piányi.', 'Hương vị của quán cơm này khá ngon, giá lại rẻ nữa.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '得', 'de', 'Trợ từ', 'đến mức (bổ ngữ trạng thái)', '他跑得比我们班任何同学都快。', 'Tā pǎo de bǐ wǒmen bān rènhé tóngxué dōu kuài.', 'Cậu ấy chạy nhanh hơn bất kỳ bạn nào trong lớp chúng tôi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '地', 'de', 'Trợ từ', 'một cách (nối trạng ngữ + V)', '大家都在教室里认真地复习功课。', 'Dàjiā dōu zài jiàoshì lǐ rènzhēn de fùxí gōngkè.', 'Mọi người đều đang chăm chú ôn bài trong lớp học.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '着', 'zhe', 'Trợ từ', 'đang duy trì trạng thái', '门口贴着一张红色的欢迎词。', 'Ménkǒu tiēzhe yì zhāng hóngsè de huānyíngcí.', 'Ở cửa đang dán một tấm biểu ngữ chào mừng màu đỏ.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '正', 'zhèng', 'Phó từ', 'đúng lúc đang', '我正打算给你打电话呢，你就来了！', 'Wǒ zhèng dǎsuàn gěi nǐ dǎ diànhuà ne, nǐ jiù lái le!', 'Tôi vừa đúng lúc định gọi điện cho bạn thì bạn tới ngay!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '千', 'qiān', 'Số từ', 'nghìn, ngàn', '这台电脑四千五百元，功能不错。', 'Zhè tái diànnǎo sìqiān wǔbǎi yuán, gōngnéng búcuò.', 'Chiếc máy tính này 4.500 tệ, tính năng rất ổn.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '万', 'wàn', 'Số từ', 'vạn, mười nghìn (10.000)', '这本小说一共有五万多字。', 'Zhè běn xiǎoshuō yígòng yǒu wǔ wàn duō zì.', 'Cuốn tiểu thuyết này tổng cộng có hơn năm vạn chữ.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '位', 'wèi', 'Lượng từ', 'vị, ngài (lượng từ kính trọng)', '请问，有几位客人要订位？', 'Qǐngwèn, yǒu jǐ wèi kèrén yào dìngwèi?', 'Xin hỏi có mấy vị khách muốn đặt bàn ạ?', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21), '名', 'míng', 'Danh từ / Lượng từ', 'tên gọi; lượng từ đếm người', '他是一名非常有经验的老师。', 'Tā shì yì míng fēicháng yǒu jīngyàn de lǎoshī.', 'Thầy ấy là một giáo viên có rất nhiều kinh nghiệm.', 13),

    -- Lesson 22 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '商场', 'shāngchǎng', 'Danh từ', 'trung tâm thương mại', '周末我和姐姐去大商场买衣服。', 'Zhōumò wǒ hé jiějie qù dà shāngchǎng mǎi yīfu.', 'Cuối tuần tôi và chị gái đi trung tâm thương mại lớn mua quần áo.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '饭馆', 'fànguǎn', 'Danh từ', 'quán cơm, tiệm ăn', '学校对面新开了一家越南菜饭馆。', 'Xuéxiào duìmiàn xīn kāi le yì jiā Yuènán cài fànguǎn.', 'Đối diện trường mới mở một quán cơm món Việt Nam.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '药店', 'yàodiàn', 'Danh từ', 'hiệu thuốc, nhà thuốc', '这条街前面左边就有一家二十四小时药店。', 'Zhè tiáo jiē qiánmiàn zuǒbiān jiù yǒu yì jiā èrshísì xiǎoshí yàodiàn.', 'Phía trước bên trái con phố này có một hiệu thuốc mở 24 giờ.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '肉', 'ròu', 'Danh từ', 'thịt', '爷爷年纪大了，喜欢吃炖得很软的肉。', 'Yéye niánjì dà le, xǐhuan chī dùn de hěn ruǎn de ròu.', 'Ông nội lớn tuổi rồi, thích ăn thịt hầm thật mềm.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '羊肉', 'yángròu', 'Danh từ', 'thịt dê, thịt cừu', '冬天的晚上吃一碗热羊肉汤最舒服了！', 'Dōngtiān de wǎnshang chī yì wǎn rè yángròutāng zuì shūfu le!', 'Buổi tối mùa đông ăn một bát canh thịt cừu nóng là tuyệt nhất!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '鱼', 'yú', 'Danh từ', 'con cá, món cá', '桌上有一条红烧鱼和两盘青菜。', 'Zhuō shàng yǒu yì tiáo hóngshāoyú hé liǎng pán qīngcài.', 'Trên bàn có một con cá kho tàu và hai đĩa rau xanh.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '西瓜', 'xīguā', 'Danh từ', 'dưa hấu', '夏天从冰箱里拿出冰西瓜吃，真甜！', 'Xiàtiān cóng bīngxiāng lǐ náchū bīng xīguā chī, zhēn tián!', 'Mùa hè lấy dưa hấu mát từ tủ lạnh ra ăn thật ngọt!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '面条', 'miàntiáo', 'Danh từ', 'mì sợi', '爸爸过生日的时候总是吃长寿面条。', 'Bàba guò shēngrì de shíhou zǒngshì chī chángshòu miàntiáo.', 'Sinh nhật bố bao giờ cũng ăn mì trường thọ.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '红茶', 'hóngchá', 'Danh từ', 'hồng trà (trà đen)', '下午茶时间来一杯热红茶吧。', 'Xiàwǔchá shíjiān lái yì bēi rè hóngchá ba.', 'Giờ trà chiều làm một tách hồng trà nóng nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '绿茶', 'lǜchá', 'Danh từ', 'trà xanh', '我爷爷非常喜欢喝新鲜的绿茶。', 'Wǒ yéye fēicháng xǐhuan hē xīnxiān de lǜchá.', 'Ông nội tôi vô cùng thích uống trà xanh tươi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '奶茶', 'nǎichá', 'Danh từ', 'trà sữa', '下课以后我们去商场喝一杯奶茶吧！', 'Xiàkè yǐhòu wǒmen qù shāngchǎng hē yì bēi nǎichá ba!', 'Tan học xong chúng ta tới trung tâm thương mại uống cốc trà sữa nhé!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22), '条', 'tiáo', 'Lượng từ', 'chiếc, con, dải (vật dài, cá, đường, quần)', '我新买了两条裤子和一条鱼。', 'Wǒ xīn mǎi le liǎng tiáo kùzi hé yì tiáo yú.', 'Tôi mới mua hai chiếc quần và một con cá.', 12),

    -- Lesson 23 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '手表', 'shǒubiǎo', 'Danh từ', 'đồng hồ đeo tay', '这块白色手表是妈妈送给我的生日礼物。', 'Zhè kuài báisè shǒubiǎo shì māma sòng gěi wǒ de shēngrì lǐwù.', 'Chiếc đồng hồ đeo tay màu trắng này là quà sinh nhật mẹ tặng tôi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '包', 'bāo', 'Động từ / Danh từ / Lượng từ', 'cái túi / gói, bọc / bao', '我的包里装着手机、笔和两本书。', 'Wǒ de bāo lǐ zhuāngzhe shǒujī, bǐ hé liǎng běn shū.', 'Trong túi của tôi có đựng điện thoại, bút và hai quyển sách.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '报纸', 'bàozhǐ', 'Danh từ', 'báo giấy', '早上爷爷喜欢一边喝茶一边看报纸。', 'Zǎoshang yéye xǐhuan yìbiān hē chá yìbiān kàn bàozhǐ.', 'Buổi sáng ông nội thích vừa uống trà vừa đọc báo.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '床', 'chuáng', 'Danh từ', 'cái giường', '起床以后我总是先把床整理干净。', 'Qǐchuáng yǐhòu wǒ zǒngshì xiān bǎ chuáng zhěnglǐ gānjìng.', 'Sau khi ngủ dậy tôi luôn dọn dẹp giường sạch sẽ trước tiên.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '洗', 'xǐ', 'Động từ', 'giặt, rửa', '吃饭以前一定别忘了洗干净手！', 'Chīfàn yǐqián yídìng bié wàng le xǐ gānjìng shǒu!', 'Trước khi ăn cơm nhất định đừng quên rửa sạch tay nhé!', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '上网', 'shàngwǎng', 'Động từ', 'lên mạng Internet', '我经常晚上上网查资料、看中文电影。', 'Wǒ jīngcháng wǎnshang shàngwǎng chá zīliào, kàn Zhōngwén diànyǐng.', 'Buổi tối tôi thường xuyên lên mạng tra tài liệu và xem phim Trung Quốc.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '网上', 'wǎngshang', 'Danh từ', 'trên mạng', '现在大家经常在网上买机票和订酒店。', 'Xiànzài dàjiā jīngcháng zài wǎngshang mǎi jīpiào hé dìng jiǔdiàn.', 'Hiện nay mọi người thường xuyên mua vé máy bay và đặt khách sạn trên mạng.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '事情', 'shìqing', 'Danh từ', 'sự việc, công việc', '明天上午有一件很重要的事情要办。', 'Míngtiān shàngwǔ yǒu yí jiàn hěn zhòngyào de shìqing yào bàn.', 'Sáng mai có một việc rất quan trọng cần giải quyết.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '生日', 'shēngrì', 'Danh từ', 'ngày sinh nhật', '祝你生日快乐，天天开心！', 'Zhù nǐ shēngrì kuàilè, tiāntiān kāixīn!', 'Chúc bạn sinh nhật vui vẻ, ngày nào cũng hạnh phúc!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '过年', 'guònián', 'Động từ', 'ăn Tết, đón năm mới', '过年的时候全家人都穿红衣服聚在一起。', 'Guònián de shíhou quánjiārén dōu chuān hóng yīfu jù zài yìqǐ.', 'Vào dịp ăn Tết cả gia đình đều mặc áo đỏ quây quần bên nhau.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '唱歌', 'chànggē', 'Động từ', 'ca hát', '周末朋友们常聚在一起唱歌、聊天。', 'Zhōumò péngyoumen cháng jù zài yìqǐ chànggē, liáotiān.', 'Cuối tuần bạn bè thường tụ tập hát hò và trò chuyện cùng nhau.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23), '快乐', 'kuàilè', 'Tính từ', 'vui vẻ, hạnh phúc', '新年快乐！祝您身体健康！', 'Xīnnián kuàilè! Zhù nín shēntǐ jiànkāng!', 'Chúc mừng năm mới vui vẻ! Chúc ngài dồi dào sức khỏe!', 12),

    -- Lesson 24 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '头', 'tóu', 'Danh từ', 'cái đầu', '弟弟踢球的时候不小心撞了一下头。', 'Dìdi tīqiú de shíhou bù xiǎoxīn zhuàng le yíxià tóu.', 'Em trai lúc đá bóng lỡ đụng nhẹ vào đầu.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '眼睛', 'yǎnjing', 'Danh từ', 'đôi mắt', '看手机时间太长，眼睛会觉得很累。', 'Kàn shǒujī shíjiān tài cháng, yǎnjing huì juéde hěn lèi.', 'Xem điện thoại lâu quá mắt sẽ cảm thấy rất mỏi.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '手', 'shǒu', 'Danh từ', 'bàn tay', '进门以后请先去洗手间洗手。', 'Jìnmén yǐhòu qǐng xiān qù xǐshǒujiān xǐshǒu.', 'Sau khi vào nhà xin vui lòng vào nhà vệ sinh rửa tay trước.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '疼', 'téng', 'Tính từ', 'đau, nhức', '今天有点儿冷，爷爷的腿又开始疼了。', 'Jīntiān yǒudiǎnr lěng, yéye de tuǐ yòu kāishǐ téng le.', 'Hôm nay hơi lạnh, chân ông nội lại bắt đầu đau rồi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '个子', 'gèzi', 'Danh từ', 'vóc dáng, chiều cao', '我哥哥个子很高，有一米八。', 'Wǒ gēge gèzi hěn gāo, yǒu yì mǐ bā.', 'Anh trai tôi vóc dáng rất cao, cao một mét tám.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '高', 'gāo', 'Tính từ', 'cao', '这座山比那座山高得多！', 'Zhè zuò shān bǐ nà zuò shān gāo de duō!', 'Ngọn núi này cao hơn ngọn núi kia nhiều lắm!', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '鸟', 'niǎo', 'Danh từ', 'con chim', '早上树上有几只小鸟在快乐地唱歌。', 'Zǎoshang shù shàng yǒu jǐ zhī xiǎo niǎo zài kuàilè de chànggē.', 'Buổi sáng trên cây có mấy chú chim nhỏ đang hót vang vui vẻ.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '花', 'huā', 'Danh từ / Động từ', 'bông hoa; tiêu tốn', '阳台上开着红花和黄花，真好看！', 'Yángtái shàng kāizhe hónghuā hé huánghuā, zhēn hǎokàn!', 'Trên ban công đang nở hoa đỏ và hoa vàng, đẹp thật đấy!', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '画', 'huà', 'Động từ / Danh từ', 'vẽ; bức tranh', '这幅花鸟画是我妹妹用铅笔画的。', 'Zhè fú huāniǎohuà shì wǒ mèimei yòng qiānbǐ huà de.', 'Bức tranh hoa chim này là em gái tôi vẽ bằng bút chì đấy.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '白', 'bái', 'Tính từ', 'trắng', '冬天的雪白白的，看起来真漂亮。', 'Dōngtiān de xuě báibái de, kàn qǐlái zhēn piàoliang.', 'Tuyết mùa đông trắng muốt, nhìn thật đẹp.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '黑', 'hēi', 'Tính từ', 'đen, tối', '冬天五点半天就已经黑了。', 'Dōngtiān wǔ diǎn bàn tiān jiù yǐjīng hēi le.', 'Mùa đông 5 giờ rưỡi trời đã tối đen rồi.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24), '红', 'hóng', 'Tính từ', 'đỏ', '这朵红花开得真艳丽。', 'Zhè duǒ hónghuā kāi de zhēn yànlì.', 'Bông hoa đỏ này nở rực rỡ thật.', 12),

    -- Lesson 25 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '跑', 'pǎo', 'Động từ', 'chạy', '他每天早上沿着河边跑五公里。', 'Tā měitiān zǎoshang yánzhe hébiān pǎo wǔ gōnglǐ.', 'Mỗi sáng anh ấy chạy dọc bờ sông năm cây số.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '踢', 'tī', 'Động từ', 'đá, sút', '下午我们一起去操场踢球吧！', 'Xiàwǔ wǒmen yìqǐ qù cāochǎng tīqiú ba!', 'Chiều nay chúng ta cùng ra sân đá bóng nhé!', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '游', 'yóu', 'Động từ', 'bơi, du ngoạn', '这条鱼在水里游得真快！', 'Zhè tiáo yú zài shuǐ lǐ yóu de zhēn kuài!', 'Con cá này bơi trong nước nhanh thật!', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '球', 'qiú', 'Danh từ', 'quả bóng', '快把球传给我！', 'Kuài bǎ qiú chuán gěi wǒ!', 'Mau chuyền bóng cho tôi!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '篮球', 'lánqiú', 'Danh từ', 'bóng rổ', '哥哥比我高，他打篮球打得真好。', 'Gēge bǐ wǒ gāo, tā dǎ lánqiú dǎ de zhēn hǎo.', 'Anh trai cao hơn tôi, anh ấy chơi bóng rổ giỏi thật.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '足球', 'zúqiú', 'Danh từ', 'bóng đá', '爸爸最喜欢在周末看足球比赛。', 'Bàba zuì xǐhuan zài zhōumò kàn zúqiú bǐsài.', 'Bố thích nhất xem trận đấu bóng đá vào cuối tuần.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '晴', 'qíng', 'Tính từ', 'nắng ráo, quang đãng', '昨天阴天下雨，今天天气终于晴了。', 'Zuótiān yīntiān xià yǔ, jīntiān tiānqì zhōngyú qíng le.', 'Hôm qua trời âm u mưa, hôm nay cuối cùng trời cũng hửng nắng rồi.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '阴', 'yīn', 'Tính từ', 'âm u, nhiều mây', '今天天有点儿阴，可能要下大雨。', 'Jīntiān tiān yǒudiǎnr yīn, kěnéng yào xià dà yǔ.', 'Hôm nay trời hơi âm u, có lẽ sắp mưa to.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '打', 'dǎ', 'Động từ', 'đánh, gọi (điện), bắt (xe)', '记得下了飞机以后给我打个电话。', 'Jìde xià le fēijī yǐhòu gěi wǒ dǎ gè diànhuà.', 'Nhớ sau khi xuống máy bay thì gọi cho tôi một cuộc nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '打开', 'dǎkāi', 'Động từ', 'mở, bật ra', '请大家打开汉语书第十页。', 'Qǐng dàjiā dǎkāi Hànyǔ shū dì shí yè.', 'Mời mọi người mở sách tiếng Hán trang thứ 10.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '拿', 'ná', 'Động từ', 'cầm, lấy, mang', '请问，我的包能帮我拿进来吗？', 'Qǐngwèn, wǒ de bāo néng bāng wǒ ná jìnlái ma?', 'Xin hỏi có thể giúp tôi cầm túi vào trong không?', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25), '动', 'dòng', 'Động từ', 'cử động, chạm vào', '照相的时候大家千万别动！', 'Zhàoxiàng de shíhou dàjiā qiānwàn bié dòng!', 'Lúc chụp ảnh mọi người tuyệt đối đừng nhúc nhích nhé!', 12),

    -- Lesson 26 (13)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '笑', 'xiào', 'Động từ', 'cười, mỉm cười', '听到这个笑话，大家都开心地笑了起来。', 'Tīngdào zhège xiàohua, dàjiā dōu kāixīn de xiào le qǐlái.', 'Nghe câu chuyện cười này, mọi người đều vui vẻ bật cười.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '不好意思', 'bù hǎoyìsi', 'Động từ / Cụm từ', 'ngại ngùng, xin lỗi (lịch sự)', '不好意思，请问洗手间在几楼？', 'Bù hǎoyìsi, qǐngwèn xǐshǒujiān zài jǐ lóu?', 'Ngại quá, xin hỏi nhà vệ sinh ở tầng mấy ạ?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '没意思', 'méi yìsi', 'Tính từ', 'nhàm chán, vô vị', '整天在家只看电视太没意思了。', 'Zhěngtiān zài jiā zhǐ kàn diànshì tài méi yìsi le.', 'Cả ngày ở nhà chỉ xem tivi chán quá đi mất.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '别', 'bié', 'Phó từ', 'đừng, không được', '考试时间快到了，别忘记带铅笔！', 'Kǎoshì shíjiān kuài dào le, bié wàngjì dài qiānbǐ!', 'Sắp tới giờ thi rồi, đừng quên mang bút chì nhé!', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '让', 'ràng', 'Động từ', 'bảo, khiến, nhường', '医生让我多喝热水，按时吃药。', 'Yīshēng ràng wǒ duō hē rè shuǐ, ànshí chī yào.', 'Bác sĩ bảo tôi uống nhiều nước nóng và uống thuốc đúng giờ.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '帮', 'bāng', 'Động từ', 'giúp đỡ', '你能帮我打开这扇窗户吗？', 'Nǐ néng bāng wǒ dǎkāi zhè shàn chuānghu ma?', 'Bạn có thể giúp tôi mở cánh cửa sổ này ra không?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '跟', 'gēn', 'Giới từ', 'cùng, với, theo', '我周末想跟朋友去爬山。', 'Wǒ zhōumò xiǎng gēn péngyou qù páshān.', 'Cuối tuần tôi muốn đi leo núi cùng bạn bè.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '等', 'děng', 'Động từ', 'chờ, đợi', '请等我五分钟，我马上下来！', 'Qǐng děng wǒ wǔ fēnzhōng, wǒ mǎshàng xiàlái!', 'Hãy đợi tôi 5 phút, tôi xuống ngay đây!', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '送', 'sòng', 'Động từ', 'tặng, gửi, tiễn', '哥哥送给我一支非常好看的新笔。', 'Gēge sòng gěi wǒ yì zhī fēicháng hǎokàn de xīn bǐ.', 'Anh trai tặng cho tôi một cây bút mới vô cùng đẹp.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '忘', 'wàng', 'Động từ', 'quên', '昨天太忙了，我差点儿忘了给您发邮件。', 'Zuótiān tài máng le, wǒ chàdiǎnr wàng le gěi nín fā yóujiàn.', 'Hôm qua bận quá, suýt chút nữa tôi quên gửi email cho ngài.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '啊', 'a', 'Trợ từ', 'à, ừ, ồ, quá!', '今天这公园的风景真美啊！', 'Jīntiān zhè gōngyuán de fēngjǐng zhēn měi a!', 'Phong cảnh công viên hôm nay đẹp quá đi!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '但', 'dàn', 'Liên từ', 'nhưng, nhưng mà', '外面很冷，但教室里很暖和。', 'Wàimiàn hěn lěng, dàn jiàoshì lǐ hěn nuǎnhuo.', 'Bên ngoài rất lạnh, nhưng trong phòng học rất ấm áp.', 12),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26), '间', 'jiān', 'Lượng từ / Danh từ', 'gian, căn (phòng); khoảng giữa', '这间卧室又大又亮堂。', 'Zhè jiān wòshì yòu dà yòu liàngtang.', 'Căn phòng ngủ này vừa rộng vừa sáng sủa.', 13),

    -- Lesson 27 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '为什么', 'wèishénme', 'Đại từ', 'tại sao, vì sao', '你为什么今天这么早来教室？', 'Nǐ wèishénme jīntiān zhème zǎo lái jiàoshì?', 'Tại sao hôm nay bạn tới lớp học sớm thế?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '从', 'cóng', 'Giới từ', 'từ (thời gian, địa điểm)', '我从八点开始复习汉语生词。', 'Wǒ cóng bā diǎn kāishǐ fùxí Hànyǔ shēngcí.', 'Tôi bắt đầu ôn từ mới tiếng Hán từ 8 giờ.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '快要', 'kuàiyào', 'Phó từ', 'sắp, sắp sửa', '快要过年了，商场里真热闹！', 'Kuàiyào guònián le, shāngchǎng lǐ zhēn rènào!', 'Sắp ăn Tết rồi, trong trung tâm thương mại nhộn nhịp thật!', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '一会儿', 'yíhuìr', 'Danh từ / Số lượng từ', 'một lát, một chốc', '你先坐一会儿，老板马上就回来了。', 'Nǐ xiān zuò yíhuìr, lǎobǎn mǎshàng jiù huílái le.', 'Bạn ngồi chờ một lát đi, sếp sắp quay lại ngay rồi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '这么', 'zhème', 'Đại từ', 'như thế này, đến thế', '你怎么写得这么快、这么好看？', 'Nǐ zěnme xiě de zhème kuài, zhème hǎokàn?', 'Sao bạn viết nhanh thế, đẹp thế này cơ chứ?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '这样', 'zhèyàng', 'Đại từ', 'như vậy, như thế này', '这样做不仅容易懂，而且不容易错。', 'Zhèyàng zuò bùjǐn róngyì dǒng, érqiě bù róngyì cuò.', 'Làm như vậy không những dễ hiểu mà còn không dễ sai.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '那么', 'nàme', 'Đại từ / Liên từ', 'như thế; vậy thì', '今天天气那么好，我们一起出去玩吧！', 'Jīntiān tiānqì nàme hǎo, wǒmen yìqǐ chūqù wán ba!', 'Hôm nay thời tiết đẹp thế kia, chúng ta cùng ra ngoài chơi nhé!', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '那样', 'nàyàng', 'Đại từ', 'như thế kia, giống như vậy', '我希望能像他那样说一口流利的中文。', 'Wǒ xīwàng néng xiàng tā nàyàng shuō yì kǒu liúlì de Zhōngwén.', 'Tôi hy vọng có thể nói tiếng Trung trôi chảy như anh ấy vậy.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '周', 'zhōu', 'Danh từ', 'tuần, tuần lễ', '下周一上午九点我们班有汉语考试。', 'Xià zhōuyī shàngwǔ jiǔ diǎn wǒmen bān yǒu Hànyǔ kǎoshì.', '9 giờ sáng thứ Hai tuần sau lớp chúng ta có bài thi tiếng Hán.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '时', 'shí', 'Danh từ', 'lúc, khi, thời gian', '出国旅游时，记得带上机票和酒店地址。', 'Chūguó lǚyóu shí, jìde dàishàng jīpiào hé jiǔdiàn dìzhǐ.', 'Lúc đi du lịch nước ngoài nhớ mang theo vé máy bay và địa chỉ khách sạn.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '日', 'rì', 'Danh từ / Lượng từ', 'ngày (lịch); mặt trời', '2026年10月1日是国庆节，商场非常热闹。', 'Èr líng èr liù nián shí yuè yī rì shì Guóqìngjié.', 'Ngày 1 tháng 10 là Quốc khánh, trung tâm thương mại rất nhộn nhịp.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27), '开始', 'kāishǐ', 'Động từ', 'bắt đầu', '从今天开始，我要认真努力完成每一课！', 'Cóng jīntiān kāishǐ, wǒ yào rènzhēn nǔlì wánchéng měi yí kè!', 'Bắt đầu từ hôm nay tôi sẽ chăm chỉ nỗ lực hoàn thành từng bài học!', 12);

-- Auto-populate vocab_hanzi_map for Lessons 16-27
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HSK2_V3' AND l.lesson_number BETWEEN 16 AND 27
ON CONFLICT DO NOTHING;

-- Insert 24 Grammar Points (2 per lesson across Lessons 16-27)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    -- Lesson 16
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'Bổ ngữ xu hướng đơn & kép với 来 / 去', 'Động từ (出/进/回/过/起) + 来 / 去',
     '来 chỉ hướng tiến lại gần phía người nói (回来, 进来, 出来); 去 chỉ hướng đi ra xa người nói (回去, 进去, 出去). Nếu có tân ngữ chỉ địa điểm thì đặt TRƯỚC 来/去 (回家去, 进教室来).',
     '[{"zh":"外面太冷了，请大家进来吧！","pinyin":"Wàimiàn tài lěng le, qǐng dàjiā jìnlái ba!","vi":"Bên ngoài lạnh quá, mời mọi người vào đây đi!"},{"zh":"妈妈买菜回来了，我们帮忙拿东西。","pinyin":"Māma mǎicài huílái le, wǒmen bāngmáng ná dōngxi.","vi":"Mẹ đi chợ về rồi, chúng ta giúp cầm đồ nhé."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'Cách dùng 起来 & Cụm 出门 / 出国 / 门口', 'Động từ / Tính từ + 起来 · 在 + Địa điểm + 门口',
     '起来 vừa có nghĩa đen "đứng/ngồi dậy", vừa dùng sau động từ/tính từ để chỉ hành động/trạng thái bắt đầu (笑起来: bật cười). 门口 đứng sau tên địa điểm chỉ ngay trước cổng.',
     '[{"zh":"同学们看到老师进来都站起来了。","pinyin":"Tóngxuémen kàndào lǎoshī jìnlái dōu zhàn qǐlái le.","vi":"Các bạn học thấy thầy giáo vào đều đứng dậy cả rồi."},{"zh":"我们在学校门口等你一起去。","pinyin":"Wǒmen zài xuéxiào ménkǒu děng nǐ yìqǐ qù.","vi":"Chúng tôi đợi bạn ở cổng trường cùng đi."}]'::jsonb, 2),

    -- Lesson 17
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'Bổ ngữ xu hướng lên xuống: 上来 / 上去 / 下来 / 下去', 'Động từ + 上/下 + 来/去',
     '上/下 kết hợp 来/去 xác định rõ người nói đang ở trên lầu (gọi 上来 / xuống 下去) hay ở dưới đất (lên 上去 / gọi 下来).',
     '[{"zh":"我在三楼，你快上来吧！","pinyin":"Wǒ zài sān lóu, nǐ kuài shànglái ba!","vi":"Tôi ở tầng ba, bạn mau lên đây nhé!"},{"zh":"楼下的公交车快来了，我们下去吧。","pinyin":"Lóuxià de gōngjiāochē kuài lái le, wǒmen xiàqù ba.","vi":"Xe buýt dưới lầu sắp tới rồi, chúng ta xuống đi."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'Phương vị từ 上面 / 下面 / 外面 & Chỉ hướng 左 / 右', 'Danh từ + 上面/下面 · 向/往 + 左/右 + Động từ',
     '上面/下面/外面 đặt sau danh từ chỉ vị trí tương đối (桌子上/上面). Trong văn nói thường thêm 路上 để chỉ "trên đường đi".',
     '[{"zh":"桌子上面放着本子和铅笔。","pinyin":"Zhuōzi shàngmiàn fàngzhe běnzi hé qiānbǐ.","vi":"Trên mặt bàn có để vở và bút chì."},{"zh":"回家的路上记得注意安全。","pinyin":"Huí jiā de lùshang jìde zhùyì ānquán.","vi":"Trên đường về nhà nhớ chú ý an toàn."}]'::jsonb, 2),

    -- Lesson 18
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'Từ vựng đi lại: 车站 / 火车站 / 机场 / 票 / 门票 / 机票', '买 + 机票 / 门票 · 坐 + 公交车 / 地铁 · 打车',
     'Phân biệt các loại vé: 机票 (vé máy bay), 火车票 (vé tàu), 门票 (vé vào cổng công viên/khu tham quan). 打车 là động từ ly hợp nghĩa là bắt taxi.',
     '[{"zh":"我在网上买了两张去北京的机票。","pinyin":"Wǒ zài wǎngshang mǎi le liǎng zhāng qù Běijīng de jīpiào.","vi":"Tôi đã mua hai tấm vé máy bay đi Bắc Kinh trên mạng."},{"zh":"离机场有点儿远，我们打车去吧。","pinyin":"Lí jīchǎng yǒudiǎnr yuǎn, wǒmen dǎchē qù ba.","vi":"Cách sân bay hơi xa chút, chúng ta bắt taxi đi nhé."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'Phân biệt 宾馆 vs 酒店 & Động từ 飞往', '住 + 宾馆 / 酒店 · 飞机飞往 + Địa điểm',
     '宾馆 chỉ nhà khách/khách sạn tầm trung; 酒店 dùng cho khách sạn hiện đại hoặc cao cấp. 飞 dùng với phương hướng 飞往 (bay tới) hoặc 坐飞机.',
     '[{"zh":"火车站旁边有一家干净又便宜的宾馆。","pinyin":"Huǒchēzhàn pángbiān yǒu yì jiā gānjìng yòu piányi de bīnguǎn.","vi":"Bên cạnh ga tàu có một khách sạn vừa sạch vừa rẻ."},{"zh":"明天一早我们就飞往上海出差。","pinyin":"Míngtiān yìzǎo wǒmen jiù fēi wǎng Shànghǎi chūchāi.","vi":"Sáng sớm mai chúng tôi sẽ bay đi Thượng Hải công tác."}]'::jsonb, 2),

    -- Lesson 19
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'Phân biệt 小时候 vs 从小', '小时候 + Kỷ niệm · 从小 + 就 + Thói quen kéo dài',
     '小时候 là danh từ thời gian ("hồi còn nhỏ"); 从小 là phó từ mang nghĩa "từ nhỏ đến tận bây giờ" (thường đi cùng phó từ 就).',
     '[{"zh":"小时候奶奶常常在晚上给我讲故事。","pinyin":"Xiǎoshíhou nǎinai chángcháng zài wǎnshang gěi wǒ jiǎng gùshi.","vi":"Hồi nhỏ bà nội thường hay kể chuyện cho tôi nghe vào buổi tối."},{"zh":"他从小就喜欢跟爷爷一起跑步。","pinyin":"Tā cóngxiǎo jiù xǐhuan gēn yéye yìqǐ pǎobù.","vi":"Cậu ấy từ bé đã thích chạy bộ cùng ông nội."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'Đại từ phản thân 自己 & Xưng hô 丈夫 / 妻子', '自己 + Động từ · 自己的 + Danh từ',
     '自己 có thể đứng một mình hoặc đi sau đại từ nhân xưng để nhấn mạnh ("chính bản thân..."). Khi nói trang trọng dùng 丈夫/妻子.',
     '[{"zh":"自己的作业应该自己认真写完。","pinyin":"Zìjǐ de zuòyè yīnggāi zìjǐ rènzhēn xiěwán.","vi":"Bài tập của mình thì nên tự mình chăm chỉ viết xong."},{"zh":"张老师和他的妻子都是非常热心的人。","pinyin":"Zhāng lǎoshī hé tā de qīzi dōu shì fēicháng rèxīn de rén.","vi":"Thầy Trương và vợ thầy đều là những người rất nhiệt tình."}]'::jsonb, 2),

    -- Lesson 20
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'Tân ngữ kép với động từ 教 & Câu hỏi 第一 / 考', '教 + Ai + Môn học · 考 + Kết quả / 第一',
     '教 nhận hai tân ngữ (教我们汉字) và âm đọc trong dạy học là jiāo (thanh 1). 第一 biểu thị thứ tự đứng đầu.',
     '[{"zh":"王老师教我们中国书法，教得很好。","pinyin":"Wáng lǎoshī jiāo wǒmen Zhōngguó shūfǎ, jiāo de hěn hǎo.","vi":"Thầy Vương dạy chúng tôi thư pháp Trung Quốc rất hay."},{"zh":"她这次汉语考试又考了第一名！","pinyin":"Tā zhè cì Hànyǔ kǎoshì yòu kǎo le dì yī míng!","vi":"Kỳ thi tiếng Hán lần này bạn ấy lại đạt hạng nhất!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'Từ vựng trường học: 教室 / 高中 / 班 / 开学 & Đồ dùng', '在 + 教室 / 班里 · 书包里有 + 铅笔 / 本子',
     'Phân biệt 学校 (trường học), 高中 (cấp 3), 教室 (phòng học) và 班 (lớp sinh hoạt). 笔 nói chung về bút, 铅笔 là bút chì.',
     '[{"zh":"开学以后，我们班新来了两位同学。","pinyin":"Kāixué yǐhòu, wǒmen bān xīn lái le liǎng wèi tóngxué.","vi":"Sau khi khai giảng, lớp chúng tôi mới có thêm hai bạn học."},{"zh":"请拿出本子和铅笔做今天的练习题。","pinyin":"Qǐng náchū běnzi hé qiānbǐ zuò jīntiān de liànxítí.","vi":"Hãy lấy vở và bút chì ra làm đề luyện tập hôm nay."}]'::jsonb, 2),

    -- Lesson 21
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'Phân biệt trợ từ kết cấu 得 vs 地 (và 的)', 'V + 得 + Mức độ · Trạng ngữ + 地 + V · Định ngữ + 的 + N',
     'Cả 得 và 地 đều đọc thanh nhẹ "de" nhưng chức năng hoàn toàn khác: 地 đứng TRƯỚC động từ mô tả cách thức (认真地写); 得 đứng SAU động từ đánh giá kết quả/mức độ (写得不错).',
     '[{"zh":"同学们都在教室里认真地练习写汉字。","pinyin":"Tóngxuémen dōu zài jiàoshì lǐ rènzhēn de liànxí xiě Hànzì.","vi":"Các bạn học đều đang chăm chú luyện viết chữ Hán trong lớp."},{"zh":"这次考试你考得真不错！","pinyin":"Zhè cì kǎoshì nǐ kǎo de zhēn búcuò!","vi":"Kỳ thi lần này bạn làm bài rất tốt đấy!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'Số lớn 千 / 万 & Lượng từ 位 / 名', 'Số + 千 / 万 · 一位老师 · 两名学生',
     'Tiếng Trung ngắt bậc theo 4 chữ số: 10.000 đọc là 一万 (không nói 十千!). 位 mang sắc thái kính trọng khi đếm người, 名 dùng trang trọng trong văn viết/giới thiệu nghề nghiệp.',
     '[{"zh":"这家商场每天有一万多名客人。","pinyin":"Zhè jiā shāngchǎng měitiān yǒu yí wàn duō míng kèrén.","vi":"Trung tâm thương mại này mỗi ngày có hơn một vạn khách."},{"zh":"这三位都是我们学校教中文的老师。","pinyin":"Zhè sān wèi dōu shì wǒmen xuéxiào jiāo Zhōngwén de lǎoshī.","vi":"Ba vị này đều là thầy cô dạy tiếng Trung của trường chúng tôi."}]'::jsonb, 2),

    -- Lesson 22
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'Địa điểm tiêu dùng: 商场 / 饭馆 / 药店 & Món ăn 羊肉 / 鱼', '去 + 商场/饭馆/药店 · 一条鱼 / 一碗面条',
     'Lượng từ 条 dùng rất linh hoạt cho vật thon dài như 条鱼 (con cá), 两条裤子 (hai chiếc quần), 一条路 (con đường).',
     '[{"zh":"周末爸爸去饭馆点了一条鱼和羊肉。","pinyin":"Zhōumò bàba qù fànguǎn diǎn le yì tiáo yú hé yángròu.","vi":"Cuối tuần bố tới quán ăn gọi một con cá và thịt cừu."},{"zh":"这家药店就在那家大商场的旁边。","pinyin":"Zhè jiā yàodiàn jiù zài nà jiā dà shāngchǎng de pángbiān.","vi":"Hiệu thuốc này ở ngay bên cạnh trung tâm thương mại lớn kia."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'Đồ uống & Hoa quả: 红茶 / 绿茶 / 奶茶 / 西瓜', '一杯热红茶 / 绿茶 / 冰奶茶 · 吃西瓜',
     'Phân biệt các loại trà quen thuộc: 红茶 (hồng trà/trà đen), 绿茶 (trà xanh), 奶茶 (trà sữa).',
     '[{"zh":"夏天吃一块冰西瓜，再喝一杯奶茶，太舒服了！","pinyin":"Xiàtiān chī yí kuài bīng xīguā, zài hē yì bēi nǎichá, tài shūfu le!","vi":"Mùa hè ăn miếng dưa hấu mát rồi uống cốc trà sữa thật thoải mái!"},{"zh":"请问您喜欢喝绿茶还是红茶？","pinyin":"Qǐngwèn nín xǐhuan hē lǜchá háishi hóngchá?","vi":"Xin hỏi ngài thích uống trà xanh hay hồng trà ạ?"}]'::jsonb, 2),

    -- Lesson 23
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'Phân biệt 上网 (động từ) vs 网上 (danh từ nơi chốn)', '在家上网 · 在网上 + Động từ',
     '上网 là động-tân ngữ ("lên mạng"); 网上 là từ chỉ nơi chốn ("trên mạng"), thường đi sau giới từ 在 (在网上查资料/买东西).',
     '[{"zh":"我每天晚上都上网看半个小时新闻。","pinyin":"Wǒ měitiān wǎnshang dōu shàngwǎng kàn bàn gè xiǎoshí xīnwén.","vi":"Mỗi tối tôi đều lên mạng đọc tin tức nửa tiếng đồng hồ."},{"zh":"在网上买机票不仅快而且还很便宜。","pinyin":"Zài wǎngshang mǎi jīpiào bùjǐn kuài érqiě hái hěn piányi.","vi":"Mua vé máy bay trên mạng không những nhanh mà còn rất rẻ."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'Lễ Tết & Chúc mừng: 过年 / 生日快乐 & Đồ dùng 手表 / 包 / 报纸', '祝你 + 生日/新年 + 快乐 · 一块手表',
     'Lượng từ của 手表 là 块 (一块手表); lượng từ của 报纸 là 张 (一张报纸).',
     '[{"zh":"过年的时候奶奶送给我一块新手表！","pinyin":"Guònián de shíhou nǎinai sòng gěi wǒ yí kuài xīn shǒubiǎo!","vi":"Dịp ăn Tết bà nội tặng cho tôi một chiếc đồng hồ đeo tay mới!"},{"zh":"爷爷坐在床上或者阳台看报纸。","pinyin":"Yéye zuò zài chuáng shàng huòzhě yángtái kàn bàozhǐ.","vi":"Ông nội ngồi trên giường hoặc ngoài ban công đọc báo."}]'::jsonb, 2),

    -- Lesson 24
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'Bộ phận cơ thể + 疼 & Mô tả vóc dáng 个子 + 高', '头 / 眼睛 / 手 + 疼 · 个子很高',
     'Để diễn tả bộ phận nào bị đau, đặt trực tiếp danh từ bộ phận cơ thể làm chủ ngữ trước 疼 (头疼, 眼睛疼, 手疼).',
     '[{"zh":"天天看电脑，今天眼睛有点儿疼。","pinyin":"Tiāntiān kàn diànnǎo, jīntiān yǎnjing yǒudiǎnr téng.","vi":"Ngày nào cũng nhìn máy tính, hôm nay mắt hơi đau nhức chút."},{"zh":"那个高个子的男孩儿喜欢画花和鸟。","pinyin":"Nàge gāo gèzi de nánháir xǐhuan huà huā hé niǎo.","vi":"Cậu bé dáng cao kia thích vẽ hoa và chim."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'Phân biệt 花 (danh từ hoa vs động từ tiêu tốn) & Màu đơn 白/黑/红', '一朵红花 · 花 + Thời gian/Tiền + V · 黑天',
     '花 làm danh từ là "bông hoa"; làm động từ là "tiêu tốn thời gian/tiền bạc" (我花了一个小时复习). 黑 vừa là màu đen vừa mang nghĩa trời tối (天黑了).',
     '[{"zh":"我昨天花了两百元买了一双黑鞋。","pinyin":"Wǒ zuótiān huā le liǎngbǎi yuán mǎi le yì shuāng hēi xié.","vi":"Hôm qua tôi tiêu hai trăm tệ mua một đôi giày đen."},{"zh":"阳台上开了白花和红花，真美！","pinyin":"Yángtái shàng kāi le báihuā hé hónghuā, zhēn měi!","vi":"Trên ban công nở hoa trắng và hoa đỏ, đẹp thật!"}]'::jsonb, 2),

    -- Lesson 25
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'Động từ đơn sắc nét: 跑 / 踢 / 游 / 打 / 拿 / 动', '打球 / 踢球 · 拿 + Đồ · 打开 + Cửa/Sách',
     '打 là động từ cực kỳ đa năng: 打篮球 (chơi bóng rổ), 打电话 (gọi điện), 打车 (bắt taxi), 打开 (mở ra). 踢 dùng cho các môn bằng chân như 踢足球.',
     '[{"zh":"请打开窗户让新鲜空气进来。","pinyin":"Qǐng dǎkāi chuānghu ràng xīnxiān kōngqì jìnlái.","vi":"Hãy mở cửa sổ ra cho không khí trong lành lùa vào."},{"zh":"下雨以前天总是有点儿阴。","pinyin":"Xià yǔ yǐqián tiān zǒngshì yǒudiǎnr yīn.","vi":"Trước khi mưa trời luôn hơi âm u."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'Kết hợp bổ ngữ xu hướng với 拿 / 跑 / 游', '拿 + 过来 / 进来 / 出去 · 跑回来 / 游过来',
     'Ghép động từ đơn với bổ ngữ xu hướng tạo biểu đạt sinh động như 拿过来 (cầm lại đây), 跑出去 (chạy ra ngoài).',
     '[{"zh":"鱼儿在水里自由自在地游过来游过去。","pinyin":"Yúr zài shuǐ lǐ zìyóuzìzài de yóu guòlái yóu guòqù.","vi":"Đàn cá bơi qua bơi lại tự do tự tại dưới nước."},{"zh":"请把桌上的本子拿过来给我看一下。","pinyin":"Qǐng bǎ zhuō shàng de běnzi ná guòlái gěi wǒ kàn yíxià.","vi":"Làm ơn cầm quyển vở trên bàn lại đây cho tôi xem chút."}]'::jsonb, 2),

    -- Lesson 26
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'Cụm biểu cảm giao tiếp: 不好意思 / 没意思 & Khuyên nhủ 别', '不好意思，请问… · 别 + Động từ + (了)',
     '不好意思 dùng để xin lỗi nhẹ nhàng hoặc hỏi đường lịch sự ("Ngại quá..."). 别 = 不要 (đừng), luôn đặt trước động từ.',
     '[{"zh":"不好意思，让您等了这么久！","pinyin":"Bù hǎoyìsi, ràng nín děng le zhème jiǔ!","vi":"Ngại quá, để ngài phải đợi lâu như vậy!"},{"zh":"别忘了出门时把空调和灯关上！","pinyin":"Bié wàng le chūmén shí bǎ kōngtiáo hé dēng guānshàng!","vi":"Đừng quên tắt điều hòa và đèn lúc ra khỏi nhà nhé!"}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'Giới từ 跟 (cùng với) & Động từ tặng 送', '跟 + Ai + Động từ · 送(给) + Ai + Quà',
     '跟 đứng trước đối tượng cùng thực hiện hành động (跟姐姐去商场); 送 có thể là "tặng quà" (送礼物) hoặc "tiễn ai ra ga/sân bay" (送他去机场).',
     '[{"zh":"周六我跟同学一起去公园散步了。","pinyin":"Zhōuliù wǒ gēn tóngxué yìqǐ qù gōngyuán sànbù le.","vi":"Thứ Bảy tôi đi dạo công viên cùng bạn học."},{"zh":"弟弟明天回国，我们一起去机场送他吧。","pinyin":"Dìdi míngtiān huí guó, wǒmen yìqǐ qù jīchǎng sòng tā ba.","vi":"Em trai ngày mai về nước, chúng ta cùng ra sân bay tiễn em ấy nhé."}]'::jsonb, 2),

    -- Lesson 27
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'Chỉ định mức độ & cách thức: 这么 / 这样 vs 那么 / 那样', '这么/那么 + Tính từ · 这样/那样 + Động từ',
     '这么/那么 đứng trước tính từ chỉ mức độ cao ("đến thế này/kia"); 这样/那样 chỉ cách thức/tính chất ("làm như vậy/như thế").',
     '[{"zh":"今天外边这么冷，快进屋坐一会儿吧！","pinyin":"Jīntiān wàibian zhème lěng, kuài jìn wū zuò yíhuìr ba!","vi":"Hôm nay bên ngoài lạnh thế này, mau vào nhà ngồi một lát đi!"},{"zh":"这样每天复习一遍，成绩一定会提高。","pinyin":"Zhèyàng měitiān fùxí yí biàn, chéngjì yídìng huì tígāo.","vi":"Ôn lại một lượt mỗi ngày như vậy, thành tích nhất định sẽ tăng."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'Biểu đạt thời gian: 为什么 / 从…开始 / 快要…了 / …时', '从 + Mốc thời gian + 开始 · 快要 + V + 了 · …时',
     '快要…了 diễn tả sự việc rất gần sắp xảy ra (không ghép với giờ cụ thể chính xác). 时 đặt sau cụm động từ mang ý nghĩa tương đương 的时候.',
     '[{"zh":"下周就要开始新的课程了，大家加油！","pinyin":"Xià zhōu jiù yào kāishǐ xīn de kèchéng le, dàjiā jiāyóu!","vi":"Tuần sau là sắp bắt đầu khóa học mới rồi, mọi người cố lên!"},{"zh":"学完 HSK 2 时，你已经掌握三百多个词了！","pinyin":"Xuéwán HSK 2 shí, nǐ yǐjīng zhǎngwò sānbǎi duō gè cí le!","vi":"Lúc học xong HSK 2, bạn đã nắm vững hơn ba trăm từ rồi đấy!"}]'::jsonb, 2);


-- Insert Exercises for HSK 2 Lessons 16-27 (Milestones #6 at L18, #7 at L21, #8 at L24, #9 at L27)
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- HSK 2 LESSON 16 (方向与趋向)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bên ngoài lạnh quá, mau vào đây uống cốc trà nóng đi!","tokens":["喝杯热茶吧","快进来","外面有点儿冷，"],"pinyin":"Wàimiàn yǒudiǎnr lěng, kuài jìnlái hē bēi rè chá ba!","meaningVi":"Bên ngoài hơi lạnh, mau vào đây uống cốc trà nóng đi!"}'::jsonb, '["外面有点儿冷快进来喝杯热茶吧"]'::jsonb, '[]'::jsonb, 16, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mẹ đi chợ về rồi, chúng ta cùng giúp mẹ nhé.","tokens":["帮忙拿吧","我们","妈妈买菜回来了，"],"pinyin":"Māma mǎicài huílái le, wǒmen bāngmáng ná ba.","meaningVi":"Mẹ đi chợ về rồi, chúng ta giúp cầm đồ nhé."}'::jsonb, '["妈妈买菜回来了我们帮忙拿吧"]'::jsonb, '[]'::jsonb, 16, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chúng ta tập trung ở cổng trường nhé!","tokens":["集合吧","在学校门口","我们"],"pinyin":"Wǒmen zài xuéxiào ménkǒu jíhé ba!","meaningVi":"Chúng ta tập trung ở cổng trường nhé!"}'::jsonb, '["我们在学校门口集合吧"]'::jsonb, '[]'::jsonb, 16, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"姐姐明年打算____留学，去北京学中文。","options":["出国","门口","过来","起来"],"pinyin":"Jiějie míngnián dǎsuàn chūguó liúxué.","meaningVi":"Chị gái năm sau dự định xuất ngoại du học, tới Bắc Kinh học tiếng Trung."}'::jsonb, '["出国"]'::jsonb, '[]'::jsonb, 16, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"里面正在开会，我们现在不要____打扰老板。","options":["进去","回来","出门","过来"],"pinyin":"Lǐmiàn zhèngzài kāihuì, wǒmen xiànzài búyào jìnqù.","meaningVi":"Bên trong đang họp, bây giờ chúng ta đừng đi vào làm phiền sếp."}'::jsonb, '["进去"]'::jsonb, '[]'::jsonb, 16, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'CLOZE', 1, '{"sentenceTemplate":"听到老师走进教室，同学们都站____问好。","options":["起来","出去","回去","过来"],"pinyin":"Tīngdào lǎoshī zǒujìn jiàoshì, tóngxuémen dōu zhàn qǐlái wènhǎo.","meaningVi":"Nghe thầy bước vào lớp, các bạn học đều đứng dậy chào hỏi."}'::jsonb, '["起来"]'::jsonb, '[]'::jsonb, 16, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'TRANSLATION', 1, '{"meaningVi":"Sáng bảy giờ rưỡi bố đã ra khỏi nhà đi làm rồi.","pinyin":"Zǎoshang qī diǎn bàn bàba jiù chūmén shàngbān le."}'::jsonb, '["早上七点半爸爸就出门上班了"]'::jsonb, '[]'::jsonb, 16, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'TRANSLATION', 2, '{"meaningVi":"Bạn qua đây một lát, tôi cho bạn xem bức ảnh này.","pinyin":"Nǐ guòlái yíxià, wǒ gěi nǐ kàn zhè zhāng zhàopiàn."}'::jsonb, '["你过来一下我给你看这张照片"]'::jsonb, '[]'::jsonb, 16, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"请进，我们在教室门口等你回来。","pinyin":"Qǐng jìn, wǒmen zài jiàoshì ménkǒu děng nǐ huílái.","meaningVi":"Mời vào, chúng tôi đợi bạn quay lại ở cửa lớp.","highlightVocab":["进","门口","回来"]}'::jsonb, '["请进我们在教室门口等你回来"]'::jsonb, '[]'::jsonb, 16, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"天气这么好，我们出去散步吧！","pinyin":"Tiānqì zhème hǎo, wǒmen chūqù sànbù ba!","meaningVi":"Thời tiết đẹp thế này, chúng ta ra ngoài đi dạo nhé!","highlightVocab":["出去"]}'::jsonb, '["天气这么好我们出去散步吧"]'::jsonb, '[]'::jsonb, 16, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 16),
     'ESSAY', 2, '{"topicVi":"Viết đoạn kể một ngày ra khỏi nhà đi học hoặc đi du lịch nước ngoài, sử dụng tối thiểu 5 bổ ngữ xu hướng với 来/去.","requiredWords":["出来","出去","出门","出国","进来","回来","回去","过来","起来","门口"],"grammarHints":["Động từ + 来 (hướng về mình)","Động từ + 去 (ra xa mình)"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 16, 40),

    -- =========================================================================
    -- HSK 2 LESSON 17 (上下与方位)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi ở tầng ba, bạn mau lên đây nhé!","tokens":["上来吧","我在三楼，","你快"],"pinyin":"Wǒ zài sān lóu, nǐ kuài shànglái ba!","meaningVi":"Tôi ở tầng 3, bạn mau lên đây nhé!"}'::jsonb, '["我在三楼你快上来吧"]'::jsonb, '[]'::jsonb, 17, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Phía dưới ghế có một con mèo nhỏ.","tokens":["一只小猫","下面有","椅子"],"pinyin":"Yǐzi xiàmiàn yǒu yì zhī xiǎo māo.","meaningVi":"Phía dưới ghế có một chú mèo nhỏ."}'::jsonb, '["椅子下面有一只小猫"]'::jsonb, '[]'::jsonb, 17, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Trên đường về nhà nhớ chú ý an toàn.","tokens":["注意安全","路上","回家"],"pinyin":"Huí jiā lùshang zhùyì ānquán.","meaningVi":"Trên đường về nhà chú ý an toàn."}'::jsonb, '["回家路上注意安全"]'::jsonb, '[]'::jsonb, 17, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"我们的中文教室在教学____的第四层。","options":["楼","路","面","左"],"pinyin":"Wǒmen de Zhōngwén jiàoshì zài jiàoxuélóu de dì sì céng.","meaningVi":"Lớp học tiếng Trung của chúng tôi ở tầng 4 của tòa nhà học."}'::jsonb, '["楼"]'::jsonb, '[]'::jsonb, 17, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"____正在下雪，大家最好多穿一件厚衣服。","options":["外面","上面","下面","路上"],"pinyin":"Wàimiàn zhèngzài xià xuě.","meaningVi":"Bên ngoài đang có tuyết rơi, mọi người tốt nhất mặc thêm áo dày."}'::jsonb, '["外面"]'::jsonb, '[]'::jsonb, 17, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'CLOZE', 1, '{"sentenceTemplate":"我在楼下等你呢，你快____吧！","options":["下来","上去","上面","路上"],"pinyin":"Wǒ zài lóuxià děng nǐ ne, nǐ kuài xiàlái ba!","meaningVi":"Tôi đang đợi bạn dưới lầu đây, bạn mau xuống đây đi!"}'::jsonb, '["下来"]'::jsonb, '[]'::jsonb, 17, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'TRANSLATION', 1, '{"meaningVi":"Phía trên cái bàn có đặt hai quyển sách tiếng Trung.","pinyin":"Zhuōzi shàngmiàn fàngzhe liǎng běn Zhōngwén shū."}'::jsonb, '["桌子上面放着两本中文书"]'::jsonb, '[]'::jsonb, 17, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'TRANSLATION', 2, '{"meaningVi":"Đi về bên trái 50 mét rồi rẽ phải là tới ga tàu.","pinyin":"Wǎng zuǒ zǒu wǔshí mǐ zài wǎng yòu guǎi jiù dào chēzhàn."}'::jsonb, '["往左走五十米再往右拐就到车站"]'::jsonb, '[]'::jsonb, 17, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我们在楼下等你下来一起走。","pinyin":"Wǒmen zài lóuxià děng nǐ xiàlái yìqǐ zǒu.","meaningVi":"Chúng tôi đợi bạn xuống đây dưới lầu cùng đi.","highlightVocab":["楼","下来"]}'::jsonb, '["我们在楼下等你下来一起走"]'::jsonb, '[]'::jsonb, 17, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"前面那条路很宽，向左走就是公园。","pinyin":"Qiánmiàn nà tiáo lù hěn kuān, xiàng zuǒ zǒu jiù shì gōngyuán.","meaningVi":"Con đường phía trước kia rất rộng, đi sang trái là công viên.","highlightVocab":["路","左"]}'::jsonb, '["前面那条路很宽向左走就是公园"]'::jsonb, '[]'::jsonb, 17, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 17),
     'ESSAY', 2, '{"topicVi":"Miêu tả tòa nhà trường học hoặc khu phố nhà bạn (tầng mấy, trên dưới có gì, rẽ trái phải ra sao, trên đường đi học thấy gì).","requiredWords":["上来","下去","上面","下面","外面","左","右","楼","路","路上"],"grammarHints":["N + 上面 / 下面","往左 / 往右"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 17, 40),

    -- =========================================================================
    -- HSK 2 LESSON 18 (车站、机场与出行) + MILESTONE #6
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi đã mua xong vé máy bay đi Bắc Kinh trên mạng rồi.","tokens":["北京的机票","买好了","我在网上"],"pinyin":"Wǒ zài wǎngshang mǎihǎo le Běijīng de jīpiào.","meaningVi":"Tôi đã mua xong vé máy bay đi Bắc Kinh trên mạng rồi."}'::jsonb, '["我在网上买好了北京的机票"]'::jsonb, '[]'::jsonb, 18, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Sắp muộn rồi, chúng ta bắt taxi ra sân bay nhé.","tokens":["去机场吧","我们打车","快要迟到了，"],"pinyin":"Kuàiyào chídào le, wǒmen dǎchē qù jīchǎng ba.","meaningVi":"Sắp muộn rồi, chúng ta bắt taxi ra sân bay đi."}'::jsonb, '["快要迟到了我们打车去机场吧"]'::jsonb, '[]'::jsonb, 18, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bên cạnh ga tàu có một khách sạn rất sạch sẽ.","tokens":["有一家","火车站旁边","很干净的宾馆"],"pinyin":"Huǒchēzhàn pángbiān yǒu yì jiā hěn gānjìng de bīnguǎn.","meaningVi":"Bên cạnh ga tàu có một khách sạn rất sạch sẽ."}'::jsonb, '["火车站旁边有一家很干净的宾馆"]'::jsonb, '[]'::jsonb, 18, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"这个公园免费开放，不需要买____就能进去玩。","options":["门票","机票","公交车","宾馆"],"pinyin":"Zhège gōngyuán bù xūyào mǎi ménpiào.","meaningVi":"Công viên này mở cửa miễn phí, không cần mua vé vào cửa cũng vào chơi được."}'::jsonb, '["门票"]'::jsonb, '[]'::jsonb, 18, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"坐十路____可以直接停在医院门口，非常方便。","options":["公交车","机场","酒店","门票"],"pinyin":"Zuò shí lù gōngjiāochē kěyǐ zhíjiē dào yīyuàn ménkǒu.","meaningVi":"Đi xe buýt tuyến số 10 có thể đỗ thẳng trước cổng bệnh viện, rất tiện."}'::jsonb, '["公交车"]'::jsonb, '[]'::jsonb, 18, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'CLOZE', 1, '{"sentenceTemplate":"这架飞机今天晚上八点____往上海。","options":["飞","站","打车","票"],"pinyin":"Zhè jià fēijī jīntiān wǎnshang bā diǎn fēi wǎng Shànghǎi.","meaningVi":"Chuyến bay này tối nay 8 giờ bay đi Thượng Hải."}'::jsonb, '["飞"]'::jsonb, '[]'::jsonb, 18, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'TRANSLATION', 1, '{"meaningVi":"Trạm tiếp theo chính là ga Đại học Bắc Kinh rồi.","pinyin":"Xià yí zhàn jiù shì Běijīng Dàxué zhàn le."}'::jsonb, '["下一站就是北京大学站了"]'::jsonb, '[]'::jsonb, 18, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'TRANSLATION', 2, '{"meaningVi":"Khách sạn lớn chúng tôi đặt chỉ cách bờ biển 5 phút đi đường.","pinyin":"Wǒmen dìng de jiǔdiàn lí hǎibiān zhǐyǒu wǔ fēnzhōng lù."}'::jsonb, '["我们订的酒店离海边只有五分钟路"]'::jsonb, '[]'::jsonb, 18, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我在大学里认识了很多外国朋友。","pinyin":"Wǒ zài dàxué lǐ rènshi le hěn duō wàiguó péngyou.","meaningVi":"Ở trường đại học tôi đã quen nhiều bạn nước ngoài.","highlightVocab":["外国"]}'::jsonb, '["我在大学里认识了很多外国朋友"]'::jsonb, '[]'::jsonb, 18, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我们坐公交车去火车站买票。","pinyin":"Wǒmen zuò gōngjiāochē qù huǒchēzhàn mǎi piào.","meaningVi":"Chúng tôi đi xe buýt tới ga tàu hỏa mua vé.","highlightVocab":["公交车","火车站","票"]}'::jsonb, '["我们坐公交车去火车站买票"]'::jsonb, '[]'::jsonb, 18, 26),

    -- HSK 2 Milestone #6 Reading Passages (Bài 16-18)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Chuyến bay xuất ngoại đầu tiên & Khung cảnh tại sân bay",
       "milestoneLabel": "Cột mốc HSK 2 #6 · Tổng hợp Bài 16–18",
       "passageZh": "今天是我第一次出国去中国学习！早上六点我就出门，爸爸开车送我到机场门口。办好手续以后，我拿着机票走进候机楼，站在大窗户前面看着外面：一架架大飞机正准备飞往不同的外国城市！上飞机前我给妈妈打了个电话，请她放心。到了北京以后，我先打车去学校旁边的宾馆住下，明天再出去看一看。",
       "passagePinyin": "Jīntiān shì wǒ dì yī cì chūguó qù Zhōngguó xuéxí! Zǎoshang liù diǎn wǒ jiù chūmén, bàba kāichē sòng wǒ dào jīchǎng ménkǒu. Bànhǎo shǒuxù yǐhòu, wǒ názhe jīpiào zǒujìn hòujīlóu, zhàn zài dà chuānghu qiánmiàn kànzhe wàimiàn: yí jiàjià dà fēijī zhèng zhǔnbèi fēi wǎng bùtóng de wàiguó chéngshì! Dào le Běijīng yǐhòu, wǒ xiān dǎchē qù bīnguǎn zhùxià.",
       "referenceVi": "Hôm nay là lần đầu tiên tôi xuất ngoại sang Trung Quốc học tập! Sáng 6 giờ tôi đã ra khỏi nhà, bố lái xe đưa tôi tới cổng sân bay. Làm xong thủ tục, tôi cầm vé máy bay bước vào nhà ga, đứng trước cửa sổ lớn nhìn ra bên ngoài: từng chiếc máy bay lớn đang chuẩn bị bay tới các thành phố nước ngoài khác nhau! Trước khi lên máy bay tôi gọi điện cho mẹ báo yên tâm. Đến Bắc Kinh xong, tôi bắt taxi về nhà khách cạnh trường ở trước, ngày mai mới ra ngoài dạo xem.",
       "keyPointsVi": ["Lần đầu xuất ngoại đi Trung Quốc, 6 giờ sáng ra khỏi nhà được bố chở tới sân bay", "Cầm vé máy bay vào nhà ga nhìn máy bay chuẩn bị cất cánh", "Tới Bắc Kinh thì bắt taxi về nhà khách gần trường nghỉ ngơi trước"],
       "vocabFocus": ["出国", "出门", "机场", "门口", "机票", "楼", "站", "外面", "飞", "外国", "打车", "宾馆", "出去"],
       "sentencePairs": [
         {"zh": "今天是我第一次出国，早上六点我就出门去机场了。", "pinyin": "Jīntiān shì wǒ dì yī cì chūguó, zǎoshang liù diǎn wǒ jiù chūmén qù jīchǎng le.", "vi": "Hôm nay là lần đầu tôi xuất ngoại, 6 giờ sáng tôi đã ra khỏi nhà đi sân bay."},
         {"zh": "我拿着机票站在楼上看着外面的飞机准备飞。", "pinyin": "Wǒ názhe jīpiào zhàn zài lóushàng kànzhe wàimiàn de fēijī zhǔnbèi fēi.", "vi": "Tôi cầm vé máy bay đứng trên lầu ngắm máy bay bên ngoài chuẩn bị bay."},
         {"zh": "到了北京，我先打车去干净的宾馆住下来。", "pinyin": "Dào le Běijīng, wǒ xiān dǎchē qù gānjìng de bīnguǎn zhù xiàlái.", "vi": "Tới Bắc Kinh, tôi bắt taxi tới khách sạn sạch sẽ ở lại trước."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 18, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Lên lầu xuống lầu đón bạn & Đi xe buýt tới bến tàu",
       "milestoneLabel": "Cột mốc HSK 2 #6 · Tổng hợp Bài 16–18",
       "passageZh": "周六上午，我和外国朋友约好去城市南边的一家酒店喝早茶，然后一起坐十路公交车去火车站买下周去上海的车票。我在酒店三楼给他打电话，他说已经在楼下车站等我了，让我快下来！我拿起桌上面放着的门票和地图，跑下楼出去找他。路上的风景真美，向左能看到湖水，向右能看到绿树，周末出去走走真开心！",
       "passagePinyin": "Zhōuliù shàngwǔ, wǒ hé wàiguó péngyou yuēhǎo qù yì jiā jiǔdiàn hē zǎochá, ránhòu yìqǐ zuò shí lù gōngjiāochē qù huǒchēzhàn mǎi piào. Wǒ zài sān lóu gěi tā dǎ diànhuà, tā shuō yǐjīng zài lóuxià chēzhàn děng wǒ le, ràng wǒ kuài xiàlái! Lùshang de fēngjǐng zhēn měi, xiàng zuǒ kàndào húshuǐ, xiàng yòu kàndào lǜshù!",
       "referenceVi": "Sáng thứ Bảy, tôi và người bạn nước ngoài hẹn tới một khách sạn ở phía nam thành phố uống trà sáng, sau đó cùng bắt xe buýt số 10 ra ga tàu hỏa mua vé đi Thượng Hải tuần tới. Tôi ở tầng ba khách sạn gọi điện cho anh ấy, anh bảo đã đứng đợi dưới trạm xe dưới lầu rồi và giục tôi mau xuống đây! Tôi cầm lấy vé vào cửa và bản đồ đặt trên bàn, chạy xuống lầu đi ra tìm anh. Cảnh sắc trên đường đi đẹp thật, nhìn bên trái thấy mặt hồ, nhìn bên phải thấy hàng cây xanh!",
       "keyPointsVi": ["Hẹn bạn nước ngoài ăn sáng ở khách sạn rồi đi xe buýt ra ga tàu mua vé đi Thượng Hải", "Bạn đợi sẵn ở bến xe dưới lầu giục xuống nhanh", "Trên đường đi cảnh đẹp, trái là hồ nước, phải là cây xanh"],
       "vocabFocus": ["外国", "酒店", "公交车", "火车站", "票", "楼", "车站", "下来", "上面", "门票", "出去", "路上", "左", "右"],
       "sentencePairs": [
         {"zh": "我们在酒店三楼见面，然后坐公交车去火车站买票。", "pinyin": "Wǒmen zài jiǔdiàn sān lóu jiànmiàn, ránhòu zuò gōngjiāochē qù huǒchēzhàn mǎi piào.", "vi": "Chúng tôi gặp nhau ở tầng 3 khách sạn, rồi đi xe buýt tới ga tàu mua vé."},
         {"zh": "朋友在楼下车站等我，打电话叫我快下来！", "pinyin": "Péngyou zài lóuxià chēzhàn děng wǒ, dǎ diànhuà jiào wǒ kuài xiàlái!", "vi": "Bạn đang đợi tôi ở bến xe dưới lầu, gọi điện bảo tôi mau xuống đây!"},
         {"zh": "一路上向左看是湖，向右看是树，风景真漂亮。", "pinyin": "Yílùshang xiàng zuǒ kàn shì hú, xiàng yòu kàn shì shù, fēngjǐng zhēn piàoliang.", "vi": "Dọc đường nhìn sang trái là hồ, nhìn sang phải là cây, phong cảnh thật đẹp."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 18, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 18),
     'ESSAY', 2, '{"topicVi":"Kể về một chuyến đi chơi xa hoặc đón bạn ở ga tàu/sân bay (mua vé gì, đi xe buýt hay bắt taxi, ở khách sạn nào).","requiredWords":["车站","火车站","公交车","打车","机场","机票","门票","飞","宾馆","酒店"],"grammarHints":["在网上买…票","打车去 + Địa điểm"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 18, 40),

    -- =========================================================================
    -- HSK 2 LESSON 19 (家庭与成长)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hồi nhỏ ông nội thường kể rất nhiều câu chuyện hay cho tôi nghe.","tokens":["给我讲好听的故事","经常","爷爷","小时候"],"pinyin":"Xiǎoshíhou yéye jīngcháng gěi wǒ jiǎng hǎotīng de gùshi.","meaningVi":"Hồi nhỏ ông nội thường kể câu chuyện hay cho tôi."}'::jsonb, '["小时候爷爷经常给我讲好听的故事","爷爷小时候经常给我讲好听的故事"]'::jsonb, '[]'::jsonb, 19, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cô ấy từ bé đã rất thích vẽ tranh rồi.","tokens":["画画了","就很喜欢","她从小"],"pinyin":"Tā cóngxiǎo jiù hěn xǐhuan huàhuà le.","meaningVi":"Cô ấy từ bé đã rất thích vẽ tranh rồi."}'::jsonb, '["她从小就很喜欢画画了"]'::jsonb, '[]'::jsonb, 19, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Việc của bản thân mình nên tự mình làm cho tốt.","tokens":["自己做好","应该","自己的事情"],"pinyin":"Zìjǐ de shìqing yīnggāi zìjǐ zuò hǎo.","meaningVi":"Việc của bản thân nên tự mình làm cho tốt."}'::jsonb, '["自己的事情应该自己做好"]'::jsonb, '[]'::jsonb, 19, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"王医生和他的____都是非常热情的好人。","options":["妻子","奶奶","男孩儿","小时候"],"pinyin":"Wáng yīshēng hé tā de qīzi dōu shì hǎorén.","meaningVi":"Bác sĩ Vương và vợ của ông ấy đều là những người tốt bụng."}'::jsonb, '["妻子"]'::jsonb, '[]'::jsonb, 19, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"请在这张纸上面写上您的____和电话号码。","options":["姓名","丈夫","女孩儿","自己"],"pinyin":"Qǐng zài zhè zhāng zhǐ shàngmiàn xiěshàng nín de xìngmíng.","meaningVi":"Xin viết họ tên và số điện thoại của ngài lên tờ giấy này."}'::jsonb, '["姓名"]'::jsonb, '[]'::jsonb, 19, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'CLOZE', 1, '{"sentenceTemplate":"过年的时候，____包的饺子全家人都抢着吃！","options":["奶奶","男孩儿","姓名","小时候"],"pinyin":"Guònián de shíhou, nǎinai bāo de jiǎozi hěn hǎochī!","meaningVi":"Vào dịp Tết, sủi cảo do bà nội gói cả nhà ai cũng tranh nhau ăn!"}'::jsonb, '["奶奶"]'::jsonb, '[]'::jsonb, 19, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'TRANSLATION', 1, '{"meaningVi":"Chồng của chị gái tôi làm việc tại một công ty nước ngoài.","pinyin":"Wǒ jiějie de zhàngfu zài yì jiā wàiguó gōngsī gōngzuò."}'::jsonb, '["我姐姐的丈夫在一家外国公司工作"]'::jsonb, '[]'::jsonb, 19, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'TRANSLATION', 2, '{"meaningVi":"Cậu bé và cô bé đang cùng nhau vui chơi trong công viên.","pinyin":"Nánháir hé nǚháir zhèngzài gōngyuán lǐ yìqǐ wánr."}'::jsonb, '["男孩儿和女孩儿正在公园里一起玩儿"]'::jsonb, '[]'::jsonb, 19, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"小时候奶奶每天照顾我，非常辛苦。","pinyin":"Xiǎoshíhou nǎinai měitiān zhàogù wǒ, fēicháng xīnkǔ.","meaningVi":"Hồi nhỏ bà nội chăm sóc tôi mỗi ngày, vô cùng vất vả.","highlightVocab":["小时候","奶奶"]}'::jsonb, '["小时候奶奶每天照顾我非常辛苦"]'::jsonb, '[]'::jsonb, 19, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我从小就喜欢自己看中国故事书。","pinyin":"Wǒ cóngxiǎo jiù xǐhuan zìjǐ kàn Zhōngguó gùshishū.","meaningVi":"Tôi từ bé đã thích tự mình đọc sách truyện Trung Quốc.","highlightVocab":["从小","自己"]}'::jsonb, '["我从小就喜欢自己看中国故事书"]'::jsonb, '[]'::jsonb, 19, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 19),
     'ESSAY', 2, '{"topicVi":"Giới thiệu đại gia đình bạn (ông bà, anh chị, vợ chồng/trẻ nhỏ) và một thói quen từ thời thơ ấu bạn giữ đến tận bây giờ.","requiredWords":["爷爷","奶奶","姐姐","小时候","从小","自己","小孩儿"],"grammarHints":["小时候 + …","从小就 + …"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 19, 40),

    -- =========================================================================
    -- HSK 2 LESSON 20 (教室、文具与学习)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Thầy Lý dạy chúng tôi viết chữ Hán rất rõ ràng.","tokens":["教得非常清楚","写汉字，","李老师教我们"],"pinyin":"Lǐ lǎoshī jiāo wǒmen xiě Hànzì, jiāo de fēicháng qīngchu.","meaningVi":"Thầy Lý dạy chúng tôi viết chữ Hán, dạy cực kỳ rõ ràng."}'::jsonb, '["李老师教我们写汉字教得非常清楚"]'::jsonb, '[]'::jsonb, 20, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Trong cặp sách có hai quyển vở và một cây bút chì.","tokens":["和一支铅笔","两个本子","书包里放着"],"pinyin":"Shūbāo lǐ fàngzhe liǎng gè běnzi hé yì zhī qiānbǐ.","meaningVi":"Trong cặp sách đặt hai quyển vở và một chiếc bút chì."}'::jsonb, '["书包里放着两个本子和一支铅笔"]'::jsonb, '[]'::jsonb, 20, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Em gái năm nay 16 tuổi, đang học cấp 3.","tokens":["正在读高中","十六岁，","妹妹今年"],"pinyin":"Mèimei jīnnián shíliù suì, zhèngzài dú gāozhōng.","meaningVi":"Em gái năm nay 16 tuổi, đang học trung học phổ thông."}'::jsonb, '["妹妹今年十六岁正在读高中"]'::jsonb, '[]'::jsonb, 20, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"每年九月初学校就____了，大家都很开心见到老同学。","options":["开学","高中","书包","铅笔"],"pinyin":"Měi nián jiǔ yuè chū xuéxiào jiù kāixué le.","meaningVi":"Đầu tháng 9 hằng năm trường liền khai giảng, mọi người đều vui gặp lại bạn cũ."}'::jsonb, '["开学"]'::jsonb, '[]'::jsonb, 20, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"这次期末考试，姐姐汉语又____了全班第一！","options":["考","教","词","班"],"pinyin":"Zhè cì qīmò kǎoshì, jiějie Hànyǔ yòu kǎo le dì yī!","meaningVi":"Kỳ thi cuối kỳ này chị gái lại thi tiếng Hán đứng thứ nhất cả lớp!"}'::jsonb, '["考"]'::jsonb, '[]'::jsonb, 20, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'CLOZE', 1, '{"sentenceTemplate":"今天的考试卷子一共有二十道____，一点儿也不难。","options":["题","笔","词","本子"],"pinyin":"Jīntiān de kǎoshì yígòng yǒu èrshí dào tí.","meaningVi":"Đề thi hôm nay tổng cộng có hai mươi câu hỏi, chẳng khó chút nào."}'::jsonb, '["题"]'::jsonb, '[]'::jsonb, 20, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'TRANSLATION', 1, '{"meaningVi":"Lớp học của lớp chúng tôi ở tầng hai.","pinyin":"Wǒmen bān de jiàoshì zài èr lóu."}'::jsonb, '["我们班的教室在二楼"]'::jsonb, '[]'::jsonb, 20, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'TRANSLATION', 2, '{"meaningVi":"Hãy dùng những từ mới học hôm nay viết một đoạn văn ngắn.","pinyin":"Qǐng yòng jīntiān xué de xīn cí xiě yí duàn huà."}'::jsonb, '["请用今天学的新词写一段话","请用今天学的新词写短文"]'::jsonb, '[]'::jsonb, 20, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"教室里大家拿出本子和笔做题。","pinyin":"Jiàoshì lǐ dàjiā náchū běnzi hé bǐ zuòtí.","meaningVi":"Trong phòng học mọi người lấy vở và bút ra làm đề.","highlightVocab":["教室","本子","笔","题"]}'::jsonb, '["教室里大家拿出本子和笔做题"]'::jsonb, '[]'::jsonb, 20, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"妹妹高中毕业想考第一名的大学。","pinyin":"Mèimei gāozhōng bìyè xiǎng kǎo dì yī míng de dàxué.","meaningVi":"Em gái tốt nghiệp cấp 3 muốn thi đỗ đại học top đầu.","highlightVocab":["高中","考","第一"]}'::jsonb, '["妹妹高中毕业想考第一名的大学"]'::jsonb, '[]'::jsonb, 20, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 20),
     'ESSAY', 2, '{"topicVi":"Kể về ngày khai giảng hoặc một buổi học ở lớp tiếng Trung (phòng học, thầy cô dạy gì, bạn mang theo đồ dùng học tập nào).","requiredWords":["教室","班","开学","教","笔","铅笔","本子","书包","词","题"],"grammarHints":["教 + Ai + Cái gì","用 + 笔/词 + Làm gì"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 20, 40),

    -- =========================================================================
    -- HSK 2 LESSON 21 (结果、状态与数字) + MILESTONE #7
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Các bạn học đang chăm chú ôn bài trong lớp.","tokens":["复习课文","认真地","都在教室里","同学们"],"pinyin":"Tóngxuémen dōu zài jiàoshì lǐ rènzhēn de fùxí kèwén.","meaningVi":"Các bạn học đều đang chăm chú ôn bài khóa trong phòng học."}'::jsonb, '["同学们都在教室里认真地复习课文"]'::jsonb, '[]'::jsonb, 21, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Thầy giảng rất rõ ràng, tôi nghe hiểu hết cả rồi!","tokens":["听懂了","全都","老师讲得很清楚，我"],"pinyin":"Lǎoshī jiǎng de hěn qīngchu, wǒ quán dōu tīngdǒng le.","meaningVi":"Thầy giảng rất rõ, tôi đều nghe hiểu hết rồi."}'::jsonb, '["老师讲得很清楚我全都听懂了"]'::jsonb, '[]'::jsonb, 21, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bốn vị khách kia đều là thầy giáo dạy tiếng Hán.","tokens":["教中文的老师","都是","这四位客人"],"pinyin":"Zhè sì wèi kèrén dōu shì jiāo Zhōngwén de lǎoshī.","meaningVi":"Bốn vị khách này đều là thầy cô dạy tiếng Trung."}'::jsonb, '["这四位客人都是教中文的老师"]'::jsonb, '[]'::jsonb, 21, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"我已经把今天所有的练习题全部写____了！","options":["完","坏","错","正"],"pinyin":"Wǒ yǐjīng bǎ suǒyǒu de liànxítí quánbù xiěwán le!","meaningVi":"Tôi đã làm xong toàn bộ đề luyện tập hôm nay rồi!"}'::jsonb, '["完"]'::jsonb, '[]'::jsonb, 21, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"这家小饭馆儿虽然不大，但是味道真____！","options":["不错","坏","错","万"],"pinyin":"Zhè jiā fànguǎnr suīrán bú dà, dànshì wèidào zhēn búcuò!","meaningVi":"Quán cơm nhỏ này tuy không to nhưng hương vị thật không chê vào đâu được!"}'::jsonb, '["不错"]'::jsonb, '[]'::jsonb, 21, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'CLOZE', 1, '{"sentenceTemplate":"这个汉字一共两____多笔画，还是写错了一笔。","options":["千","万","位","名"],"pinyin":"Zhège wénzhāng yígòng liǎngqiān duō zì.","meaningVi":"Bài văn này tổng cộng hơn hai nghìn chữ."}'::jsonb, '["千"]'::jsonb, '[]'::jsonb, 21, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'TRANSLATION', 1, '{"meaningVi":"Xin lỗi, vừa nãy tôi viết nhầm chữ Hán này rồi.","pinyin":"Duìbuqǐ, gāngcái wǒ xiěcuò zhège Hànzì le."}'::jsonb, '["对不起刚才我写错这个汉字了"]'::jsonb, '[]'::jsonb, 21, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'TRANSLATION', 2, '{"meaningVi":"Máy tính bị hỏng rồi, không mở được phần mềm học tập.","pinyin":"Diànnǎo huài le, dǎbukāi xuéxí ruǎnjiàn."}'::jsonb, '["电脑坏了打不开学习软件"]'::jsonb, '[]'::jsonb, 21, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我正准备给你打电话，你就来了！","pinyin":"Wǒ zhèng zhǔnbèi gěi nǐ dǎ diànhuà, nǐ jiù lái le!","meaningVi":"Tôi vừa đúng lúc định gọi điện cho bạn thì bạn tới ngay!","highlightVocab":["正"]}'::jsonb, '["我正准备给你打电话你就来了"]'::jsonb, '[]'::jsonb, 21, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"她是一个非常有名的医生，人真不错。","pinyin":"Tā shì yí wèi fēicháng yǒumíng de yīshēng, rén zhēn búcuò.","meaningVi":"Bà ấy là một bác sĩ vô cùng nổi tiếng, con người rất tốt.","highlightVocab":["名","不错"]}'::jsonb, '["她是一位非常有名的医生人真不错","她是一个非常有名的医生人真不错"]'::jsonb, '[]'::jsonb, 21, 26),

    -- HSK 2 Milestone #7 Reading Passages (Bài 19-21)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Kỷ niệm tuổi thơ bên ông bà & Giấc mơ tự lập",
       "milestoneLabel": "Cột mốc HSK 2 #7 · Tổng hợp Bài 19–21",
       "passageZh": "小时候，爸爸和妈妈工作非常忙，所以我从小就跟爷爷、奶奶一起生活。爷爷喜欢教我认汉字，每天早上坐在客厅教我写二十个新词，如果我写得不错，奶奶就会笑着表扬我！现在我已经是一名高中生了，自己的事情自己安排得明明白白，虽然有时学习很累，但我觉得从小养成的好习惯一直帮助着我。",
       "passagePinyin": "Xiǎoshíhou, bàba hé māma gōngzuò fēicháng máng, suǒyǐ wǒ cóngxiǎo jiù gēn yéye, nǎinai yìqǐ shēnghuó. Yéye xǐhuan jiāo wǒ rèn Hànzì, měitiān zǎoshang jiāo wǒ xiě èrshí gè xīn cí, rúguǒ wǒ xiě de búcuò, nǎinai jiù huì xiàozhe biǎoyáng wǒ! Xiànzài wǒ yǐjīng shì yì míng gāozhōngshēng le, zìjǐ de shìqing zìjǐ ānpái de míngmíngbáibai.",
       "referenceVi": "Hồi nhỏ bố mẹ tôi bận rộn công việc lắm, nên từ bé tôi đã sống cùng ông nội và bà nội. Ông nội thích dạy tôi nhận mặt chữ Hán, mỗi sáng ngồi ở phòng khách dạy tôi viết hai mươi từ mới, nếu tôi viết tốt là bà nội sẽ cười khen ngợi tôi! Giờ đây tôi đã là một học sinh cấp 3 rồi, việc của bản thân đều tự mình sắp xếp rõ ràng, tuy đôi lúc học mệt nhưng tôi cảm thấy thói quen tốt từ nhỏ luôn giúp ích cho mình.",
       "keyPointsVi": ["Hồi nhỏ bố mẹ bận nên sống cùng ông bà nội từ bé", "Ông dạy viết 20 từ mới mỗi sáng, viết tốt được bà mỉm cười khen ngợi", "Nay đã lên cấp 3, tự lo công việc của mình gọn gàng"],
       "vocabFocus": ["小时候", "从小", "爷爷", "奶奶", "教", "词", "不错", "着", "名", "高中", "自己"],
       "sentencePairs": [
         {"zh": "小时候爸妈很忙，我从小就跟爷爷奶奶生活。", "pinyin": "Xiǎoshíhou bàmā hěn máng, wǒ cóngxiǎo jiù gēn yéye nǎinai shēnghuó.", "vi": "Hồi nhỏ bố mẹ rất bận, từ bé tôi đã sống cùng ông bà nội."},
         {"zh": "爷爷每天教我写新词，写得不错的时候奶奶就笑着看我。", "pinyin": "Yéye měitiān jiāo wǒ xiě xīn cí, xiě de búcuò de shíhou nǎinai jiù xiàozhe kàn wǒ.", "vi": "Ông mỗi ngày dạy tôi viết từ mới, lúc viết tốt bà nội mỉm cười nhìn tôi."},
         {"zh": "现在我是高中生了，自己的事情自己做完。", "pinyin": "Xiànzài wǒ shì gāozhōngshēng le, zìjǐ de shìqing zìjǐ zuòwán.", "vi": "Giờ tôi là học sinh cấp 3 rồi, việc của bản thân tự mình làm xong."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Ngày khai giảng & Kỳ thi xếp hạng nhất ở lớp mới",
       "milestoneLabel": "Cột mốc HSK 2 #7 · Tổng hợp Bài 19–21",
       "passageZh": "九月一号开学第一天，我背着新书包走进三楼的新教室。班里一共有三十位同学，还有两位教得非常棒的新老师！开学以后我从头开始认真地复习以前学过的知识，每天拿着铅笔在本子上反复练习。上周五我们班考了第一场小测验，一共五十道题，我没有看错一道题，老师说全部听懂的人就能考第一名！",
       "passagePinyin": "Jiǔ yuè yī hào kāixué dì yī tiān, wǒ bēizhe xīn shūbāo zǒujìn sān lóu de xīn jiàoshì. Bān lǐ yígòng yǒu sānshí wèi tóngxué, hái yǒu liǎng wèi jiāo de fēicháng bàng de xīn lǎoshī! Kāixué yǐhòu wǒ rènzhēn de fùxí, měitiān názhe qiānbǐ zài běnzi shàng liànxí. Shàng zhōuwǔ kǎo le wǔshí dào tí, wǒ méiyǒu kàncuò yí dào tí!",
       "referenceVi": "Ngày 1 tháng 9 ngày đầu tiên khai giảng, tôi đeo cặp sách mới bước vào phòng học mới trên tầng ba. Trong lớp có tổng cộng 30 bạn học và hai thầy cô mới giảng dạy vô cùng tuyệt vời! Sau khi khai giảng tôi nghiêm túc ôn lại kiến thức cũ, ngày nào cũng cầm bút chì luyện đi luyện lại trên vở. Thứ Sáu tuần trước lớp chúng tôi thi bài kiểm tra đầu tiên gồm 50 câu hỏi, tôi không nhìn nhầm một câu nào, thầy bảo ai nghe hiểu hết đều có thể đạt hạng nhất!",
       "keyPointsVi": ["Ngày khai giảng đeo cặp mới vào lớp trên tầng 3 có 30 bạn và 2 thầy cô dạy giỏi", "Chăm chỉ dùng bút chì và vở luyện tập mỗi ngày", "Bài thi 50 câu không nhìn sai câu nào, hướng tới hạng nhất"],
       "vocabFocus": ["开学", "书包", "教室", "班", "位", "教", "得", "认真", "地", "铅笔", "本子", "考", "题", "错", "懂", "第一"],
       "sentencePairs": [
         {"zh": "开学那天我背着新书包走进三楼教室，班里有三十位同学。", "pinyin": "Kāixué nà tiān wǒ bēizhe xīn shūbāo zǒujìn sān lóu jiàoshì, bān lǐ yǒu sānshí wèi tóngxué.", "vi": "Hôm khai giảng tôi đeo ba lô mới vào lớp tầng 3, lớp có 30 bạn học."},
         {"zh": "大家拿着铅笔和本子认真地复习老师教的词。", "pinyin": "Dàjiā názhe qiānbǐ hé běnzi rènzhēn de fùxí lǎoshī jiāo de cí.", "vi": "Mọi người cầm bút chì và vở chăm chú ôn từ mới thầy dạy."},
         {"zh": "五十道题我全听懂了，一道也没有做错！", "pinyin": "Wǔshí dào tí wǒ quán tīngdǒng le, yí dào yě méiyǒu zuòcuò!", "vi": "Năm mươi câu hỏi tôi hiểu hết sạch, không làm sai câu nào!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 21),
     'ESSAY', 2, '{"topicVi":"Viết đoạn tổng kết quá trình học tập của bạn bằng cách kết hợp bổ ngữ kết quả (V+完/懂/错), 得/地 và các số lớn 千/万.","requiredWords":["完","懂","错","不错","得","地","着","千","万","位"],"grammarHints":["V + 完 / V + 懂","Trạng ngữ + 地 + V · V + 得 + Mức độ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 21, 40),

    -- =========================================================================
    -- HSK 2 LESSON 22 (商场、饭馆与美食)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cuối tuần tôi và chị gái đi trung tâm thương mại uống trà sữa.","tokens":["喝奶茶","去大商场","我和姐姐","周末"],"pinyin":"Zhōumò wǒ hé jiějie qù dà shāngchǎng hē nǎichá.","meaningVi":"Cuối tuần tôi và chị gái đi trung tâm thương mại lớn uống trà sữa."}'::jsonb, '["周末我和姐姐去大商场喝奶茶"]'::jsonb, '[]'::jsonb, 22, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Trên bàn có một con cá và một đĩa thịt cừu.","tokens":["和一盘羊肉","一条鱼","桌上放着"],"pinyin":"Zhuō shàng fàngzhe yì tiáo yú hé yì pán yángròu.","meaningVi":"Trên bàn đặt một con cá và một đĩa thịt cừu."}'::jsonb, '["桌上放着一条鱼和一盘羊肉"]'::jsonb, '[]'::jsonb, 22, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Đối diện hiệu thuốc mới mở một quán cơm nhỏ.","tokens":["新开了一家小饭馆","对面","药店"],"pinyin":"Yàodiàn duìmiàn xīn kāi le yì jiā xiǎo fànguǎn.","meaningVi":"Đối diện hiệu thuốc mới mở một quán cơm nhỏ."}'::jsonb, '["药店对面新开了一家小饭馆"]'::jsonb, '[]'::jsonb, 22, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"夏天从冰箱里拿出冰____吃，又凉快又甜！","options":["西瓜","面条","羊肉","红茶"],"pinyin":"Xiàtiān chī bīng xīguā, yòu liángkuai yòu tián!","meaningVi":"Mùa hè ăn dưa hấu mát từ tủ lạnh vừa mát lại vừa ngọt!"}'::jsonb, '["西瓜"]'::jsonb, '[]'::jsonb, 22, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"爷爷不喜欢喝奶茶，他每天早上只喝一杯____。","options":["绿茶","药店","商场","西瓜"],"pinyin":"Yéye měitiān zǎoshang zhǐ hē yì bēi lǜchá.","meaningVi":"Ông nội không thích uống trà sữa, mỗi sáng ông chỉ uống một tách trà xanh."}'::jsonb, '["绿茶"]'::jsonb, '[]'::jsonb, 22, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'CLOZE', 1, '{"sentenceTemplate":"我昨天在商场买了一____黑色的裤子。","options":["条","位","千","名"],"pinyin":"Wǒ zuótiān mǎi le yì tiáo hēisè de kùzi.","meaningVi":"Hôm qua tôi mua một chiếc quần màu đen ở trung tâm thương mại."}'::jsonb, '["条"]'::jsonb, '[]'::jsonb, 22, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'TRANSLATION', 1, '{"meaningVi":"Sinh nhật bố bao giờ cũng ăn một bát mì sợi dài.","pinyin":"Bàba shēngrì de shíhou zǒngshì chī yì wǎn cháng miàntiáo."}'::jsonb, '["爸爸生日的时候总是吃一碗长面条"]'::jsonb, '[]'::jsonb, 22, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'TRANSLATION', 2, '{"meaningVi":"Xin hỏi bạn uống hồng trà nóng hay là trà xanh?","pinyin":"Qǐngwèn nǐ hē rè hóngchá háishi lǜchá?"}'::jsonb, '["请问你喝热红茶还是绿茶"]'::jsonb, '[]'::jsonb, 22, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"冬天的晚上吃羊肉喝热红茶很舒服。","pinyin":"Dōngtiān de wǎnshang chī yángròu hē rè hóngchá hěn shūfu.","meaningVi":"Tối mùa đông ăn thịt cừu uống hồng trà nóng rất dễ chịu.","highlightVocab":["羊肉","红茶"]}'::jsonb, '["冬天的晚上吃羊肉喝热红茶很舒服"]'::jsonb, '[]'::jsonb, 22, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"学校旁边的饭馆儿有鱼肉和面条。","pinyin":"Xuéxiào pángbiān de fànguǎnr yǒu yúròu hé miàntiáo.","meaningVi":"Quán cơm cạnh trường có thịt cá và mì sợi.","highlightVocab":["饭馆","鱼","肉","面条"]}'::jsonb, '["学校旁边的饭馆儿有鱼肉和面条"]'::jsonb, '[]'::jsonb, 22, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 22),
     'ESSAY', 2, '{"topicVi":"Kể về một buổi đi dạo trung tâm thương mại và ăn uống cùng gia đình (mua thuốc ở hiệu thuốc, ăn cá/thịt cừu/mì, tráng miệng dưa hấu và trà).","requiredWords":["商场","饭馆","药店","羊肉","鱼","西瓜","面条","红茶","绿茶","奶茶"],"grammarHints":["一条鱼 / 一碗面条","先…再…"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 22, 40),

    -- =========================================================================
    -- HSK 2 LESSON 23 (生活、上网与休闲)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Ông nội thích buổi sáng vừa uống trà vừa đọc báo.","tokens":["看报纸","喜欢","爷爷早上","喝茶"],"pinyin":"Yéye zǎoshang xǐhuan hēchá kàn bàozhǐ.","meaningVi":"Ông nội buổi sáng thích uống trà đọc báo."}'::jsonb, '["爷爷早上喜欢喝茶看报纸"]'::jsonb, '[]'::jsonb, 23, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chiếc đồng hồ đeo tay này là quà sinh nhật mẹ tặng tôi.","tokens":["送给我的生日礼物","这块手表","是妈妈"],"pinyin":"Zhè kuài shǒubiǎo shì māma sòng gěi wǒ de shēngrì lǐwù.","meaningVi":"Chiếc đồng hồ đeo tay này là quà sinh nhật mẹ tặng tôi."}'::jsonb, '["这块手表是妈妈送给我的生日礼物"]'::jsonb, '[]'::jsonb, 23, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Hiện nay mọi người thường xuyên mua vé máy bay trên mạng.","tokens":["买机票","经常在网上","现在大家"],"pinyin":"Xiànzài dàjiā jīngcháng zài wǎngshang mǎi jīpiào.","meaningVi":"Hiện nay mọi người thường xuyên mua vé máy bay trên mạng."}'::jsonb, '["现在大家经常在网上买机票"]'::jsonb, '[]'::jsonb, 23, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"每天晚上我都____查资料、听中文歌。","options":["上网","过年","洗","床"],"pinyin":"Měitiān wǎnshang wǒ dōu shàngwǎng chá zīliào.","meaningVi":"Mỗi tối tôi đều lên mạng tra tài liệu và nghe nhạc Trung Quốc."}'::jsonb, '["上网"]'::jsonb, '[]'::jsonb, 23, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"祝你____快乐，学习天天进步！","options":["生日","报纸","事情","手表"],"pinyin":"Zhù nǐ shēngrì kuàilè!","meaningVi":"Chúc bạn sinh nhật vui vẻ, học tập ngày càng tiến bộ!"}'::jsonb, '["生日"]'::jsonb, '[]'::jsonb, 23, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'CLOZE', 1, '{"sentenceTemplate":"吃饭以前大家一定要记得把双手____干净！","options":["洗","上网","包","快乐"],"pinyin":"Chīfàn yǐqián yídìng yào bǎ shuāngshǒu xǐ gānjìng!","meaningVi":"Trước khi ăn cơm nhất định phải nhớ rửa sạch hai tay!"}'::jsonb, '["洗"]'::jsonb, '[]'::jsonb, 23, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'TRANSLATION', 1, '{"meaningVi":"Dịp Tết mọi người mặc quần áo màu đỏ quây quần hát hò rất vui vẻ.","pinyin":"Guònián de shíhou dàjiā chuān hóng yīfu chànggē, fēicháng kuàilè."}'::jsonb, '["过年的时候大家穿红衣服唱歌非常快乐"]'::jsonb, '[]'::jsonb, 23, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'TRANSLATION', 2, '{"meaningVi":"Trong túi của tôi có đặt một quyển vở và điện thoại di động.","pinyin":"Wǒ de bāo lǐ fàngzhe yí gè běnzi hé shǒujī."}'::jsonb, '["我的包里放着一个本子和手机"]'::jsonb, '[]'::jsonb, 23, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"明天我有一件重要的事情要办。","pinyin":"Míngtiān wǒ yǒu yí jiàn zhòngyào de shìqing yào bàn.","meaningVi":"Ngày mai tôi có một việc quan trọng cần làm.","highlightVocab":["事情"]}'::jsonb, '["明天我有件重要的事情要办","明天我有一件重要的事情要办"]'::jsonb, '[]'::jsonb, 23, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"起床以后，先收拾好自己的床。","pinyin":"Qǐchuáng yǐhòu, xiān shōushi hǎo zìjǐ de chuáng.","meaningVi":"Sau khi ngủ dậy, thu dọn gọn gàng chiếc giường của mình trước.","highlightVocab":["床"]}'::jsonb, '["起床以后先收拾好自己的床"]'::jsonb, '[]'::jsonb, 23, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 23),
     'ESSAY', 2, '{"topicVi":"Kể về ngày sinh nhật hoặc dịp đón Tết cùng gia đình bạn (những món quà như đồng hồ/túi, lên mạng chuẩn bị gì, ca hát vui vẻ ra sao).","requiredWords":["手表","包","报纸","上网","网上","事情","生日","过年","唱歌","快乐"],"grammarHints":["上网 vs 在网上","祝你…快乐！"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 23, 40),

    -- =========================================================================
    -- HSK 2 LESSON 24 (身体、自然与颜色) + MILESTONE #8
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Anh trai tôi dáng cao lớn, thích chơi bóng rổ.","tokens":["喜欢打篮球","个子很高，","我哥哥"],"pinyin":"Wǒ gēge gèzi hěn gāo, xǐhuan dǎ lánqiú.","meaningVi":"Anh trai tôi vóc dáng rất cao, thích chơi bóng rổ."}'::jsonb, '["我哥哥个子很高喜欢打篮球"]'::jsonb, '[]'::jsonb, 24, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Buổi sáng trên cây có vài chú chim nhỏ đang hót.","tokens":["有几只小鸟在唱歌","树上","早上"],"pinyin":"Zǎoshang shù shàng yǒu jǐ zhī xiǎo niǎo zài chànggē.","meaningVi":"Buổi sáng trên cây có mấy chú chim nhỏ đang hót."}'::jsonb, '["早上树上有几只小鸟在唱歌"]'::jsonb, '[]'::jsonb, 24, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Xem điện thoại lâu quá mắt sẽ bị mỏi đau đấy.","tokens":["会疼的","眼睛","看手机太久，"],"pinyin":"Kàn shǒujī tài jiǔ, yǎnjing huì téng de.","meaningVi":"Xem điện thoại lâu quá mắt sẽ bị đau đấy."}'::jsonb, '["看手机太久眼睛会疼的"]'::jsonb, '[]'::jsonb, 24, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"吃饭以前先去洗手间把两只____洗干净。","options":["手","头","鸟","花"],"pinyin":"Chīfàn yǐqián xiān qù bǎ liǎng zhī shǒu xǐ gānjìng.","meaningVi":"Trước khi ăn cơm hãy đi rửa sạch hai bàn tay trước."}'::jsonb, '["手"]'::jsonb, '[]'::jsonb, 24, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"冬天五点半天就已经____了，路灯全都亮了起来。","options":["黑","白","高","红"],"pinyin":"Dōngtiān wǔ diǎn bàn tiān jiù yǐjīng hēi le.","meaningVi":"Mùa đông 5 giờ rưỡi trời đã tối đen rồi, đèn đường đều bật sáng."}'::jsonb, '["黑"]'::jsonb, '[]'::jsonb, 24, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'CLOZE', 1, '{"sentenceTemplate":"春天公园里开着很多漂亮的____，红的、白的都有。","options":["花","鸟","画","头"],"pinyin":"Chūntiān gōngyuán lǐ kāizhe hěn duō piàoliang de huā.","meaningVi":"Mùa xuân trong công viên nở rất nhiều hoa đẹp, hoa đỏ hoa trắng đều có."}'::jsonb, '["花"]'::jsonb, '[]'::jsonb, 24, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'TRANSLATION', 1, '{"meaningVi":"Bức tranh hoa chim này vẽ đẹp thật đấy!","pinyin":"Zhè zhāng huāniǎo huà huà de zhēn piàoliang!"}'::jsonb, '["这张花鸟画画得真漂亮","这幅花鸟画画得真漂亮"]'::jsonb, '[]'::jsonb, 24, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'TRANSLATION', 2, '{"meaningVi":"Tuyết mùa đông trắng muốt, còn tóc ông nội cũng bạc trắng rồi.","pinyin":"Dōngtiān de xuě báibái de, yéye de tóufa yě bái le."}'::jsonb, '["冬天的雪白白的爷爷的头发也白了"]'::jsonb, '[]'::jsonb, 24, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"昨晚没睡好，今天头和眼睛都有点儿疼。","pinyin":"Zuówǎn méi shuì hǎo, jīntiān tóu hé yǎnjing dōu yǒudiǎnr téng.","meaningVi":"Tối qua ngủ không ngon, hôm nay đầu và mắt đều hơi nhức.","highlightVocab":["头","眼睛","疼"]}'::jsonb, '["昨晚没睡好今天头和眼睛都有点儿疼"]'::jsonb, '[]'::jsonb, 24, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"她花三百元买了一件红衬衫和白鞋。","pinyin":"Tā huā sānbǎi yuán mǎi le yí jiàn hóng chènshān hé bái xié.","meaningVi":"Cô ấy tiêu 300 tệ mua một chiếc áo sơ mi đỏ và giày trắng.","highlightVocab":["花","红","白"]}'::jsonb, '["她花三百元买了一件红衬衫和白鞋"]'::jsonb, '[]'::jsonb, 24, 26),

    -- HSK 2 Milestone #8 Reading Passages (Bài 22-24)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Ngày Tết sum họp tại quán ăn & Bữa tiệc ấm áp",
       "milestoneLabel": "Cột mốc HSK 2 #8 · Tổng hợp Bài 22–24",
       "passageZh": "快过年了，妈妈让我先去超市旁边的药店给爷爷买药，然后再到商场前面的饭馆儿等大家。晚上全家高高兴兴地聚在一起吃年夜饭，爸爸点了一大条红烧鱼、一盘热羊肉和几碗长寿面条！奶奶还切了一大盘又甜又红的西瓜。吃完饭以后，我们在客厅喝红茶、绿茶或者冰奶茶，一边吃瓜一边唱歌，祝爷爷奶奶身体健康、新年快乐！",
       "passagePinyin": "Kuài guònián le, māma ràng wǒ xiān qù shāngchǎng pángbiān de yàodiàn gěi yéye mǎi yào, ránhòu zài dào fànguǎnr děng dàjiā. Wǎnshang quánjiā diǎn le yì tiáo hóngshāoyú, yì pán rè yángròu hé jǐ wǎn miàntiáo! Chīwán fàn yǐhòu, wǒmen hē hóngchá, lǜchá huòzhě nǎichá, yìbiān chànggē, zhù yéye nǎinai xīnnián kuàilè!",
       "referenceVi": "Sắp ăn Tết rồi, mẹ bảo tôi ghé hiệu thuốc bên cạnh siêu thị mua thuốc cho ông nội trước, sau đó mới tới quán cơm trước trung tâm thương mại đợi mọi người. Buổi tối cả nhà vui vẻ quây quần ăn cơm tất niên, bố gọi một con cá kho tàu lớn, một đĩa thịt cừu nóng và mấy bát mì trường thọ! Bà nội còn gọt một đĩa lớn dưa hấu đỏ vừa ngọt vừa mát. Ăn xong mọi người ngồi phòng khách uống hồng trà, trà xanh hoặc trà sữa, vừa ăn dưa vừa hát, chúc ông bà sức khỏe dồi dào, năm mới vui vẻ!",
       "keyPointsVi": ["Mua thuốc cho ông ở hiệu thuốc rồi tới quán ăn trước trung tâm thương mại họp mặt", "Bữa cơm tất niên có cá kho, thịt cừu, mì sợi và dưa hấu đỏ", "Sau bữa tối uống hồng trà/trà xanh/trà sữa, ca hát chúc Tết ông bà"],
       "vocabFocus": ["过年", "药店", "商场", "饭馆", "鱼", "羊肉", "面条", "西瓜", "红茶", "绿茶", "奶茶", "唱歌", "快乐"],
       "sentencePairs": [
         {"zh": "妈妈让我先去药店买药，再去商场前面的饭馆儿。", "pinyin": "Māma ràng wǒ xiān qù yàodiàn mǎi yào, zài qù shāngchǎng qiánmiàn de fànguǎnr.", "vi": "Mẹ bảo tôi tới hiệu thuốc mua thuốc trước rồi mới qua quán cơm trước trung tâm thương mại."},
         {"zh": "爸爸点了一条大鱼、羊肉和面条，还有甜西瓜。", "pinyin": "Bàba diǎn le yì tiáo dà yú, yángròu hé miàntiáo, hái yǒu tián xīguā.", "vi": "Bố gọi một con cá to, thịt cừu và mì sợi, lại có dưa hấu ngọt."},
         {"zh": "大家一边喝红茶、绿茶或者奶茶，一边快乐地唱歌！", "pinyin": "Dàjiā yìbiān hē hóngchá, lǜchá huòzhě nǎichá, yìbiān kuàilè de chànggē!", "vi": "Mọi người vừa uống hồng trà, trà xanh hoặc trà sữa, vừa vui vẻ ca hát!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Thói quen sinh hoạt lành mạnh & Chăm sóc đôi mắt",
       "milestoneLabel": "Cột mốc HSK 2 #8 · Tổng hợp Bài 22–24",
       "passageZh": "这周工作的事情特别多，我每天晚上都要上网查资料，到了半夜十二点才睡觉。昨天早上起床的时候，我发现自己头有点儿疼，眼睛又累又干，看看床头的手表已经八点十分了！爸爸看到后告诉我：别整天只低头看手机和电脑，周末出去看看阳台的红花白花、听听树上的鸟叫声，还要记得早点洗洗睡，身体比什么事情都重要！",
       "passagePinyin": "Zhè zhōu gōngzuò de shìqing tèbié duō, wǒ měitiān wǎnshang dōu yào shàngwǎng chá zīliào. Zuótiān zǎoshang qǐchuáng shí, wǒ fāxiàn tóu yǒudiǎnr téng, yǎnjing yòu lèi yòu gān! Bàba gàosu wǒ: bié zhěngtiān kàn shǒujī, zhōumò chūqù kànkan hónghuā báihuā hé xiǎo niǎo!",
       "referenceVi": "Tuần này công việc đặc biệt nhiều, tối nào tôi cũng phải lên mạng tra tài liệu, tới nửa đêm 12 giờ mới ngủ. Sáng qua khi dậy khỏi giường tôi thấy đầu hơi đau, đôi mắt vừa mỏi vừa khô, nhìn đồng hồ đeo tay cạnh giường đã 8 giờ 10 rồi! Bố thấy vậy bảo tôi: đừng suốt ngày chỉ cúi đầu nhìn điện thoại và máy tính, cuối tuần ra ngoài ngắm hoa đỏ hoa trắng trên ban công, nghe tiếng chim hót trên cây, lại nhớ đi rửa mặt ngủ sớm, sức khỏe quan trọng hơn bất cứ chuyện gì!",
       "keyPointsVi": ["Tuần này nhiều việc phải lên mạng làm khuya nên sáng dậy thấy đau đầu và mỏi mắt", "Nhìn đồng hồ đã 8 giờ 10 sáng", "Bố khuyên bớt xem điện thoại, cuối tuần ngắm hoa ngắm chim và ngủ sớm giữ sức khỏe"],
       "vocabFocus": ["事情", "上网", "床", "头", "疼", "眼睛", "手表", "红", "白", "花", "鸟", "洗"],
       "sentencePairs": [
         {"zh": "这周事情多，我晚上经常上网到很晚，今天头和眼睛都疼。", "pinyin": "Zhè zhōu shìqing duō, wǒ wǎnshang jīngcháng shàngwǎng dào hěn wǎn, jīntiān tóu hé yǎnjing dōu téng.", "vi": "Tuần này nhiều việc, tối tôi hay lên mạng muộn, hôm nay đầu và mắt đều đau."},
         {"zh": "起床一看手表，已经八点十分了！", "pinyin": "Qǐchuáng yí kàn shǒubiǎo, yǐjīng bā diǎn shí fēn le!", "vi": "Ngủ dậy nhìn đồng hồ đã 8 giờ 10 phút rồi!"},
         {"zh": "多看看红花和树上的小鸟，洗完手早点休息！", "pinyin": "Duō kànkan hónghuā hé shù shàng de xiǎo niǎo, xǐwán shǒu zǎodiǎn xiūxi!", "vi": "Ngắm hoa đỏ và chim nhỏ trên cây nhiều hơn, rửa tay xong nghỉ ngơi sớm đi!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 24),
     'ESSAY', 2, '{"topicVi":"Miêu tả bức tranh thiên nhiên hoặc khu vườn gần nhà bạn (hoa màu gì, chim hót, bầu trời, người cao hay thấp, cảm giác khỏe khoắn).","requiredWords":["头","眼睛","手","个子","高","鸟","花","画","白","黑","红"],"grammarHints":["着 (trạng thái tồn tại)","花 + Thời gian/Tiền"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 24, 40),

    -- =========================================================================
    -- HSK 2 LESSON 25 (运动、天气与日常动作)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin hãy mở sách tiếng Hán trang thứ mười ra.","tokens":["第十页","汉语书","请大家打开"],"pinyin":"Qǐng dàjiā dǎkāi Hànyǔ shū dì shí yè.","meaningVi":"Xin mọi người mở sách tiếng Hán trang thứ mười."}'::jsonb, '["请大家打开汉语书第十页"]'::jsonb, '[]'::jsonb, 25, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm qua trời âm u mưa, hôm nay cuối cùng trời cũng hửng nắng rồi.","tokens":["今天终于晴了","阴天下雨，","昨天"],"pinyin":"Zuótiān yīntiān xià yǔ, jīntiān zhōngyú qíng le.","meaningVi":"Hôm qua trời âm u mưa, hôm nay cuối cùng nắng rồi."}'::jsonb, '["昨天阴天下雨今天终于晴了"]'::jsonb, '[]'::jsonb, 25, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Đàn cá bơi trong nước nhanh thật đấy!","tokens":["游得真快","在水里","鱼儿"],"pinyin":"Yúr zài shuǐ lǐ yóu de zhēn kuài!","meaningVi":"Cá bơi trong nước nhanh thật!"}'::jsonb, '["鱼儿在水里游得真快"]'::jsonb, '[]'::jsonb, 25, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"男生们每天下午四点半都去操场____足球。","options":["踢","打","游","拿"],"pinyin":"Nánshēngmen měitiān xiàwǔ qù cāochǎng tī zúqiú.","meaningVi":"Các bạn nam mỗi chiều bốn giờ rưỡi đều ra sân đá bóng."}'::jsonb, '["踢"]'::jsonb, '[]'::jsonb, 25, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"外面下大雨了，你能帮我把门口的雨伞____进来吗？","options":["拿","跑","动","踢"],"pinyin":"Nǐ néng bāng wǒ bǎ yǔsǎn ná jìnlái ma?","meaningVi":"Ngoài trời mưa to rồi, bạn giúp tôi cầm chiếc ô ở cửa vào đây được không?"}'::jsonb, '["拿"]'::jsonb, '[]'::jsonb, 25, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'CLOZE', 1, '{"sentenceTemplate":"天有点儿____，看起来下午可能会下雪或者下雨。","options":["阴","晴","动","球"],"pinyin":"Tiān yǒudiǎnr yīn, kěnéng huì xià yǔ.","meaningVi":"Trời hơi âm u, có vẻ chiều có thể sẽ mưa hoặc tuyết."}'::jsonb, '["阴"]'::jsonb, '[]'::jsonb, 25, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'TRANSLATION', 1, '{"meaningVi":"Lúc chụp ảnh mọi người đứng yên đừng nhúc nhích nhé!","pinyin":"Zhàoxiàng de shíhou dàjiā bié dòng!"}'::jsonb, '["照相的时候大家别动","照相的时候大家不要动"]'::jsonb, '[]'::jsonb, 25, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'TRANSLATION', 2, '{"meaningVi":"Nhớ sau khi xuống máy bay phải gọi điện cho tôi ngay nhé.","pinyin":"Jìde xià fēijī yǐhòu gěi wǒ dǎ diànhuà."}'::jsonb, '["记得下飞机以后给我打电话"]'::jsonb, '[]'::jsonb, 25, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"今天天气晴了，我们打篮球或者踢足球吧。","pinyin":"Jīntiān tiānqì qíng le, wǒmen dǎ lánqiú huòzhě tī zúqiú ba.","meaningVi":"Hôm nay trời nắng rồi, chúng ta chơi bóng rổ hoặc đá bóng nhé.","highlightVocab":["晴","篮球","足球"]}'::jsonb, '["今天天气晴了我们打篮球或者踢足球吧"]'::jsonb, '[]'::jsonb, 25, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"弟弟沿着路跑得真快，快追上球了！","pinyin":"Dìdi yánzhe lù pǎo de zhēn kuài, kuài zhuīshàng qiú le!","meaningVi":"Em trai chạy dọc đường nhanh thật, sắp đuổi kịp quả bóng rồi!","highlightVocab":["跑","球"]}'::jsonb, '["弟弟沿着路跑得真快快追上球了"]'::jsonb, '[]'::jsonb, 25, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 25),
     'ESSAY', 2, '{"topicVi":"Viết về một buổi chiều chơi thể thao ngoài trời cùng bạn bè (thời tiết nắng hay âm u, chơi bóng đá hay bóng rổ, chạy nhanh thế nào).","requiredWords":["跑","踢","游","球","篮球","足球","晴","阴","打","拿","动"],"grammarHints":["打 + 球 / 踢 + 球","打开 + Cửa/Sách"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 25, 40),

    -- =========================================================================
    -- HSK 2 LESSON 26 (态度、社交与日常沟通)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Ngại quá, xin hỏi nhà vệ sinh ở tầng mấy ạ?","tokens":["在几楼","请问洗手间","不好意思，"],"pinyin":"Bù hǎoyìsi, qǐngwèn xǐshǒujiān zài jǐ lóu?","meaningVi":"Ngại quá, xin hỏi nhà vệ sinh ở tầng mấy?"}'::jsonb, '["不好意思请问洗手间在几楼"]'::jsonb, '[]'::jsonb, 26, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đừng quên mang theo bút chì và vé thi nhé!","tokens":["带铅笔和准考证","别忘了","明天考试，"],"pinyin":"Míngtiān kǎoshì, bié wàng le dài qiānbǐ hé piào.","meaningVi":"Ngày mai thi, đừng quên mang bút chì nhé!"}'::jsonb, '["明天考试别忘了带铅笔和准考证"]'::jsonb, '[]'::jsonb, 26, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Anh trai tặng cho tôi một chiếc đồng hồ mới màu trắng.","tokens":["一块白色新手表","送给我","哥哥"],"pinyin":"Gēge sòng gěi wǒ yí kuài báisè xīn shǒubiǎo.","meaningVi":"Anh trai tặng tôi một chiếc đồng hồ đeo tay mới màu trắng."}'::jsonb, '["哥哥送给我一块白色新手表"]'::jsonb, '[]'::jsonb, 26, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"整天待在家里什么都不做，太____了，我们出去走走吧！","options":["没意思","不好意思","快乐","干净"],"pinyin":"Zhěngtiān zài jiā tài méi yìsi le!","meaningVi":"Cả ngày ở lì trong nhà không làm gì chán quá đi mất, ra ngoài dạo chút đi!"}'::jsonb, '["没意思"]'::jsonb, '[]'::jsonb, 26, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"外边很冷，____教室里开着空调，暖和极了。","options":["但","跟","别","啊"],"pinyin":"Wàibian hěn lěng, dàn jiàoshì lǐ hěn nuǎnhuo.","meaningVi":"Bên ngoài rất lạnh, nhưng trong phòng học bật điều hòa nên cực kỳ ấm áp."}'::jsonb, '["但"]'::jsonb, '[]'::jsonb, 26, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'CLOZE', 1, '{"sentenceTemplate":"请____我五分钟，我拿完包马上就下来找你！","options":["等","笑","送","忘"],"pinyin":"Qǐng děng wǒ wǔ fēnzhōng!","meaningVi":"Xin đợi tôi năm phút, tôi lấy túi xong sẽ xuống ngay!"}'::jsonb, '["等"]'::jsonb, '[]'::jsonb, 26, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'TRANSLATION', 1, '{"meaningVi":"Cuối tuần tôi muốn cùng bạn bè ra sân bay tiễn thầy giáo.","pinyin":"Zhōumò wǒ xiǎng gēn péngyou qù jīchǎng sòng lǎoshī."}'::jsonb, '["周末我想跟朋友去机场送老师"]'::jsonb, '[]'::jsonb, 26, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'TRANSLATION', 2, '{"meaningVi":"Nghe thấy câu chuyện cười đó, mọi người đều bật cười tươi.","pinyin":"Tīngdào nàge gùshi, dàjiā dōu kāixīn de xiào le."}'::jsonb, '["听到那个故事大家都开心地笑了"]'::jsonb, '[]'::jsonb, 26, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你能帮我把这个包送到二间教室吗？","pinyin":"Nǐ néng bāng wǒ bǎ zhège bāo sòngdào èr jiān jiàoshì ma?","meaningVi":"Bạn giúp tôi mang chiếc túi này sang hai phòng học bên kia được không?","highlightVocab":["帮","送","间"]}'::jsonb, '["你能帮我把这个包送到二间教室吗","你能帮我把这个包送到教室吗"]'::jsonb, '[]'::jsonb, 26, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"这里的春天风景真美啊！","pinyin":"Zhèlǐ de chūntiān fēngjǐng zhēn měi a!","meaningVi":"Phong cảnh mùa xuân ở đây đẹp quá đi mất!","highlightVocab":["啊"]}'::jsonb, '["这里的春天风景真美啊"]'::jsonb, '[]'::jsonb, 26, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 26),
     'ESSAY', 2, '{"topicVi":"Viết đoạn hội thoại hoặc câu chuyện ngắn khi bạn đi trễ hẹn gặp bạn bè (nói lời ngại ngùng xin lỗi, nhờ giúp đỡ, tặng quà hoặc cùng đi dạo).","requiredWords":["笑","不好意思","别","让","帮","跟","等","送","忘","但"],"grammarHints":["不好意思 + Câu hỏi/Xin lỗi","别 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 26, 40),

    -- =========================================================================
    -- HSK 2 LESSON 27 (时间、程度与逻辑表达) + MILESTONE #9 (FULL HSK 2 v3.0)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tại sao hôm nay bạn tới lớp sớm như vậy?","tokens":["这么早来教室","你为什么","今天"],"pinyin":"Nǐ wèishénme jīntiān zhème zǎo lái jiàoshì?","meaningVi":"Tại sao hôm nay bạn tới lớp học sớm như thế?"}'::jsonb, '["你为什么今天这么早来教室","今天你为什么这么早来教室"]'::jsonb, '[]'::jsonb, 27, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bắt đầu từ hôm nay tôi phải ôn từ mới mỗi ngày.","tokens":["每天复习生词","我要","从今天开始，"],"pinyin":"Cóng jīntiān kāishǐ, wǒ yào měitiān fùxí shēngcí.","meaningVi":"Bắt đầu từ hôm nay, tôi muốn mỗi ngày ôn từ mới."}'::jsonb, '["从今天开始我要每天复习生词"]'::jsonb, '[]'::jsonb, 27, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Ngồi chờ một lát đi, tàu hỏa sắp đến rồi!","tokens":["火车快要到了","坐一会儿吧，","你先"],"pinyin":"Nǐ xiān zuò yíhuìr ba, huǒchē kuàiyào dào le!","meaningVi":"Bạn ngồi một lát đi, tàu hỏa sắp đến rồi!"}'::jsonb, '["你先坐一会儿吧火车快要到了"]'::jsonb, '[]'::jsonb, 27, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"____做不仅更容易记住生词，而且不容易写错字！","options":["这样","这么","那么","为什么"],"pinyin":"Zhèyàng zuò bùjǐn gèng róngyì jìzhù shēngcí.","meaningVi":"Làm như vậy không những dễ nhớ từ mới hơn mà còn không dễ viết sai chữ!"}'::jsonb, '["这样"]'::jsonb, '[]'::jsonb, 27, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"今天天气____好，我们一起出去拍照吧！","options":["那么","那样","一会儿","开始"],"pinyin":"Jīntiān tiānqì nàme hǎo, wǒmen yìqǐ chūqù pāizhào ba!","meaningVi":"Hôm nay thời tiết đẹp như thế kia, chúng ta cùng ra ngoài chụp ảnh đi!"}'::jsonb, '["那么"]'::jsonb, '[]'::jsonb, 27, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'CLOZE', 1, '{"sentenceTemplate":"下____一上午九点，我们班有一次小考试。","options":["周","日","时","从"],"pinyin":"Xià zhōuyī shàngwǔ jiǔ diǎn wǒmen bān yǒu kǎoshì.","meaningVi":"9 giờ sáng thứ Hai tuần sau lớp chúng tôi có bài kiểm tra nhỏ."}'::jsonb, '["周"]'::jsonb, '[]'::jsonb, 27, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'TRANSLATION', 1, '{"meaningVi":"Sắp ăn Tết rồi, mọi người trong nhà ai cũng bận chuẩn bị.","pinyin":"Kuàiyào guònián le, jiālǐ rén dōu mángzhe zhǔnbèi."}'::jsonb, '["快要过年了家里人都忙着准备"]'::jsonb, '[]'::jsonb, 27, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'TRANSLATION', 2, '{"meaningVi":"Tôi hy vọng có thể nói tiếng Trung hay giống như thầy giáo vậy.","pinyin":"Wǒ xīwàng néng xiàng lǎoshī nàyàng shuō yì kǒu hǎo Zhōngwén."}'::jsonb, '["我希望能像老师那样说一口好中文","我希望像老师那样说好中文"]'::jsonb, '[]'::jsonb, 27, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"出门旅游时，别忘了带手机和钱包。","pinyin":"Chūmén lǚyóu shí, bié wàng le dài shǒujī hé qiánbāo.","meaningVi":"Lúc ra ngoài đi du lịch đừng quên mang điện thoại và ví tiền.","highlightVocab":["时"]}'::jsonb, '["出门旅游时别忘了带手机和钱包"]'::jsonb, '[]'::jsonb, 27, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"2026年10月1日我们坐火车开始旅行。","pinyin":"2026 nián shí yuè yī rì wǒmen zuò huǒchē kāishǐ lǚxíng.","meaningVi":"Ngày 1 tháng 10 năm 2026 chúng tôi đi tàu hỏa bắt đầu chuyến du lịch.","highlightVocab":["日","开始"]}'::jsonb, '["2026年10月1日我们坐火车开始旅行"]'::jsonb, '[]'::jsonb, 27, 26),

    -- HSK 2 Milestone #9 Reading Passages (Bài 25-27 · Tổng kết Full HSK 2 PREP 3.0)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Buổi chiều thể thao đầy tiếng cười & Lời hẹn cuối tuần",
       "milestoneLabel": "Tổng kết Full HSK 2 ver 3.0 · Bài 25–27",
       "passageZh": "这周前几天一直阴天，今天早上终于晴了！下午下课以后，班里的男生们不想整天待在宿舍觉得没意思，就约好一起去操场踢足球、打篮球，我也跟着跑去给他们加油。快要开始比赛时，王明突然不好意思地笑起来：原来他早上出门太急，忘了拿球鞋过来！好在教室旁边有同学借给他一双，大家玩得开心极了！",
       "passagePinyin": "Zhè zhōu qián jǐ tiān yìzhí yīntiān, jīntiān zǎoshang zhōngyú qíng le! Xiàwǔ xiàkè yǐhòu, bān lǐ de nánshēngmen juéde méi yìsi, jiù yuēhǎo yìqǐ qù cāochǎng tī zúqiú, dǎ lánqiú. Kuàiyào kāishǐ bǐsài shí, Wáng Míng tūrán bù hǎoyìsi de xiào qǐlái: tā wàng le ná qiúxié guòlái!",
       "referenceVi": "Mấy ngày đầu tuần này trời cứ âm u suốt, sáng nay cuối cùng đã hửng nắng rồi! Chiều tan học xong, các bạn nam trong lớp không muốn ở lì trong ký túc xá thấy chán nên hẹn nhau cùng ra sân đá bóng và chơi bóng rổ, tôi cũng chạy theo đi cổ vũ cho họ. Lúc sắp bắt đầu trận đấu, Vương Minh bỗng ngại ngùng bật cười: hóa ra sáng nay cậu ấy ra khỏi nhà vội quá nên quên mang giày đá bóng tới! May mà có bạn học ở lớp bên cạnh cho mượn một đôi, mọi người chơi vui hết sức!",
       "keyPointsVi": ["Mấy ngày đầu tuần âm u, sáng nay trời nắng nên tan học rủ nhau đi đá bóng và bóng rổ", "Lúc sắp bắt đầu trận đấu Vương Minh ngại ngùng cười vì quên mang giày thể thao", "May có bạn cùng lớp cho mượn giày, cả nhóm chơi rất vui"],
       "vocabFocus": ["周", "阴", "晴", "没意思", "踢", "足球", "篮球", "跑", "快要", "开始", "时", "不好意思", "笑", "忘", "拿"],
       "sentencePairs": [
         {"zh": "前几天一直阴天，今天终于晴了，我们去踢足球打篮球！", "pinyin": "Qián jǐ tiān yìzhí yīntiān, jīntiān zhōngyú qíng le, wǒmen qù tī zúqiú dǎ lánqiú!", "vi": "Mấy hôm trước trời âm u suốt, hôm nay cuối cùng nắng rồi, chúng ta đi đá bóng chơi bóng rổ thôi!"},
         {"zh": "快要开始比赛时，他不好意思地笑着说忘了拿球鞋。", "pinyin": "Kuàiyào kāishǐ bǐsài shí, tā bù hǎoyìsi de xiàozhe shuō wàng le ná qiúxié.", "vi": "Lúc sắp bắt đầu thi đấu, cậu ấy ngại ngùng cười bảo quên mang giày đá bóng."},
         {"zh": "虽然出了小问题，但跟大家一起运动真开心啊！", "pinyin": "Suīrán chū le xiǎo wèntí, dàn gēn dàjiā yìqǐ yùndòng zhēn kāixīn a!", "vi": "Tuy gặp chút sự cố nhỏ nhưng vận động cùng mọi người vui thật đấy!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Tốt nghiệp trọn bộ HSK 2 ver 3.0 — Tự tin chinh phục HSK 3",
       "milestoneLabel": "Tổng kết Full HSK 2 ver 3.0 · Bài 25–27",
       "passageZh": "很多刚开始学中文的朋友常常问我：为什么你能这么快就学会那么多汉字和句子？其实我也没有什么秘密，只是从第一天开始，每天花三十分钟把新词写完、听懂，再像老师教的那样大声读一会儿！这样坚持了几个周以后，你就会发现自己不仅看懂了长长的文章，而且在生活中也能用中文跟外国朋友自然地聊天，迎接美好的 HSK 3 吧！",
       "passagePinyin": "Hěn duō gāng kāishǐ xué Zhōngwén de péngyou chángcháng wèn wǒ: wèishénme nǐ néng zhème kuài jiù xuéhuì nàme duō Hànzì hé jùzi? Qíshí wǒ yě méiyǒu shénme mìmì, zhǐshì cóng dì yī tiān kāishǐ, měitiān huā sānshí fēnzhōng bǎ xīncí xiěwán, tīngdǒng, zài xiàng lǎoshī jiāo de nàyàng dàshēng dú yíhuìr! Zhèyàng jiānchí le jǐ gè zhōu yǐhòu, nǐ yídìng néng xīn de chénggōng!",
       "referenceVi": "Rất nhiều bạn mới bắt đầu học tiếng Trung thường hỏi tôi: tại sao bạn có thể nhanh như vậy đã học thuộc nhiều chữ Hán và câu văn đến thế? Thật ra tôi cũng chẳng có bí quyết gì, chỉ là bắt đầu từ ngày đầu tiên, mỗi ngày dành 30 phút viết xong và nghe hiểu từ mới, rồi đọc to một lát giống như cách thầy cô dạy vậy! Kiên trì như thế vài tuần xong, bạn sẽ phát hiện bản thân không những đọc hiểu được những đoạn văn dài mà trong đời sống cũng có thể trò chuyện tự nhiên bằng tiếng Trung với bạn bè nước ngoài, sẵn sàng đón HSK 3 tươi đẹp nhé!",
       "keyPointsVi": ["Bạn mới hay hỏi tại sao học nhanh nhiều chữ và câu đến vậy", "Bí quyết chỉ là ngay từ ngày đầu mỗi ngày dành 30 phút viết xong, nghe hiểu và đọc to một lát theo cách thầy dạy", "Kiên trì vài tuần như vậy sẽ đọc hiểu bài dài và tự tin giao tiếp lên HSK 3"],
       "vocabFocus": ["开始", "为什么", "这么", "那么", "从", "教", "那样", "一会儿", "这样", "周", "完", "懂", "跟", "外国"],
       "sentencePairs": [
         {"zh": "大家常问：为什么你能这么快学会那么多词？", "pinyin": "Dàjiā cháng wèn: wèishénme nǐ néng zhème kuài xuéhuì nàme duō cí?", "vi": "Mọi người hay hỏi: tại sao bạn có thể học nhanh nhiều từ đến thế?"},
         {"zh": "我只是从第一天开始，每天花时间像老师那样练习一会儿。", "pinyin": "Wǒ zhǐshì cóng dì yī tiān kāishǐ, měitiān huā shíjiān xiàng lǎoshī nàyàng liànxí yíhuìr.", "vi": "Tôi chỉ là bắt đầu từ ngày đầu tiên, mỗi ngày dành thời gian luyện một lát giống như thầy cô vậy."},
         {"zh": "只要这样坚持几周，你一定会看到很不错的变化！", "pinyin": "Zhǐyào zhèyàng jiānchí jǐ zhōu, nǐ yídìng huì kàndào hěn búcuò de biànhuà!", "vi": "Chỉ cần kiên trì mấy tuần như vậy, bạn nhất định sẽ thấy sự thay đổi rất tuyệt vời!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 27),
     'ESSAY', 3, '{"topicVi":"Bài viết tốt nghiệp Full HSK 2 ver 3.0 (6–8 câu): Chia sẻ bí quyết học tiếng Trung của bạn từ lúc bắt đầu đến khi hoàn thành trọn bộ 27 bài HSK 2 và kế hoạch tiếp theo.","requiredWords":["为什么","从","开始","一会儿","这么","这样","那么","那样","周","时","日"],"grammarHints":["为什么…这么…","从…开始","这样 / 那样"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 27, 40);
