-- V11: Complete HSK 2 Curriculum (Course HSK2_V3, 15 Lessons, 180 Core Vocabularies,
-- ~190 New HSK 2 Hanzi Characters, 30 Grammar Points, 175 Exercises including 5 Cumulative Reading Milestones)

INSERT INTO courses (code, title, description, order_index)
VALUES (
    'HSK2_V3',
    'HSK 2 Chuẩn 3.0 — Giao tiếp & Câu phức (15 Bài)',
    'Lộ trình 15 bài học HSK 2 cốt lõi (180 từ vựng, hơn 180 chữ Hán mới, 30 điểm ngữ pháp trọng tâm, luyện viết cả câu và 5 cột mốc đọc dịch tổng hợp).',
    2
)
ON CONFLICT (code) DO UPDATE SET
    title = EXCLUDED.title,
    description = EXCLUDED.description,
    order_index = EXCLUDED.order_index;

-- Upsert 15 structured HSK 2 Lessons
INSERT INTO lessons (course_id, lesson_number, order_index, title, lesson_type, summary)
VALUES
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 1, 1, '旅游与季节 (Du lịch & Bốn mùa)', 'STANDARD', '12 từ vựng về bốn mùa, thời tiết du lịch (春天, 夏天, 秋天, 冬天, 晴天, 阴天, 刮风) và cấu trúc nhân quả 因为…所以…, 最好.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 2, 2, '每天的习惯 (Thói quen & Vận động mỗi ngày)', 'STANDARD', '12 từ vựng thể thao sức khỏe (运动, 跑步, 游泳, 踢足球, 打篮球, 健康, 生气, 累) cùng 每…都…, 已经, 刚才.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 3, 3, '问路与交通 (Hỏi đường & Phương tiện)', 'STANDARD', '12 từ vựng phương tiện và chỉ đường (公共汽车, 地铁, 自行车, 骑, 离, 远, 近, 往, 左边, 右边, 旁边, 一直) + Cột mốc đọc hiểu #1.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 4, 4, '比较与变化 (So sánh & Thay đổi)', 'STANDARD', '12 từ vựng so sánh và ngoại hình (比, 更, 最, 一样, 高大, 矮, 长, 短, 胖, 瘦, 越来越, 变化).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 5, 5, '经历与回忆 (Trải nghiệm & Kỷ niệm)', 'STANDARD', '12 từ vựng kể trải nghiệm với trợ từ 过 (以前, 以后, 过去, 希望, 觉得, 记得, 忘记, 故事, 照片, 照相, 开心).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 6, 6, '准备与计划 (Chuẩn bị & Kế hoạch)', 'STANDARD', '12 từ vựng học tập và dự định (准备, 打算, 计划, 决定, 参加, 比赛, 考试, 成绩, 复习, 练习, 认真, 加油) + Cột mốc đọc hiểu #2.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 7, 7, '生病与照顾 (Sức khỏe & Chăm sóc)', 'STANDARD', '12 từ vựng triệu chứng bệnh và khuyên nhủ (感冒, 发烧, 咳嗽, 头疼, 药, 吃药, 照顾, 担心, 舒服, 应该, 必须, 注意).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 8, 8, '家里与日常 (Không gian sống & Sinh hoạt)', 'STANDARD', '12 từ vựng ngôi nhà và dọn dẹp với trạng thái V+着 (阳台, 客厅, 厨房, 卧室, 洗手间, 门, 窗户, 空调, 冰箱, 打扫, 干净, 乱).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 9, 9, '购物与颜色 (Mua sắm, Màu sắc & Kích cỡ)', 'STANDARD', '12 từ vựng màu sắc và trang phục (颜色, 红色, 黑色, 白色, 蓝色, 黄色, 绿色, 衬衫, 裤子, 鞋, 试, 合适) + Cột mốc đọc hiểu #3.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 10, 10, '请客与餐厅 (Mời khách & Ăn uống)', 'STANDARD', '12 từ vựng gọi món, mùi vị và mời bạn bè (请客, 服务员, 菜单, 点菜, 啤酒, 咖啡, 甜, 辣, 咸, 酸, 饱, 饿).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 11, 11, '工作与职场 (Công việc & Đồng nghiệp)', 'STANDARD', '12 từ vựng công sở và bổ ngữ kết quả (同事, 老板, 经理, 办公室, 会议, 开会, 邮件, 打印, 帮忙, 帮助, 辛苦, 容易).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 12, 12, '兴趣与爱好 (Sở thích & Giải trí)', 'STANDARD', '12 từ vựng giải trí, thư pháp và bổ ngữ trình độ V+得+Adj (兴趣, 爱好, 音乐, 跳舞, 画画, 书法, 聊天, 散步, 爬山, 钓鱼, 有意思, 感兴趣) + Cột mốc đọc hiểu #4.'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 13, 13, '表达与沟通 (Giao tiếp, Đề nghị & Nhờ vả)', 'STANDARD', '12 từ vựng giao tiếp và câu sai khiến 请/让/叫 (告诉, 回答, 解释, 介绍, 邀请, 同意, 拒绝, 建议, 意思, 明白, 清楚, 声音).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 14, 14, '时间与顺序 (Thời lượng, Tần suất & Trình tự)', 'STANDARD', '12 từ vựng tần suất và phó từ 就/才, 还是/或者 (次, 遍, 马上, 立刻, 突然, 经常, 总是, 有时候, 终于, 还是, 或者, 就).'),
    ((SELECT id FROM courses WHERE code = 'HSK2_V3'), 15, 15, '梦想与未来 (Liên từ phức & Mục tiêu tương lai)', 'STANDARD', '12 từ vựng liên từ nâng cao và khát vọng tương lai (虽然, 但是, 如果, 不仅, 而且, 只要, 一定, 可能, 成功, 努力, 梦想, 未来) + Cột mốc đọc hiểu #5.')
ON CONFLICT (course_id, lesson_number) DO UPDATE SET
    order_index = EXCLUDED.order_index,
    title = EXCLUDED.title,
    lesson_type = EXCLUDED.lesson_type,
    summary = EXCLUDED.summary;

-- Clear prior child rows for HSK2_V3 so migration is safely idempotent
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3'
);

DELETE FROM grammar_points
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3'
);

DELETE FROM vocabularies
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HSK2_V3'
);

-- Insert HSK 2 Hanzi characters safely (ON CONFLICT DO NOTHING preserves existing HSK 1 first_lesson_id)
INSERT INTO hanzi_characters (char_value, pinyin_default, radical, stroke_count, decomposition, meaning_vi, mnemonic_vi, confusable_chars, first_lesson_id)
VALUES
    -- Lesson 1
    ('旅', 'lǚ', '方', 10, '⿰方⿱𠂉氏', 'du lịch (旅游)', 'Bộ Phương (方) cầm cờ dẫn đoàn người đi du lịch.', '["族","放","游"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('游', 'yóu', '氵', 12, '氵+斿', 'bơi, du ngoạn (旅游, 游泳)', 'Có nước (氵) và người bơi theo dòng nước (旅游, 游泳).', '["旅","流","戏"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('季', 'jì', '子', 8, '⿱禾子', 'mùa (季节)', 'Mùa lúa (禾) nuôi lớn trẻ thơ (子) theo bốn mùa trong năm.', '["李","秀","节"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('节', 'jié', '艹', 5, '⿱艹卩', 'tiết, mùa, lễ (季节)', 'Cỏ (艹) mọc từng đốt tre (卩) chia rõ từng mùa.', '["草","花","卫"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('春', 'chūn', '日', 9, '⿱𡗗日', 'mùa xuân (春天)', 'Cỏ cây đâm chồi nảy lộc dưới ánh nắng mặt trời (日).', '["看","泰","夏"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('夏', 'xià', '夂', 10, '⿱一自夂', 'mùa hè (夏天)', 'Mặt trời gay gắt khiến người đi chậm lại nghỉ mát.', '["冬","复","春"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('秋', 'qiū', '禾', 9, '⿰禾火', 'mùa thu (秋天)', 'Cây lúa chín vàng rực (禾) như màu ngọn lửa (火) vào mùa thu.', '["愁","和","冬"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('冬', 'dōng', '夂', 5, '⿱夂冫', 'mùa đông (冬天)', 'Hai giọt băng lạnh (冫) rơi vào cuối năm — mùa đông.', '["夏","终","寒"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('刮', 'guā', '刂', 8, '⿰舌刂', 'thổi (gió), cạo (刮风)', 'Gió thổi mạnh như lưỡi dao (刂) lướt qua mặt.', '["乱","活","话"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('风', 'fēng', '风', 4, '风', 'gió (刮风)', 'Cánh buồm căng gió thổi bay trong không trung.', '["凤","气","飞"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('阴', 'yīn', '阝', 6, '⿰阝月', 'âm u, nhiều mây (阴天)', 'Bên sườn đồi (阝) khuất sau ánh trăng (月) — trời âm u.', '["阳","明","晴"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('晴', 'qíng', '日', 12, '⿰日青', 'nắng ráo, quang đãng (晴天)', 'Mặt trời (日) tỏa sáng trên nền trời xanh (青) — trời nắng đẹp.', '["请","清","情"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('最', 'zuì', '日', 12, '⿱日取', 'nhất, hơn hết (最好)', 'Gom hết ánh sáng (日) và lấy (取) phần đỉnh cao nhất.', '["取","聚","更"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('因', 'yīn', '囗', 6, '⿴囗大', 'nguyên nhân, vì (因为)', 'Khung vuông (囗) bao bọc gốc rễ lớn (大) — nguyên nhân.', '["园","回","困"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('为', 'wèi', '丶', 4, '为', 'vì, để (因为)', 'Giọt mồ hôi rơi vì mục tiêu nào đó.', '["办","力","方"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('所', 'suǒ', '户', 8, '⿰户斤', 'nơi chốn / nên (所以)', 'Cái rìu (斤) đặt bên cánh cửa (户) tạo thành kết quả 所.', '["房","听","折"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),
    ('以', 'yǐ', '人', 4, '以', 'bằng, lấy, cho nên (所以)', 'Hai nét nối nhau dẫn đến kết quả 所以 (cho nên).', '["似","已","认"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1)),

    -- Lesson 2
    ('运', 'yùn', '辶', 7, '⿺辶云', 'vận động, di chuyển (运动)', 'Đám mây (云) di chuyển trên con đường (辶) — vận động.', '["远","动","云"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('动', 'dòng', '力', 6, '⿰云力', 'động đậy, hoạt động (运动)', 'Dùng sức lực (力) đẩy đám mây (云) chuyển động.', '["运","助","办"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('跑', 'pǎo', '足', 12, '⿰⻊包', 'chạy bộ (跑步)', 'Dùng đôi chân (足) bọc gió chạy nhanh (跑步).', '["踢","路","跳"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('步', 'bù', '止', 7, '步', 'bước chân (跑步, 散步)', 'Hai dấu chân bước nối tiếp nhau trên đường.', '["止","少","走"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('泳', 'yǒng', '氵', 8, '⿰氵永', 'bơi lội (游泳)', 'Bơi bền bỉ (永) dưới làn nước (氵).', '["游","水","永"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('踢', 'tī', '足', 15, '⿰⻊易', 'đá (bóng) (踢足球)', 'Dùng bàn chân (足) đá quả bóng bay đi dễ dàng (易).', '["跑","跳","场"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('足', 'zú', '足', 7, '足', 'chân / đủ (足球)', 'Hình bàn chân đứng vững trên mặt đất.', '["走","是","跑"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('球', 'qiú', '王', 11, '⿰王求', 'quả bóng, cầu (足球, 篮球)', 'Viên ngọc (王) tròn xoe như quả bóng.', '["找","救","篮"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('打', 'dǎ', '扌', 5, '⿰扌丁', 'đánh, chơi bóng (打篮球)', 'Bàn tay (扌) cầm vợt/đánh quả bóng.', '["找","把","订"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('篮', 'lán', '竹', 16, '⿱竹监', 'cái rổ / bóng rổ (打篮球)', 'Cái rổ đan bằng tre (竹) treo cao.', '["蓝","绿","菜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('身', 'shēn', '身', 7, '身', 'thân thể (身体)', 'Hình dáng cơ thể người đứng nghiêng.', '["体","射","谢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('体', 'tǐ', '亻', 7, '⿰亻本', 'cơ thể, thể chất (身体)', 'Người (亻) có gốc rễ (本) vững chắc là thân thể khỏe.', '["休","本","保"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('健', 'jiàn', '亻', 10, '⿰亻建', 'khỏe mạnh (健康)', 'Con người (亻) xây dựng (建) thể lực cường tráng.', '["建","康","键"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('康', 'kāng', '广', 11, '⿸广隶', 'bình an, khỏe (健康)', 'Dưới mái nhà (广) thảnh thơi, khỏe mạnh.', '["健","唐","床"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('生', 'shēng', '生', 5, '生', 'sinh ra / tức giận (生气)', 'Mầm cây mọc thẳng từ mặt đất.', '["牛","午","星"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('气', 'qì', '气', 4, '气', 'khí, hơi / giận (生气)', 'Làn hơi bốc lên nhẹ nhàng; 生气 là bốc hỏa tức giận.', '["风","飞","汽"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('累', 'lèi', '糸', 11, '⿱田糸', 'mệt mỏi', 'Làm việc ngoài ruộng đồng (田) đến thắt sợi tơ (糸) — mệt nhọc.', '["细","紧","系"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('每', 'měi', '毋', 7, '每', 'mỗi, từng (每天)', 'Người mẹ (母) ngày nào cũng chăm con — đều đặn mỗi ngày.', '["母","海","敏"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('已', 'yǐ', '己', 3, '已', 'đã (已经)', 'Nét mở nửa chừng biểu thị việc đã xảy ra.', '["己","以","巴"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('经', 'jīng', '纟', 8, '⿰纟巠', 'trải qua / đã (已经, 经常)', 'Sợi tơ (纟) dệt qua khung cửi — trải qua.', '["轻","经","红"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('刚', 'gāng', '刂', 6, '⿰冈刂', 'vừa mới (刚才)', 'Lưỡi dao sắc (刂) vừa cắt tức thì.', '["钢","网","才"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),
    ('才', 'cái', '扌', 3, '才', 'mới, vừa mới (刚才)', 'Ba nét gọn gàng chỉ mầm non vừa nhú.', '["寸","木","牙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2)),

    -- Lesson 3
    ('共', 'gòng', '八', 6, '共', 'chung, công cộng (公共汽车)', 'Hai bàn tay cùng nâng đỡ việc chung.', '["其","兵","公"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('汽', 'qì', '氵', 7, '⿰氵气', 'hơi nước / ô tô (汽车)', 'Nước (氵) hóa hơi (气) chạy động cơ xe hơi.', '["气","吃","洗"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('地', 'dì', '土', 6, '⿰土也', 'đất (地铁)', 'Mặt đất (土) trải dài mênh mông.', '["她","他","池"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('铁', 'tiě', '钅', 10, '⿰钅失', 'sắt thép / tàu điện ngầm (地铁)', 'Kim loại (钅) cứng chắc làm đường ray tàu.', '["钱","错","银"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('自', 'zì', '自', 6, '自', 'tự mình (自行车)', 'Hình chiếc mũi chỉ chính bản thân mình.', '["白","百","目"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('行', 'xíng', '行', 6, '行', 'đi lại, được (自行车)', 'Ngã tư đường phố cho người đi lại.', '["街","往","得"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('骑', 'qí', '马', 11, '⿰马奇', 'cưỡi, đi (xe đạp/ngựa)', 'Ngồi lên lưng ngựa (马) hoặc yên xe đạp.', '["椅","奇","驾"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('离', 'lí', '禸', 10, '⿱亠凶禸', 'cách, rời xa', 'Khoảng cách chia tách hai nơi.', '["近","远","虽"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('远', 'yuǎn', '辶', 7, '⿺辶元', 'xa xôi', 'Bước đi (辶) mãi về phía chân trời nguyên khởi (元) — rất xa.', '["近","运","玩"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('近', 'jìn', '辶', 7, '⿺辶斤', 'gần gũi', 'Bước đi (辶) vài bước là chạm tới rìu (斤) — rất gần.', '["远","听","新"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('往', 'wǎng', '彳', 8, '⿰彳主', 'hướng về, đi về phía', 'Bước chân (彳) tiến thẳng về phía chủ đích (主).', '["住","行","得"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('左', 'zuǒ', '工', 5, '左', 'bên trái (左边)', 'Bàn tay trái cầm thước thợ (工).', '["右","在","有"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('右', 'yòu', '口', 5, '右', 'bên phải (右边)', 'Bàn tay phải đưa đồ ăn lên miệng (口).', '["左","石","后"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('旁', 'páng', '方', 10, '旁', 'bên cạnh (旁边)', 'Đứng tựa bên cạnh (旁边).', '["房","放","常"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),
    ('直', 'zhí', '目', 8, '直', 'thẳng, liên tục (一直)', 'Mười (十) đôi mắt (目) nhìn thẳng một mạch không lệch.', '["真","具","值"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3)),

    -- Lesson 4
    ('比', 'bǐ', '比', 4, '比', 'so với, so sánh', 'Hai người đứng cạnh nhau để so sánh cao thấp.', '["北","化","此"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('更', 'gèng', '曰', 7, '更', 'càng, hơn nữa', 'Vượt qua mức cũ để tiến xa hơn nữa.', '["便","硬","最"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('样', 'yàng', '木', 10, '⿰木羊', 'dáng vẻ, giống nhau (一样)', 'Mẫu gỗ (木) đẽo cùng một kiểu dáng (一样: giống nhau).', '["洋","美","鲜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('矮', 'ǎi', '矢', 13, '⿰矢委', 'thấp, lùn', 'Mũi tên (矢) đặt dưới người (委) — dáng thấp nhỏ.', '["短","知","高"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('长', 'cháng', '长', 4, '长', 'dài / trưởng thành', 'Mái tóc dài buông xuống thướt tha.', '["张","短","大"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('短', 'duǎn', '矢', 12, '⿰矢豆', 'ngắn', 'Mũi tên (矢) ngắn bằng hạt đậu (豆).', '["矮","知","豆"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('胖', 'pàng', '月', 9, '⿰月半', 'béo, mập', 'Thịt (月) tăng thêm một nửa (半) — béo tròn.', '["瘦","伴","半"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('瘦', 'shòu', '疒', 14, '⿸疒叟', 'gầy, mảnh', 'Ốm (疒) làm người gầy đi trông thấy.', '["病","疼","胖"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('越', 'yuè', '走', 12, '⿺走戋', 'vượt qua / càng (越来越)', 'Chạy (走) vượt qua giới hạn — càng ngày càng tăng.', '["超","起","热"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('变', 'biàn', '又', 8, '⿱亦又', 'biến đổi, thay đổi (变化)', 'Bàn tay (又) làm thay đổi hình dạng.', '["弯","恋","化"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),
    ('化', 'huà', '匕', 4, '⿰亻匕', 'biến hóa (变化)', 'Một người đứng và một người xoay chuyển — biến hóa.', '["花","比","他"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4)),

    -- Lesson 5
    ('过', 'guò', '辶', 6, '⿺辶寸', 'từng / qua (去过, 过去)', 'Bước chân (辶) vượt qua từng tấc (寸) thời gian.', '["这","还","边"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('希', 'xī', '巾', 7, '希望', 'hy vọng (希望)', 'Ánh sáng thưa dần mở ra hy vọng mới.', '["望","布","常"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('望', 'wàng', '月', 11, '望', 'nhìn xa, mong (希望)', 'Ngước nhìn mặt trăng (月) trông mong ước nguyện.', '["忘","忙","希"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('记', 'jì', '讠', 5, '⿰讠己', 'ghi nhớ (记得)', 'Lời nói (讠) ghi khắc cho bản thân (己) nhớ kỹ.', '["认","诉","忘"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('忘', 'wàng', '心', 7, '⿱亡心', 'quên (忘记)', 'Mất đi (亡) khỏi trái tim (心) — quên mất.', '["忙","望","念"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('故', 'gù', '攵', 9, '⿰古攵', 'cũ, chuyện xưa (故事)', 'Chuyện xưa cũ (古) được kể lại nhiều lần.', '["做","胡","放"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('照', 'zhào', '灬', 13, '⿱昭灬', 'chiếu rọi, chụp (照片, 照相)', 'Ánh sáng rực rỡ chiếu lên hình ảnh để chụp lưu lại.', '["热","黑","相"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('片', 'piàn', '片', 4, '片', 'tấm, bức, lát (照片)', 'Một mảnh gỗ mỏng được tách ra — tấm ảnh.', '["版","牌","相"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('相', 'xiàng', '目', 9, '⿰木目', 'tướng mạo, ảnh (照相)', 'Đôi mắt (目) quan sát dáng cây (木) — hình ảnh.', '["想","箱","泪"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),
    ('心', 'xīn', '心', 4, '心', 'trái tim, tấm lòng (开心)', 'Hình quả tim đập nhịp nhàng — 开 tâm là vui vẻ.', '["必","忘","忙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5)),

    -- Lesson 6
    ('准', 'zhǔn', '冫', 10, '⿰冫隹', 'chuẩn bị, chuẩn xác (准备)', 'Băng phẳng (冫) như thước đo chuẩn mực.', '["谁","难","推"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('备', 'bèi', '夂', 8, '⿱夂田', 'chuẩn bị (准备)', 'Sắp xếp chu đáo đồ đạc trước khi lên đường.', '["各","冬","条"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('算', 'suàn', '竹', 14, '⿱竹目廾', 'tính toán, dự định (打算)', 'Bàn tính làm bằng tre (竹) tính kỹ dự định.', '["第","笑","简"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('计', 'jì', '讠', 4, '⿰讠十', 'kế hoạch, tính (计划)', 'Bàn bạc (讠) mười phần (十) rõ ràng để lập kế hoạch.', '["记","讨","让"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('划', 'huà', '刂', 6, '⿰戈刂', 'vạch kế hoạch (计划)', 'Dùng dao (刂) vạch rõ đường lối kế hoạch.', '["找","画","到"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('决', 'jué', '冫', 6, '⿰冫夬', 'quyết tâm, quyết định (决定)', 'Phá băng (冫) tiến bước không chần chừ.', '["快","块","定"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('定', 'dìng', '宀', 8, '⿱宀疋', 'định, nhất định (决定, 一定)', 'Trong mái nhà (宀) ổn định bước chân (疋).', '["完","家","安"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('参', 'cān', '厶', 8, '参', 'tham gia (参加)', 'Ba người cùng góp mặt tham gia.', '["加","多","太"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('加', 'jiā', '力', 5, '⿰力口', 'thêm vào, tham gia (参加, 加油)', 'Thêm sức mạnh (力) và tiếng cổ vũ (口) — cố lên!', '["办","助","另"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('赛', 'sài', '贝', 14, '赛', 'thi đấu (比赛)', 'Đọ tài cùng nhau tranh giải thưởng (贝).', '["寒","感","试"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('考', 'kǎo', '耂', 6, '考', 'kiểm tra, thi (考试)', 'Kiểm tra kỹ năng học tập của trò.', '["老","试","者"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('试', 'shì', '讠', 8, '⿰讠式', 'thử, thi cử (考试, 试)', 'Dùng lời nói (讠) thử kiểm tra trình độ.', '["识","话","试"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('成', 'chéng', '戈', 6, '成', 'thành công, điểm (成绩, 成功)', 'Hoàn thành trọn vẹn mục tiêu đặt ra.', '["城","诚","我"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('绩', 'jì', '纟', 11, '⿰纟责', 'thành tích (成绩)', 'Kết quả tích lũy từng sợi tơ (纟) thành điểm số.', '["积","织","贵"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('复', 'fù', '夂', 9, '复', 'ôn lại, lặp lại (复习)', 'Đi lại nhiều lần để thuộc nằm lòng.', '["夏","后","夜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('练', 'liàn', '纟', 8, '⿰纟东', 'luyện tập (练习)', 'Rèn giũa sợi tơ (纟) thuần thục mỗi ngày.', '["东","冻","陈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('认', 'rèn', '讠', 4, '⿰讠人', 'nhận, nghiêm túc (认真)', 'Lời nói (讠) gắn với con người (人) đáng tin.', '["以","人","让"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('真', 'zhēn', '目', 10, '真', 'thật, nghiêm túc (认真)', 'Đôi mắt (目) nhìn thấu sự thật.', '["直","具","填"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),
    ('油', 'yóu', '氵', 8, '⿰氵由', 'dầu / cố lên (加油)', 'Chất lỏng (氵) tiếp năng lượng — 加油 nghĩa là cố lên!', '["游","邮","抽"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6)),

    -- Lesson 7
    ('感', 'gǎn', '心', 13, '感', 'cảm thấy, cảm lạnh (感冒, 感兴趣)', 'Trái tim (心) cảm nhận sự thay đổi.', '["咸","喊","想"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('冒', 'mào', '冂', 9, '⿱曰目', 'cảm mạo (感冒)', 'Che đầu kín gió nhưng vẫn nhiễm lạnh (感冒).', '["帽","日","目"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('发', 'fā', '又', 5, '发', 'phát ra, lên cơn (发烧)', 'Bắn mũi tên phát ra ngoài — phát sốt (发烧).', '["友","爱","办"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('烧', 'shāo', '火', 10, '⿰火尧', 'đốt nóng, sốt (发烧)', 'Ngọn lửa (火) nung nóng người — bị sốt.', '["热","烤","晓"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('咳', 'ké', '口', 9, '⿰口亥', 'ho (咳嗽)', 'Từ cổ họng miệng (口) phát tiếng ho.', '["孩","该","喝"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('嗽', 'sòu', '口', 14, '⿰口束', 'ho sặc (咳嗽)', 'Miệng (口) ho bật hơi ra ngoài.', '["咳","数","懒"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('头', 'tóu', '大', 5, '头', 'cái đầu (头疼)', 'Người (大) đội hai điểm suy nghĩ trên đầu.', '["太","买","大"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('疼', 'téng', '疒', 10, '⿸疒冬', 'đau nhức (头疼)', 'Ốm (疒) vào mùa đông (冬) làm đầu đau nhức.', '["病","痛","瘦"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('药', 'yào', '艹', 9, '⿱艹约', 'thuốc (吃药)', 'Thảo mộc (艹) bào chế thành thuốc chữa bệnh.', '["约","菜","花"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('顾', 'gù', '页', 10, '⿰厄页', 'chăm sóc, ngoái nhìn (照顾)', 'Quay đầu (页) để mắt chăm sóc người thân.', '["颜","题","烦"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('担', 'dān', '扌', 8, '⿰扌旦', 'gánh vác, lo (担心)', 'Bàn tay (扌) nâng gánh nặng trong lòng.', '["但","怕","胆"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('舒', 'shū', '舌', 12, '⿰舍予', 'thoải mái (舒服)', 'Ở nhà (舍) trao cho nhau sự thư thái.', '["服","好","居"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('应', 'yīng', '广', 7, '应', 'nên, đáng lẽ (应该)', 'Trong lòng có trách nhiệm cần làm (应该).', '["该","因","床"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('该', 'gāi', '讠', 8, '⿰讠亥', 'nên, cần phải (应该)', 'Lời khuyên (讠) nên làm theo.', '["孩","咳","说"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('必', 'bì', '心', 5, '必', 'tất yếu, bắt buộc (必须)', 'Trái tim (心) đặt một đường quyết đoán xuyên qua.', '["心","须","秘"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('须', 'xū', '页', 9, '⿰彡页', 'cần phải (必须)', 'Nét râu (彡) dưới khuôn mặt (页) — điều bắt buộc phải làm.', '["顺","烦","题"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('注', 'zhù', '氵', 8, '⿰氵主', 'chú ý, rót vào (注意)', 'Dòng nước (氵) tập trung chảy vào một điểm chủ yếu (主).', '["住","往","柱"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),
    ('意', 'yì', '心', 13, '⿱音心', 'ý nghĩ, ý muốn (注意, 意思)', 'Âm thanh (音) vang trong trái tim (心) thành ý nghĩ.', '["音","思","忘"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7)),

    -- Lesson 8
    ('阳', 'yáng', '阝', 6, '⿰阝日', 'mặt trời, ánh nắng (阳台)', 'Mặt trời (日) rọi sáng sườn đồi (阝) — ban công đón nắng.', '["阴","明","晒"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('台', 'tái', '口', 5, '⿱厶口', 'bệ, ban công (阳台)', 'Đài cao đón gió nắng.', '["始","治","抬"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('厅', 'tīng', '厂', 4, '厂+丁', 'phòng khách, sảnh (客厅)', 'Không gian rộng mở dưới mái (厂).', '["听","打","订"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('厨', 'chú', '厂', 12, '厨房', 'nhà bếp (厨房)', 'Gian nhà nấu nướng thơm lừng.', '["房","厕","厅"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('卧', 'wò', '臣', 8, '卧', 'nằm nghỉ (卧室)', 'Nằm ngả lưng nghỉ ngơi trong phòng ngủ.', '["睡","床","室"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('室', 'shì', '宀', 9, '⿱宀至', 'căn phòng (卧室, 办公室)', 'Mái nhà (宀) ấm cúng để trở về (至).', '["屋","家","到"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('洗', 'xǐ', '氵', 9, '⿰氵先', 'rửa, giặt (洗手间)', 'Dùng nước (氵) rửa trước (先) khi ăn hoặc vào nhà.', '["先","选","清"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('门', 'mén', '门', 3, '门', 'cái cửa', 'Hình hai cánh cửa đối xứng.', '["问","间","们"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('窗', 'chuāng', '穴', 12, '窗户', 'cửa sổ (窗户)', 'Ô thoáng (穴) mở ra ánh sáng bên ngoài.', '["穿","空","家"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('户', 'hù', '户', 4, '户', 'cánh cửa, hộ (窗户)', 'Một cánh cửa sổ mở gió.', '["房","门","所"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('空', 'kōng', '穴', 8, '⿱穴工', 'không gian, trống, điều hòa (空调)', 'Khoảng trống dưới mái vòm giúp không khí lưu thông.', '["穿","窗","工"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('调', 'tiáo', '讠', 10, '⿰讠周', 'điều chỉnh (空调)', 'Điều tiết hài hòa nhiệt độ trong phòng.', '["词","周","试"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('冰', 'bīng', '冫', 6, '⿰冫水', 'băng giá, lạnh (冰箱)', 'Nước (水) đóng băng thành hai tinh thể lạnh (冫).', '["水","凉","冻"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('箱', 'xiāng', '竹', 15, '⿱竹相', 'cái hộp, tủ (冰箱)', 'Chiếc tủ kín giữ lạnh đồ ăn.', '["想","相","第"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('扫', 'sǎo', '扌', 6, '⿰扌彐', 'quét dọn (打扫)', 'Bàn tay (扌) cầm chổi quét sạch.', '["归","打","把"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('干', 'gān', '干', 3, '干', 'khô ráo, sạch sẽ (干净)', 'Khung phơi đồ gọn gàng.', '["千","于","士"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('净', 'jìng', '冫', 8, '净', 'sạch sẽ (干净)', 'Mát mẻ sạch bong không hạt bụi.', '["争","静","清"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),
    ('乱', 'luàn', '乙', 7, '⿰舌乚', 'lộn xộn, bừa bộn', 'Đống dây rối cuộn bừa bãi không ngăn nắp.', '["刮","活","甜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8)),

    -- Lesson 9
    ('颜', 'yán', '页', 15, '⿰彦页', 'màu sắc, nhan sắc (颜色)', 'Dáng vẻ rực rỡ trên khuôn mặt (页).', '["顾","题","色"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('色', 'sè', '色', 6, '色', 'màu sắc (颜色, 红色)', 'Sắc màu tươi thắm của thiên nhiên.', '["颜","包","吧"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('红', 'hóng', '纟', 6, '⿰纟工', 'màu đỏ (红色)', 'Sợi tơ (纟) nhuộm màu đỏ thắm may mắn.', '["绿","蓝","江"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('蓝', 'lán', '艹', 13, '⿱艹监', 'màu xanh lam (蓝色)', 'Cỏ cây (艹) tạo chất nhuộm xanh dương.', '["篮","绿","草"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('黄', 'huáng', '黄', 11, '黄', 'màu vàng (黄色)', 'Cánh đồng lúa chín vàng ươm dưới nắng.', '["红","绿","广"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('绿', 'lǜ', '纟', 11, '⿰纟录', 'màu xanh lá cây (绿色)', 'Sợi tơ (纟) mang sắc xanh tươi của lá cây.', '["红","蓝","录"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('衬', 'chèn', '衤', 8, '⿰衤寸', 'áo sơ mi (衬衫)', 'Bộ Y (衤 - quần áo) đo từng tấc (寸) ôm vừa vặn.', '["衫","裤","裙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('衫', 'shān', '衤', 8, '⿰衤彡', 'áo sơ mi (衬衫)', 'Bộ Y (衤 - vải vóc) có đường nét thanh lịch (彡).', '["衬","裤","穿"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('裤', 'kù', '衤', 12, '⿰衤库', 'cái quần (裤子)', 'Bộ Y (衤 - quần áo) che rộng (库) đôi chân.', '["衬","衫","鞋"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('鞋', 'xié', '革', 15, '⿰革圭', 'đôi giày', 'Đồ làm bằng da thuộc (革) đi dưới chân.', '["穿","裤","难"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('合', 'hé', '口', 6, '⿱亼口', 'hợp, vừa vặn (合适)', 'Ba cạnh khớp khít với nhau — vừa vặn.', '["给","答","哈"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),
    ('适', 'shì', '辶', 9, '⿺辶舌', 'thích hợp, vừa vặn (合适)', 'Bước chân (辶) nhẹ nhàng thoải mái.', '["话","活","甜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9)),

    -- Lesson 10
    ('务', 'wù', '力', 5, '务', 'phục vụ, nhiệm vụ (服务员)', 'Bỏ sức lực (力) hoàn thành công việc phục vụ.', '["力","条","备"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('员', 'yuán', '口', 7, '⿱口贝', 'nhân viên (服务员)', 'Người làm việc (口) hưởng lương (贝).', '["圆","园","玩"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('单', 'dān', '十', 8, '单', 'tờ danh sách, đơn (菜单)', 'Tờ thực đơn liệt kê từng món đơn lẻ.', '["早","画","卖"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('啤', 'pí', '口', 11, '⿰口卑', 'bia (啤酒)', 'Đồ uống mát qua miệng (口).', '["酒","喝","咖啡"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('酒', 'jiǔ', '氵', 10, '⿰氵酉', 'rượu, bia (啤酒)', 'Nước (氵) ủ trong chum (酉) thành rượu.', '["水","汽","茶"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('咖', 'kā', '口', 8, '⿰口加', 'cà (cà phê) (咖啡)', 'Âm mượn qua miệng (口) + 加.', '["加","啡","喝"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('啡', 'fēi', '口', 11, '⿰口非', 'phê (cà phê) (咖啡)', 'Âm mượn qua miệng (口) + 非.', '["非","咖","排"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('甜', 'tián', '舌', 11, '⿰舌甘', 'ngọt ngào', 'Đầu lưỡi (舌) nếm vị ngọt (甘).', '["活","舌","辣"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('辣', 'là', '辛', 14, '⿰辛束', 'cay nồng', 'Vị cay (辛) xộc lên nóng rát.', '["甜","酸","咸"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('咸', 'xián', '口', 9, '咸', 'mặn', 'Vị muối mặn trên đầu lưỡi (口).', '["感","减","喊"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('酸', 'suān', '酉', 14, '⿰酉夋', 'chua', 'Rượu (酉) lên men lâu tạo vị chua.', '["酒","辣","甜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('饱', 'bǎo', '饣', 8, '⿰饣包', 'no bụng', 'Ăn (饣) no căng chiếc bánh bao (包).', '["饿","饭","饺"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),
    ('饿', 'è', '饣', 10, '⿰饣我', 'đói bụng', 'Cái bụng của tôi (我) đang cần đồ ăn (饣).', '["饱","饭","饮"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10)),

    -- Lesson 11
    ('老', 'lǎo', '耂', 6, '老', 'lão, sếp, thầy (老板)', 'Người có kinh nghiệm dày dặn (老板: ông chủ).', '["考","师","者"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('板', 'bǎn', '木', 8, '⿰木反', 'tấm ván / ông chủ (老板)', 'Tấm gỗ (木) phẳng chắc — 老板 là ông chủ công ty.', '["饭","版","反"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('理', 'lǐ', '王', 11, '⿰王里', 'quản lý, lý do (经理)', 'Mài giũa ngọc (王) theo quy luật (里) — quản lý.', '["里","经","埋"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('办', 'bàn', '力', 4, '办', 'làm, xử lý (办公室)', 'Dùng sức (力) giải quyết hai bên công việc.', '["为","力","边"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('议', 'yì', '讠', 5, '⿰讠义', 'bàn bạc, họp (会议)', 'Dùng lời nói (讠) bàn việc chính nghĩa (义).', '["认","让","设"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('邮', 'yóu', '阝', 7, '⿰由阝', 'bưu điện, thư (邮件)', 'Thư từ gửi qua đường bưu chính (邮).', '["油","件","抽"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('印', 'yìn', '卩', 5, '印', 'in ấn, dấu ấn (打印)', 'Đóng con dấu in nét mực xuống giấy.', '["迎","即","却"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('帮', 'bāng', '巾', 9, '帮', 'giúp đỡ (帮忙, 帮助)', 'Xắn tay áo giúp đỡ bạn bè công việc.', '["忙","助","常"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('助', 'zhù', '力', 7, '⿰且力', 'trợ giúp (帮助)', 'Góp thêm sức lực (力) hỗ trợ người khác.', '["动","加","帮"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('辛', 'xīn', '辛', 7, '辛', 'vất vả, cay đắng (辛苦)', 'Công việc vất vả cần kiên trì.', '["幸","苦","亲"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('苦', 'kǔ', '艹', 8, '⿱艹古', 'đắng, cực nhọc (辛苦)', 'Vị thảo mộc (艹) lâu năm (古) vừa đắng vừa vất vả.', '["辛","若","古"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('容', 'róng', '宀', 10, '容', 'dung chứa, dễ dàng (容易)', 'Mái nhà (宀) rộng mở chứa đựng dễ dàng.', '["客","安","易"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),
    ('易', 'yì', '日', 8, '⿱日勿', 'dễ dàng (容易)', 'Mặt trời (日) ló dạng mọi thứ trở nên dễ thấy.', '["踢","场","容"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11)),

    -- Lesson 12
    ('兴', 'xìng', '八', 6, '兴', 'hứng thú, vui (兴趣, 感兴趣)', 'Nhấc cao lên trong niềm hân hoan phấn khởi.', '["举","头","高"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('趣', 'qù', '走', 15, '⿺走取', 'thú vị (兴趣)', 'Chạy (走) đến đón lấy (取) điều thú vị.', '["超","越","起"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('音', 'yīn', '音', 9, '⿱立日', 'âm thanh, nhạc (音乐)', 'Tiếng vang lên từ lời nói (音).', '["意","竞","乐"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('乐', 'yuè', '丿', 5, '乐', 'âm nhạc / vui vẻ (音乐, 快乐)', 'Đàn dây vang lên giai điệu vui tươi.', '["东","车","音乐"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('跳', 'tiào', '足', 13, '⿰⻊兆', 'nhảy (跳舞)', 'Đôi chân (足) nhún nhảy theo nhịp.', '["跑","踢","舞"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('舞', 'wǔ', '夕', 14, '舞', 'múa, khiêu vũ (跳舞)', 'Dáng người dang tay uyển chuyển nhảy múa.', '["跳","无","年"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('画', 'huà', '田', 8, '画', 'vẽ, bức tranh (画画)', 'Đóng khung nét vẽ mảnh ruộng (田) trên giấy.', '["划","话","图"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('法', 'fǎ', '氵', 8, '⿰氵去', 'phương pháp, phép (书法)', 'Nước (氵) chảy đi (去) theo quy tắc tự nhiên.', '["去","书","活"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('聊', 'liáo', '耳', 11, '⿰耳卯', 'trò chuyện, tán gẫu (聊天)', 'Đôi tai (耳) lắng nghe nhau trò chuyện.', '["听","联","天"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('散', 'sàn', '攵', 12, '散', 'tản, đi dạo (散步)', 'Tản bộ thong thả thư giãn tinh thần.', '["步","放","敢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('爬', 'pá', '爪', 8, '⿺爪巴', 'leo trèo (爬山)', 'Dùng tay chân (爪) bám vách đá leo núi.', '["抓","吧","山"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('山', 'shān', '山', 3, '山', 'ngọn núi (爬山)', 'Hình ba đỉnh núi nhấp nhô giữa trời.', '["出","岁","仙"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('钓', 'diào', '钅', 8, '⿰钅勺', 'câu cá (钓鱼)', 'Móc câu kim loại (钅) buông xuống mặt nước.', '["鱼","约","匀"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),
    ('鱼', 'yú', '鱼', 8, '鱼', 'con cá (钓鱼)', 'Hình con cá có đầu, thân vảy và đuôi.', '["钓","鲁","鲜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12)),

    -- Lesson 13
    ('告', 'gào', '口', 7, '告', 'báo, bảo cho biết (告诉)', 'Mở miệng (口) thông báo rõ ràng.', '["诉","造","苦"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('诉', 'sù', '讠', 7, '⿰讠斥', 'kể, nói lại (告诉)', 'Lời nói (讠) trình bày rành mạch cho người nghe.', '["告","听","近"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('答', 'dá', '竹', 12, '⿱竹合', 'trả lời, đáp (回答)', 'Đáp lời khớp ý (合).', '["合","给","签"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('解', 'jiě', '角', 13, '解', 'giải thích (解释)', 'Gỡ nút thắt cho người khác dễ hiểu.', '["释","角","触"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('释', 'shì', '釆', 12, '解释', 'giải nghĩa, giải thích (解释)', 'Phân tích sáng tỏ ý nghĩa từng phần.', '["解","译","择"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('介', 'jiè', '人', 4, '介', 'giới thiệu (介绍)', 'Đứng giữa làm cầu nối giới thiệu đôi bên.', '["人","个","绍"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('绍', 'shào', '纟', 8, '⿰纟召', 'nối tiếp, giới thiệu (介绍)', 'Sợi tơ (纟) kết nối mời (召) gọi làm quen.', '["介","招","照"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('邀', 'yāo', '辶', 16, '邀', 'mời mọc (邀请)', 'Đón mời (邀请) khách quý đến dự.', '["请","迎","激"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('拒', 'jù', '扌', 7, '⿰扌巨', 'từ chối (拒绝)', 'Đưa tay (扌) ngăn chặn lớn (巨) — từ chối.', '["绝","距","柜"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('绝', 'jué', '纟', 9, '⿰纟色', 'cắt đứt, từ chối (拒绝)', 'Cắt đứt sợi tơ (纟) dứt khoát.', '["色","拒","决"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('建', 'jiàn', '廴', 8, '建', 'đề nghị, xây dựng (建议)', 'Vạch ra hướng đi mới — 建议 (gợi ý, đề xuất).', '["健","议","律"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('思', 'sī', '心', 9, '⿱田心', 'suy nghĩ, ý nghĩa (意思)', 'Đầu óc suy tư kết hợp với trái tim (心).', '["意","想","恩"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('清', 'qīng', '氵', 11, '⿰氵青', 'trong sạch, rõ ràng (清楚)', 'Dòng nước (氵) trong xanh (青) nhìn thấy đáy — rõ ràng.', '["请","晴","情"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('楚', 'chǔ', '木', 13, '⿱林疋', 'rõ ràng (清楚)', 'Bố cục rành mạch sáng sủa (清楚).', '["清","梦","林"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),
    ('声', 'shēng', '士', 7, '声', 'âm thanh, tiếng (声音)', 'Âm vang ngân lên rõ nét (声音).', '["音","听","生"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13)),

    -- Lesson 14
    ('次', 'cì', '欠', 6, '⿰冫欠', 'lần, thứ tự', 'Đếm từng lượt liên tiếp nhau.', '["遍","吹","欢"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('遍', 'biàn', '辶', 12, '⿺辶扁', 'lượt (đọc/nghe từ đầu đến cuối)', 'Đi hết cả vòng (辶) từ đầu tới cuối — đọc một lượt.', '["篇","次","边"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('马', 'mǎ', '马', 3, '马', 'con ngựa / ngay lập tức (马上)', 'Hình con ngựa đang phi nước đại — 马上 là lập tức.', '["吗","妈","鸟"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('立', 'lì', '立', 5, '立', 'đứng thẳng / ngay tức khắc (立刻)', 'Người đứng vững trên mặt đất.', '["位","音","刻"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('刻', 'kè', '刂', 8, '⿰亥刂', 'khắc, lập tức (立刻)', 'Dùng dao (刂) khắc đúng thời khắc hiện tại.', '["该","孩","划"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('突', 'tū', '穴', 9, '⿱穴犬', 'bất ngờ, đột nhiên (突然)', 'Chú chó (犬) bất thình lình lao ra khỏi hang (穴).', '["然","空","穿"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('然', 'rán', '灬', 12, '然', 'như vậy / đột nhiên (突然, 虽然)', 'Ánh lửa (灬) bừng sáng bất ngờ.', '["突","虽","照"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('常', 'cháng', '巾', 11, '常', 'thường xuyên (经常)', 'Việc xảy ra đều đặn như cơm bữa.', '["尝","堂","长"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('总', 'zǒng', '心', 9, '总', 'luôn luôn, tổng (总是)', 'Gom chung mọi lúc vào một lòng (心).', '["想","忘","忽"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('终', 'zhōng', '纟', 8, '⿰纟冬', 'cuối cùng (终于)', 'Buộc nút sợi tơ (纟) kết thúc mùa đông (冬) — cuối cùng.', '["冬","经","于"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('于', 'yú', '二', 3, '于', 'ở, đối với / cuối cùng (终于)', 'Mũi tên vươn tới đích cuối cùng.', '["干","千","终"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('或', 'huò', '戈', 8, '或', 'hoặc là (或者)', 'Hai khả năng lựa chọn song song.', '["者","国","咸"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),
    ('者', 'zhě', '耂', 8, '者', 'người, hoặc (或者)', 'Chỉ đối tượng hoặc lựa chọn trần thuật.', '["老","考","都"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14)),

    -- Lesson 15
    ('虽', 'suī', '虫', 9, '虽', 'tuy rằng (虽然)', 'Dù gặp trở ngại vẫn tiếp tục vế sau.', '["然","离","但"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('但', 'dàn', '亻', 7, '⿰亻旦', 'nhưng mà (但是)', 'Con người (亻) xoay chuyển ý nghĩa lúc bình minh (旦).', '["担","低","位"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('如', 'rú', '女', 6, '⿰女口', 'nếu như (如果)', 'Lời nói dịu dàng đặt giả thiết nếu như.', '["好","姐","果"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('仅', 'jǐn', '亻', 4, '⿰亻又', 'chỉ, không chỉ (不仅)', 'Chỉ có một người (亻) giơ tay (又).', '["汉","叹","以"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('而', 'ér', '而', 6, '而', 'mà, hơn nữa (而且)', 'Cầu nối mạch lạc nối thêm ý mới.', '["面","需","且"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('且', 'qiě', '丨', 5, '且', 'vả lại, hơn nữa (而且)', 'Xếp chồng các tầng ý nghĩa tăng tiến lên cao.', '["目","宜","助"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('功', 'gōng', '力', 5, '⿰工力', 'công lao, thành công (成功)', 'Kết hợp khéo léo (工) và sức lực (力) tạo thành công.', '["红","巧","力"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('努', 'nǔ', '力', 7, '⿱奴力', 'nỗ lực, gắng sức (努力)', 'Dốc toàn bộ sức lực (力) cố gắng vươn lên.', '["力","怒","男"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('梦', 'mèng', '夕', 11, '⿱林夕', 'giấc mơ, ước mơ (梦想)', 'Buổi tối (夕) dưới rừng cây (林) ấp ủ ước mơ đẹp.', '["楚","想","林"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15)),
    ('未', 'wèi', '木', 5, '未', 'chưa tới, tương lai (未来)', 'Cành cây non vươn lên tương lai phía trước.', '["末","来","味"]'::jsonb, (SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15))
ON CONFLICT (char_value) DO NOTHING;

-- Insert 180 Core HSK 2 Vocabularies (12 per lesson across Lessons 1-15)
INSERT INTO vocabularies (lesson_id, simplified, pinyin, part_of_speech, meaning_vi, example_sentence_zh, example_sentence_pinyin, example_sentence_vi, order_index)
VALUES
    -- Lesson 1 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '旅游', 'lǚyóu', 'Động từ', 'du lịch', '今年秋天我打算去中国旅游。', 'Jīnnián qiūtiān wǒ dǎsuàn qù Zhōngguó lǚyóu.', 'Mùa thu năm nay tôi định đi Trung Quốc du lịch.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '季节', 'jìjié', 'Danh từ', 'mùa', '北京有四个季节：春、夏、秋、冬。', 'Běijīng yǒu sì gè jìjié: chūn, xià, qiū, dōng.', 'Bắc Kinh có bốn mùa: xuân, hạ, thu, đông.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '春天', 'chūntiān', 'Danh từ', 'mùa xuân', '春天的时候天气很暖和，花也开了。', 'Chūntiān de shíhou tiānqì hěn nuǎnhuo, huā yě kāi le.', 'Vào mùa xuân thời tiết rất ấm áp, hoa cũng nở rồi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '夏天', 'xiàtiān', 'Danh từ', 'mùa hè', '夏天太热了，我最喜欢去游泳。', 'Xiàtiān tài rè le, wǒ zuì xǐhuan qù yóuyǒng.', 'Mùa hè nóng quá, tôi thích nhất là đi bơi.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '秋天', 'qiūtiān', 'Danh từ', 'mùa thu', '秋天不冷也不热，最适合旅游。', 'Qiūtiān bù lěng yě bú rè, zuì shìhé lǚyóu.', 'Mùa thu không lạnh cũng không nóng, thích hợp đi du lịch nhất.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '冬天', 'dōngtiān', 'Danh từ', 'mùa đông', '北京的冬天常常下雪。', 'Běijīng de dōngtiān chángcháng xià xuě.', 'Mùa đông ở Bắc Kinh thường có tuyết rơi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '刮风', 'guā fēng', 'Động từ', 'thổi gió, có gió', '外边正在刮风，我们别出去了。', 'Wàibian zhèngzài guā fēng, wǒmen bié chūqù le.', 'Bên ngoài đang có gió thổi, chúng ta đừng ra ngoài nữa.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '阴天', 'yīntiān', 'Danh từ', 'trời râm, nhiều mây', '今天是阴天，有点儿凉快。', 'Jīntiān shì yīntiān, yǒudiǎnr liángkuai.', 'Hôm nay trời râm, hơi mát mẻ.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '晴天', 'qíngtiān', 'Danh từ', 'trời nắng đẹp', '明天是晴天，我们去公园照相吧。', 'Míngtiān shì qíngtiān, wǒmen qù gōngyuán zhàoxiàng ba.', 'Ngày mai trời nắng đẹp, chúng ta đi công viên chụp ảnh nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '最好', 'zuìhǎo', 'Phó từ', 'tốt nhất là', '外边风很大，你最好多穿一件衣服。', 'Wàibian fēng hěn dà, nǐ zuìhǎo duō chuān yí jiàn yīfu.', 'Bên ngoài gió lớn lắm, tốt nhất bạn mặc thêm một chiếc áo.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '因为', 'yīnwèi', 'Liên từ', 'bởi vì', '因为今天下雨，所以我没去学校。', 'Yīnwèi jīntiān xià yǔ, suǒyǐ wǒ méi qù xuéxiào.', 'Bởi vì hôm nay trời mưa nên tôi không đi học.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1), '所以', 'suǒyǐ', 'Liên từ', 'cho nên, vì vậy', '这里风景很美，所以很多游客来旅游。', 'Zhèlǐ fēngjǐng hěn měi, suǒyǐ hěn duō yóukè lái lǚyóu.', 'Phong cảnh ở đây rất đẹp nên có rất nhiều du khách tới tham quan.', 12),

    -- Lesson 2 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '运动', 'yùndòng', 'Động từ / Danh từ', 'vận động, thể thao', '你每天都做什么运动？', 'Nǐ měitiān dōu zuò shénme yùndòng?', 'Mỗi ngày bạn đều tập môn thể thao gì?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '跑步', 'pǎobù', 'Động từ', 'chạy bộ', '爸爸每天早上都在公园跑步。', 'Bàba měitiān zǎoshang dōu zài gōngyuán pǎobù.', 'Bố mỗi sáng đều chạy bộ ở công viên.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '游泳', 'yóuyǒng', 'Động từ', 'bơi lội', '周末我常常和哥哥一起去游泳。', 'Zhōumò wǒ chángcháng hé gēge yìqǐ qù yóuyǒng.', 'Cuối tuần tôi thường cùng anh trai đi bơi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '踢足球', 'tī zúqiú', 'Động từ', 'đá bóng', '男生们下午喜欢去操场踢足球。', 'Nánshēngmen xiàwǔ xǐhuan qù cāochǎng tī zúqiú.', 'Các bạn nam buổi chiều thích ra sân đá bóng.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '打篮球', 'dǎ lánqiú', 'Động từ', 'chơi bóng rổ', '他打篮球打得非常好。', 'Tā dǎ lánqiú dǎ de fēicháng hǎo.', 'Cậu ấy chơi bóng rổ rất giỏi.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '身体', 'shēntǐ', 'Danh từ', 'cơ thể, sức khỏe', '爷爷今年八十岁了，身体还很棒。', 'Yéye jīnnián bāshí suì le, shēntǐ hái hěn bàng.', 'Ông nội năm nay 80 tuổi rồi mà sức khỏe vẫn rất tốt.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '健康', 'jiànkāng', 'Tính từ', 'khỏe mạnh', '多吃水果和蔬菜对身体很健康。', 'Duō chī shuǐguǒ hé shūcài duì shēntǐ hěn jiànkāng.', 'Ăn nhiều hoa quả và rau xanh rất tốt cho sức khỏe.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '生气', 'shēngqì', 'Động từ', 'tức giận', '别生气了，是我不好，以后我会注意。', 'Bié shēngqì le, shì wǒ bù hǎo, yǐhòu wǒ huì zhùyì.', 'Đừng giận nữa mà, là lỗi của tôi, sau này tôi sẽ chú ý.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '累', 'lèi', 'Tính từ', 'mệt mỏi', '跑完三千米，我觉得有点儿累了。', 'Pǎowán sānqiān mǐ, wǒ juéde yǒudiǎnr lèi le.', 'Chạy xong ba nghìn mét, tôi cảm thấy hơi mệt rồi.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '每', 'měi', 'Đại từ', 'mỗi, từng', '我每天晚上都听三十分钟中文。', 'Wǒ měi tiān wǎnshang dōu tīng sānshí fēnzhōng Zhōngwén.', 'Mỗi tối tôi đều nghe tiếng Trung ba mươi phút.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '已经', 'yǐjīng', 'Phó từ', 'đã rồi', '早上八点了，弟弟已经去上学了。', 'Zǎoshang bā diǎn le, dìdi yǐjīng qù shàngxué le.', 'Đã 8 giờ sáng rồi, em trai đã đi học rồi.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2), '刚才', 'gāngcái', 'Danh từ', 'vừa nãy, lúc nãy', '刚才老师来找过你，你不在教室。', 'Gāngcái lǎoshī lái zhǎoguo nǐ, nǐ bú zài jiàoshì.', 'Vừa nãy thầy giáo có đến tìm bạn, bạn không có ở lớp.', 12),

    -- Lesson 3 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '公共汽车', 'gōnggòng qìchē', 'Danh từ', 'xe buýt công cộng', '我每天坐公共汽车去公司上班。', 'Wǒ měitiān zuò gōnggòng qìchē qù gōngsī shàngbān.', 'Hằng ngày tôi đi xe buýt tới công ty làm việc.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '地铁', 'dìtiě', 'Danh từ', 'tàu điện ngầm', '坐地铁去火车站最快，只要二十分钟。', 'Zuò dìtiě qù huǒchēzhàn zuì kuài, zhǐyào èrshí fēnzhōng.', 'Đi tàu điện ngầm ra ga tàu nhanh nhất, chỉ mất 20 phút.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '自行车', 'zìxíngchē', 'Danh từ', 'xe đạp', '我买了一辆蓝色的新自行车。', 'Wǒ mǎi le yí liàng lánsè de xīn zìxíngchē.', 'Tôi đã mua một chiếc xe đạp mới màu xanh lam.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '骑', 'qí', 'Động từ', 'cưỡi, đạp (xe)', '天气好的时候，我喜欢骑自行车上学。', 'Tiānqì hǎo de shíhou, wǒ xǐhuan qí zìxíngchē shàngxué.', 'Khi thời tiết đẹp, tôi thích đạp xe đi học.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '离', 'lí', 'Giới từ', 'cách (khoảng cách)', '我家离超市不太远，走路十分钟就到。', 'Wǒ jiā lí chāoshì bú tài yuǎn, zǒulù shí fēnzhōng jiù dào.', 'Nhà tôi cách siêu thị không xa lắm, đi bộ 10 phút là tới.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '远', 'yuǎn', 'Tính từ', 'xa', '机场离市中心比较远，我们坐出租车吧。', 'Jīchǎng lí shìzhōngxīn bǐjiào yuǎn, wǒmen zuò chūzūchē ba.', 'Sân bay cách trung tâm khá xa, chúng ta đi taxi nhé.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '近', 'jìn', 'Tính từ', 'gần', '地铁站离学校很近，就在马路对面。', 'Dìtiězhàn lí xuéxiào hěn jìn, jiù zài mǎlù duìmiàn.', 'Trạm tàu điện cách trường rất gần, ngay phía đối diện đường.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '往', 'wǎng', 'Giới từ', 'hướng về, về phía', '往前走五百米，医院就在你的右边。', 'Wǎng qián zǒu wǔbǎi mǐ, yīyuàn jiù zài nǐ de yòubian.', 'Đi thẳng về phía trước 500 mét, bệnh viện ở ngay bên phải bạn.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '左边', 'zuǒbiān', 'Danh từ', 'bên trái', '书店在银行的左边，很容易找。', 'Shūdiàn zài yínháng de zuǒbiān, hěn róngyì zhǎo.', 'Hiệu sách ở bên trái ngân hàng, rất dễ tìm.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '右边', 'yòubiān', 'Danh từ', 'bên phải', '图书馆右边有一个小咖啡店。', 'Túshūguǎn yòubiān yǒu yí gè xiǎo kāfēidiàn.', 'Bên phải thư viện có một quán cà phê nhỏ.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '旁边', 'pángbiān', 'Danh từ', 'bên cạnh', '我的房间旁边就是我弟弟的房间。', 'Wǒ de fángjiān pángbiān jiù shì wǒ dìdi de fángjiān.', 'Ngay bên cạnh phòng tôi là phòng em trai tôi.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3), '一直', 'yìzhí', 'Phó từ', 'đi thẳng; suốt, luôn', '顺着这条路一直走，就能看见地铁站。', 'Shùnzhe zhè tiáo lù yìzhí zǒu, jiù néng kànjiàn dìtiězhàn.', 'Cứ đi thẳng theo con đường này sẽ nhìn thấy trạm tàu điện ngầm.', 12),

    -- Lesson 4 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '比', 'bǐ', 'Giới từ', 'so với, hơn', '今天的气温比昨天高多了。', 'Jīntiān de qìwēn bǐ zuótiān gāo duō le.', 'Nhiệt độ hôm nay cao hơn hôm qua nhiều rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '更', 'gèng', 'Phó từ', 'càng, hơn nữa', '这条蓝色的裙子比那条更好看。', 'Zhè tiáo lánsè de qúnzi bǐ nà tiáo gèng hǎokàn.', 'Chiếc váy màu xanh này còn đẹp hơn chiếc kia nữa.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '最', 'zuì', 'Phó từ', 'nhất', '在所有水果里，我最喜欢吃西瓜。', 'Zài suǒyǒu shuǐguǒ lǐ, wǒ zuì xǐhuan chī xīguā.', 'Trong tất cả các loại trái cây, tôi thích ăn dưa hấu nhất.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '一样', 'yíyàng', 'Tính từ', 'giống nhau, như nhau', '姐姐和妹妹的衣服颜色不一样。', 'Jiějie hé mèimei de yīfu yánsè bù yíyàng.', 'Màu sắc quần áo của chị gái và em gái không giống nhau.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '高大', 'gāodà', 'Tính từ', 'cao lớn, vạm vỡ', '我哥哥长得很高大，喜欢打篮球。', 'Wǒ gēge zhǎng de hěn gāodà, xǐhuan dǎ lánqiú.', 'Anh trai tôi dáng cao lớn, rất thích chơi bóng rổ.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '矮', 'ǎi', 'Tính từ', 'thấp, lùn', '弟弟比我矮一点儿，今年上小学。', 'Dìdi bǐ wǒ ǎi yìdiǎnr, jīnnián shàng xiǎoxué.', 'Em trai thấp hơn tôi một chút, năm nay học tiểu học.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '长', 'cháng', 'Tính từ', 'dài', '冬天白天短，黑夜长。', 'Dōngtiān báitiān duǎn, hēiyè cháng.', 'Mùa đông ban ngày ngắn, ban đêm dài.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '短', 'duǎn', 'Tính từ', 'ngắn', '这条裤子有点儿短，换一条长一点的吧。', 'Zhè tiáo kùzi yǒudiǎnr duǎn, huàn yì tiáo cháng yìdiǎn de ba.', 'Chiếc quần này hơi ngắn, đổi một chiếc dài hơn chút nhé.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '胖', 'pàng', 'Tính từ', 'béo, mập', '我家的小猫太胖了，应该多运动。', 'Wǒ jiā de xiǎo māo tài pàng le, yīnggāi duō yùndòng.', 'Con mèo nhỏ nhà tôi mập quá rồi, nên vận động nhiều hơn.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '瘦', 'shòu', 'Tính từ', 'gầy', '你最近怎么这么瘦？多吃点饭吧。', 'Nǐ zuìjìn zěnme zhème shòu? Duō chī diǎn fàn ba.', 'Dạo này sao bạn gầy thế? Ăn thêm nhiều cơm vào nhé.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '越来越', 'yuèláiyuè', 'Phó từ', 'càng ngày càng', '练习了一个月以后，他的汉语越来越好。', 'Liànxí le yí gè yuè yǐhòu, tā de Hànyǔ yuèláiyuè hǎo.', 'Sau một tháng luyện tập, tiếng Hán của cậu ấy càng ngày càng tốt.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4), '变化', 'biànhuà', 'Danh từ / Động từ', 'thay đổi, biến đổi', '这几年我们城市的变化非常大。', 'Zhè jǐ nián wǒmen chéngshì de biànhuà fēicháng dà.', 'Mấy năm nay thành phố của chúng tôi thay đổi vô cùng lớn.', 12),

    -- Lesson 5 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '过', 'guo', 'Trợ từ / Động từ', 'từng (trải nghiệm); qua', '你吃过正宗的北京烤鸭吗？', 'Nǐ chīguo zhèngzōng de Běijīng kǎoyā ma?', 'Bạn đã từng ăn vịt quay Bắc Kinh chính hiệu chưa?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '以前', 'yǐqián', 'Danh từ', 'trước đây, trước khi', '来中国以前，我在河内学了一年中文。', 'Lái Zhōngguó yǐqián, wǒ zài Hénèi xué le yì nián Zhōngwén.', 'Trước khi đến Trung Quốc, tôi đã học tiếng Trung một năm ở Hà Nội.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '以后', 'yǐhòu', 'Danh từ', 'sau này, sau khi', '下班以后我常常去健身房跑步。', 'Xiàbān yǐhòu wǒ chángcháng qù jiànshēnfáng pǎobù.', 'Sau khi tan làm tôi thường đến phòng tập chạy bộ.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '过去', 'guòqù', 'Danh từ / Động từ', 'quá khứ, trước kia; đi qua', '过去的事情就别再担心了。', 'Guòqù de shìqing jiù bié zài dānxīn le.', 'Những chuyện đã qua rồi thì đừng lo lắng nữa.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '希望', 'xīwàng', 'Động từ / Danh từ', 'hy vọng, mong muốn', '我希望明年可以考过 HSK 3。', 'Wǒ xīwàng míngnián kěyǐ kǎoguo HSK 3.', 'Tôi hy vọng năm sau có thể thi đỗ HSK 3.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '觉得', 'juéde', 'Động từ', 'cảm thấy, cho rằng', '你觉得今天的汉语考试难不难？', 'Nǐ juéde jīntiān de Hànyǔ kǎoshì nán bu nán?', 'Bạn thấy bài thi tiếng Hán hôm nay có khó không?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '记得', 'jìde', 'Động từ', 'nhớ ra, nhớ', '我还记得第一次见你时的样子。', 'Wǒ hái jìde dì yī cì jiàn nǐ shí de yàngzi.', 'Tôi vẫn còn nhớ dáng vẻ lần đầu tiên gặp bạn.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '忘记', 'wàngjì', 'Động từ', 'quên mất', '出门的时候千万别忘记带手机和钥匙。', 'Chūmén de shíhou qiānwàn bié wàngjì dài shǒujī hé yàoshi.', 'Lúc ra khỏi nhà tuyệt đối đừng quên mang điện thoại và chìa khóa.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '故事', 'gùshi', 'Danh từ', 'câu chuyện', '晚上妈妈总是给小朋友讲好听的故事。', 'Wǎnshang māma zǒngshì gěi xiǎopéngyǒu jiǎng hǎotīng de gùshi.', 'Buổi tối mẹ luôn kể những câu chuyện hay cho các bạn nhỏ nghe.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '照片', 'zhàopiàn', 'Danh từ', 'bức ảnh', '这张全家福照片拍得真好！', 'Zhè zhāng quánjiāfú zhàopiàn pāi de zhēn hǎo!', 'Bức ảnh gia đình này chụp đẹp thật đấy!', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '照相', 'zhàoxiàng', 'Động từ', 'chụp ảnh', '我们一起在湖边照相吧！', 'Wǒmen yìqǐ zài húbiān zhàoxiàng ba!', 'Chúng ta cùng chụp ảnh bên bờ hồ nhé!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5), '开心', 'kāixīn', 'Tính từ', 'vui vẻ, hạnh phúc', '和老朋友一起聊天，我特别开心。', 'Hé lǎo péngyou yìqǐ liáotiān, wǒ tèbié kāixīn.', 'Trò chuyện cùng bạn cũ khiến tôi đặc biệt vui vẻ.', 12),

    -- Lesson 6 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '准备', 'zhǔnbèi', 'Động từ', 'chuẩn bị', '我已经准备好明天的旅行了。', 'Wǒ yǐjīng zhǔnbèi hǎo míngtiān de lǚxíng le.', 'Tôi đã chuẩn bị xong xuôi cho chuyến du lịch ngày mai rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '打算', 'dǎsuàn', 'Động từ / Danh từ', 'dự định, tính toán', '大学毕业以后你打算做什么工作？', 'Dàxué bìyè yǐhòu nǐ dǎsuàn zuò shénme gōngzuò?', 'Sau khi tốt nghiệp đại học bạn dự định làm công việc gì?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '计划', 'jìhuà', 'Danh từ / Động từ', 'kế hoạch, lập kế hoạch', '我们制定了一个每天写二十个汉字的计划。', 'Wǒmen zhìdìng le yí gè měitiān xiě èrshí gè Hànzì de jìhuà.', 'Chúng tôi đã lập một kế hoạch mỗi ngày viết 20 chữ Hán.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '决定', 'juédìng', 'Động từ / Danh từ', 'quyết định', '她决定每天早起三十分钟复习生词。', 'Tā juédìng měitiān zǎoqǐ sānshí fēnzhōng fùxí shēngcí.', 'Cô ấy quyết định mỗi ngày dậy sớm 30 phút để ôn từ mới.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '参加', 'cānjiā', 'Động từ', 'tham gia', '你想参加下个月的中文朗读比赛吗？', 'Nǐ xiǎng cānjiā xià gè yuè de Zhōngwén lǎngdú bǐsài ma?', 'Bạn có muốn tham gia cuộc thi đọc tiếng Trung tháng sau không?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '比赛', 'bǐsài', 'Danh từ / Động từ', 'cuộc thi, thi đấu', '明天的足球比赛一定很精彩。', 'Míngtiān de zúqiú bǐsài yídìng hěn jīngcǎi.', 'Trận đấu bóng đá ngày mai nhất định rất hấp dẫn.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '考试', 'kǎoshì', 'Danh từ / Động từ', 'kỳ thi, thi cử', '下星期五有汉语考试，大家要好好复习。', 'Xià xīngqīwǔ yǒu Hànyǔ kǎoshì, dàjiā yào hǎohao fùxí.', 'Thứ Sáu tuần sau có bài thi tiếng Hán, mọi người phải ôn tập kỹ nhé.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '成绩', 'chéngjì', 'Danh từ', 'thành tích, điểm số', '只要认真练习，你的成绩一定会提高。', 'Zhǐyào rènzhēn liànxí, nǐ de chéngjì yídìng huì tígāo.', 'Chỉ cần luyện tập nghiêm túc, điểm số của bạn chắc chắn sẽ tăng lên.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '复习', 'fùxí', 'Động từ', 'ôn tập', '睡觉前我花十五分钟复习今天学的生词。', 'Shuìjiào qián wǒ huā shíwǔ fēnzhōng fùxí jīntiān xué de shēngcí.', 'Trước khi đi ngủ tôi dành 15 phút ôn lại từ mới đã học hôm nay.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '练习', 'liànxí', 'Động từ / Danh từ', 'luyện tập, bài tập', '汉字要多写多练习才容易记住。', 'Hànzì yào duō xiě duō liànxí cái róngyì jìzhù.', 'Chữ Hán phải viết nhiều luyện nhiều mới dễ nhớ được.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '认真', 'rènzhēn', 'Tính từ', 'nghiêm túc, chăm chỉ', '他上课的时候听得非常认真。', 'Tā shàngkè de shíhou tīng de fēicháng rènzhēn.', 'Lúc lên lớp cậu ấy nghe giảng vô cùng chăm chú.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6), '加油', 'jiāyóu', 'Động từ / Cảm thán', 'cố lên', '快要考试了，我们一起加油吧！', 'Kuài yào kǎoshì le, wǒmen yìqǐ jiāyóu ba!', 'Sắp thi rồi, chúng ta cùng cố lên nhé!', 12),

    -- Lesson 7 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '感冒', 'gǎnmào', 'Động từ / Danh từ', 'bị cảm lạnh', '昨天晚上吹冷风，我今天早上感冒了。', 'Zuótiān wǎnshang chuī lěngfēng, wǒ jīntiān zǎoshang gǎnmào le.', 'Tối qua trúng gió lạnh nên sáng nay tôi bị cảm rồi.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '发烧', 'fāshāo', 'Động từ', 'bị sốt', '孩子发烧到三十九度，快送去医院！', 'Háizi fāshāo dào sānshíjiǔ dù, kuài sòng qù yīyuàn!', 'Em bé sốt lên 39 độ rồi, mau đưa tới bệnh viện!', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '咳嗽', 'késou', 'Động từ', 'ho', '她这几天一直咳嗽，嗓子也不太舒服。', 'Tā zhè jǐ tiān yìzhí késou, sǎngzi yě bú tài shūfu.', 'Mấy hôm nay cô ấy ho suốt, cổ họng cũng không thoải mái lắm.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '头疼', 'tóuténg', 'Động từ / Tính từ', 'đau đầu', '昨晚没睡好，今天早上我有点儿头疼。', 'Zuówǎn méi shuì hǎo, jīntiān zǎoshang wǒ yǒudiǎnr tóuténg.', 'Tối qua ngủ không ngon nên sáng nay tôi hơi đau đầu.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '药', 'yào', 'Danh từ', 'thuốc', '医生给我开了三种药，一天吃三次。', 'Yīshēng gěi wǒ kāi le sān zhǒng yào, yì tiān chī sān cì.', 'Bác sĩ kê cho tôi ba loại thuốc, mỗi ngày uống ba lần.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '吃药', 'chī yào', 'Động từ', 'uống thuốc', '吃完晚饭以后记得按时吃药。', 'Chīwán wǎnfàn yǐhòu jìde ànshí chī yào.', 'Sau khi ăn cơm tối xong nhớ uống thuốc đúng giờ.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '照顾', 'zhàogù', 'Động từ', 'chăm sóc', '爸爸生病的时候，妈妈一直在医院照顾他。', 'Bàba shēngbìng de shíhou, māma yìzhí zài yīyuàn zhàogù tā.', 'Lúc bố bị ốm, mẹ luôn ở bệnh viện chăm sóc ông ấy.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '担心', 'dānxīn', 'Động từ', 'lo lắng', '我很好，爸爸妈妈不用太担心。', 'Wǒ hěn hǎo, bàba māma búyòng tài dānxīn.', 'Con rất ổn, bố mẹ không cần lo lắng quá đâu.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '舒服', 'shūfu', 'Tính từ', 'thoải mái, dễ chịu', '喝完一杯热茶，心里觉得舒服多了。', 'Hēwán yì bēi rè chá, xīnlǐ juéde shūfu duō le.', 'Uống xong một cốc trà nóng, trong người thấy dễ chịu hơn nhiều.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '应该', 'yīnggāi', 'Động từ năng nguyện', 'nên, cần phải', '生病的时候应该多喝水，好好休息。', 'Shēngbìng de shíhou yīnggāi duō hē shuǐ, hǎohao xiūxi.', 'Khi bị ốm nên uống nhiều nước và nghỉ ngơi thật tốt.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '必须', 'bìxū', 'Phó từ', 'bắt buộc, nhất thiết phải', '进医院看病人必须戴口罩，保持安静。', 'Jìn yīyuàn kàn bìngrén bìxū dài kǒuzhào, bǎochí ānjìng.', 'Vào bệnh viện thăm người bệnh bắt buộc phải đeo khẩu trang và giữ yên lặng.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7), '注意', 'zhùyì', 'Động từ', 'chú ý', '天气冷了，大家要注意身体，别感冒。', 'Tiānqì lěng le, dàjiā yào zhùyì shēntǐ, bié gǎnmào.', 'Trời trở lạnh rồi, mọi người chú ý sức khỏe, đừng để bị cảm nhé.', 12),

    -- Lesson 8 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '阳台', 'yángtái', 'Danh từ', 'ban công', '阳台上种着很多漂亮的小花。', 'Yángtái shàng zhòngzhe hěn duō piàoliang de xiǎo huā.', 'Trên ban công trồng rất nhiều hoa nhỏ xinh đẹp.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '客厅', 'kètīng', 'Danh từ', 'phòng khách', '客人在客厅里喝茶、聊天。', 'Kèrén zài kètīng lǐ hē chá, liáotiān.', 'Khách đang uống trà và trò chuyện trong phòng khách.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '厨房', 'chúfáng', 'Danh từ', 'nhà bếp', '妈妈正在厨房里准备午饭呢。', 'Māma zhèngzài chúfáng lǐ zhǔnbèi wǔfàn ne.', 'Mẹ đang ở trong nhà bếp chuẩn bị cơm trưa.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '卧室', 'wòshì', 'Danh từ', 'phòng ngủ', '我的卧室里有一张大床和一个书桌。', 'Wǒ de wòshì lǐ yǒu yì zhāng dà chuáng hé yí gè shūzhuō.', 'Trong phòng ngủ của tôi có một chiếc giường lớn và một bàn học.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '洗手间', 'xǐshǒujiān', 'Danh từ', 'nhà vệ sinh, phòng rửa tay', '请问，餐厅的洗手间在哪里？', 'Qǐngwèn, cāntīng de xǐshǒujiān zài nǎlǐ?', 'Xin hỏi nhà vệ sinh của nhà hàng ở đâu ạ?', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '门', 'mén', 'Danh từ', 'cái cửa', '客人的房门开着，我们进去看看吧。', 'Kèrén de fángmén kāizhe, wǒmen jìnqù kànkan ba.', 'Cửa phòng đang mở kìa, chúng ta vào xem thử đi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '窗户', 'chuānghu', 'Danh từ', 'cửa sổ', '屋里太热了，把窗户打开吧。', 'Wūlǐ tài rè le, bǎ chuānghu dǎkāi ba.', 'Trong nhà nóng quá, mở cửa sổ ra đi.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '空调', 'kōngtiáo', 'Danh từ', 'máy điều hòa', '出门以前别忘了把空调关上。', 'Chūmén yǐqián bié wàng le bǎ kōngtiáo guānshàng.', 'Trước khi ra ngoài đừng quên tắt điều hòa nhé.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '冰箱', 'bīngxiāng', 'Danh từ', 'tủ lạnh', '冰箱里还有两瓶牛奶和一些苹果。', 'Bīngxiāng lǐ hái yǒu liǎng píng niúnǎi hé yìxiē píngguǒ.', 'Trong tủ lạnh vẫn còn hai chai sữa và một ít táo.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '打扫', 'dǎsǎo', 'Động từ', 'quét dọn, dọn dẹp', '星期天全家一起打扫客厅和厨房。', 'Xīngqītiān quánjiā yìqǐ dǎsǎo kètīng hé chúfáng.', 'Chủ nhật cả nhà cùng nhau dọn dẹp phòng khách và nhà bếp.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '干净', 'gānjìng', 'Tính từ', 'sạch sẽ', '姐姐把房间收拾得非常干净。', 'Jiějie bǎ fángjiān shōushi de fēicháng gānjìng.', 'Chị gái thu dọn căn phòng vô cùng sạch sẽ.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8), '乱', 'luàn', 'Tính từ', 'bừa bộn, lộn xộn', '弟弟的书桌上太乱了，快收拾一下！', 'Dìdi de shūzhuō shàng tài luàn le, kuài shōushi yíxià!', 'Bàn học của em trai bừa bộn quá, mau thu dọn lại chút đi!', 12),

    -- Lesson 9 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '颜色', 'yánsè', 'Danh từ', 'màu sắc', '你最喜欢哪种颜色的衣服？', 'Nǐ zuì xǐhuan nǎ zhǒng yánsè de yīfu?', 'Bạn thích nhất quần áo màu gì?', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '红色', 'hóngsè', 'Danh từ', 'màu đỏ', '春节的时候大家都喜欢穿红色的衣服。', 'Chūnjié de shíhou dàjiā dōu xǐhuan chuān hóngsè de yīfu.', 'Vào dịp Tết mọi người đều thích mặc quần áo màu đỏ.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '黑色', 'hēisè', 'Danh từ', 'màu đen', '爸爸那双黑色的皮鞋真好看。', 'Bàba nà shuāng hēisè de píxié zhēn hǎokàn.', 'Đôi giày da màu đen kia của bố đẹp thật đấy.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '白色', 'báisè', 'Danh từ', 'màu trắng', '这件白色的衬衫干干净净，很精神。', 'Zhè jiàn báisè de chènshān gāngānjìngjìng, hěn jīngshen.', 'Chiếc áo sơ mi trắng này sạch sẽ tinh tươm, trông rất lịch lãm.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '蓝色', 'lánsè', 'Danh từ', 'màu xanh dương', '天空是蓝色的，云朵是白色的。', 'Tiānkōng shì lánsè de, yúnduǒ shì báisè de.', 'Bầu trời có màu xanh lam, những đám mây màu trắng.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '黄色', 'huángsè', 'Danh từ', 'màu vàng', '秋天的时候树叶变成黄色的了。', 'Qiūtiān de shíhou shùyè biànchéng huángsè de le.', 'Vào mùa thu lá cây chuyển sang màu vàng rồi.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '绿色', 'lǜsè', 'Danh từ', 'màu xanh lá cây', '春天来了，公园里到处都是绿色的草。', 'Chūntiān lái le, gōngyuán lǐ dàochù dōu shì lǜsè de cǎo.', 'Mùa xuân đến rồi, trong công viên đâu đâu cũng là cỏ xanh.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '衬衫', 'chènshān', 'Danh từ', 'áo sơ mi', '哥哥上班的时候总是穿白色的衬衫。', 'Gēge shàngbān de shíhou zǒngshì chuān báisè de chènshān.', 'Anh trai khi đi làm luôn mặc áo sơ mi trắng.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '裤子', 'kùzi', 'Danh từ', 'cái quần', '这条黑色裤子一百二十元，不贵。', 'Zhè tiáo hēisè kùzi yìbǎi èrshí yuán, bú guì.', 'Chiếc quần màu đen này 120 tệ, không đắt.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '鞋', 'xié', 'Danh từ', 'giày', '跑步的时候应该穿运动鞋。', 'Pǎobù de shíhou yīnggāi chuān yùndòngxié.', 'Khi chạy bộ nên đi giày thể thao.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '试', 'shì', 'Động từ', 'thử (mặc thử/ăn thử)', '我可以试一下这件衬衫吗？', 'Wǒ kěyǐ shì yíxià zhè jiàn chènshān ma?', 'Tôi có thể mặc thử chiếc áo sơ mi này một chút không?', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9), '合适', 'héshì', 'Tính từ', 'vừa vặn, phù hợp', '这双鞋不大也不小，非常合适。', 'Zhè shuāng xié bú dà yě bù xiǎo, fēicháng héshì.', 'Đôi giày này không to cũng không nhỏ, rất vừa vặn.', 12),

    -- Lesson 10 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '请客', 'qǐngkè', 'Động từ', 'mời khách, đãi khách', '今天我生日，我请客，大家随便点菜！', 'Jīntiān wǒ shēngrì, wǒ qǐngkè, dàjiā suíbiàn diǎncài!', 'Hôm nay sinh nhật tôi, tôi mời khách, mọi người cứ gọi món thoải mái!', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '服务员', 'fúwùyuán', 'Danh từ', 'nhân viên phục vụ', '服务员，请给我一杯热茶，谢谢！', 'Fúwùyuán, qǐng gěi wǒ yì bēi rè chá, xièxie!', 'Phục vụ ơi, làm ơn cho tôi một cốc trà nóng, cảm ơn!', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '菜单', 'càidān', 'Danh từ', 'thực đơn (menu)', '我们看看菜单上有什么特色菜。', 'Wǒmen kànkan càidān shàng yǒu shénme tèsè cài.', 'Chúng ta xem trên thực đơn có món đặc sản gì nào.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '点菜', 'diǎncài', 'Động từ', 'gọi món ăn', '人差不多都到了，我们可以点菜了吧。', 'Rén chàbuduō dōu dào le, wǒmen kěyǐ diǎncài le ba.', 'Mọi người gần như đã tới đủ rồi, chúng ta gọi món được rồi nhỉ.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '啤酒', 'píjiǔ', 'Danh từ', 'bia', '朋友聚会的时候喝一点啤酒很热闹。', 'Péngyou jùhuì de shíhou hē yìdiǎn píjiǔ hěn rènào.', 'Lúc tụ tập bạn bè uống một chút bia rất vui vẻ.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '咖啡', 'kāfēi', 'Danh từ', 'cà phê', '你喜欢喝热咖啡还是冰咖啡？', 'Nǐ xǐhuan hē rè kāfēi háishi bīng kāfēi?', 'Bạn thích uống cà phê nóng hay cà phê đá?', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '甜', 'tián', 'Tính từ', 'ngọt', '这个蛋糕一点儿也不甜，很好吃。', 'Zhège dàngāo yìdiǎnr yě bù tián, hěn hǎochī.', 'Chiếc bánh kem này không ngọt gắt chút nào, rất ngon.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '辣', 'là', 'Tính từ', 'cay', '四川菜有点儿辣，但我非常喜欢。', 'Sìchuān cài yǒudiǎnr là, dàn wǒ fēicháng xǐhuan.', 'Món Tứ Xuyên hơi cay một chút, nhưng tôi vô cùng thích.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '咸', 'xián', 'Tính từ', 'mặn', '今天的汤放盐放多了，稍微有点儿咸。', 'Jīntiān de tāng fàng yán fàng duō le, shāowēi yǒudiǎnr xián.', 'Canh hôm nay cho hơi nhiều muối, hơi mặn một chút.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '酸', 'suān', 'Tính từ', 'chua', '这个酸甜鱼做得很正宗，大家多吃点！', 'Zhège suāntián yú zuò de hěn zhèngzōng, dàjiā duō chī diǎn!', 'Món cá chua ngọt này làm rất chuẩn vị, mọi người ăn nhiều vào nhé!', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '饱', 'bǎo', 'Tính từ', 'no', '我吃了一大碗面条儿，现在已经很饱了。', 'Wǒ chī le yí dà wǎn miàntiáor, xiànzài yǐjīng hěn bǎo le.', 'Tôi ăn một bát mì to rồi, giờ đã no lắm rồi.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10), '饿', 'è', 'Tính từ', 'đói', '忙了一上午，我饿得不行了，快吃饭吧！', 'Máng le yí shàngwǔ, wǒ è de bùxíng le, kuài chī fàn ba!', 'Bận cả buổi sáng, tôi đói chịu không nổi nữa rồi, mau ăn cơm thôi!', 12),

    -- Lesson 11 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '同事', 'tóngshì', 'Danh từ', 'đồng nghiệp', '办公室里的同事们都非常热情。', 'Bàngōngshì lǐ de tóngshìmen dōu fēicháng rèqíng.', 'Các đồng nghiệp trong văn phòng đều vô cùng nhiệt tình.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '老板', 'lǎobǎn', 'Danh từ', 'ông chủ, sếp', '今天老板出差去上海开会了。', 'Jīntiān lǎobǎn chūchāi qù Shànghǎi kāihuì le.', 'Hôm nay sếp đi công tác tới Thượng Hải họp rồi.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '经理', 'jīnglǐ', 'Danh từ', 'giám đốc, quản lý', '王经理已经看完你的邮件了。', 'Wáng jīnglǐ yǐjīng kànwán nǐ de yóujiàn le.', 'Giám đốc Vương đã xem xong email của bạn rồi.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '办公室', 'bàngōngshì', 'Danh từ', 'văn phòng', '请把这个文件送到三楼办公室。', 'Qǐng bǎ zhège wénjiàn sòng dào sān lóu bàngōngshì.', 'Làm ơn chuyển tài liệu này lên văn phòng tầng 3.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '会议', 'huìyì', 'Danh từ', 'cuộc họp, hội nghị', '上午十点还有一个重要的会议。', 'Shàngwǔ shí diǎn hái yǒu yí gè zhòngyào de huìyì.', '10 giờ sáng vẫn còn một cuộc họp quan trọng.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '开会', 'kāihuì', 'Động từ', 'họp', '经理正在会议室开会，请等一下。', 'Jīnglǐ zhèngzài huìyìshì kāihuì, qǐng děng yíxià.', 'Giám đốc đang họp trong phòng họp, xin vui lòng đợi một lát.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '邮件', 'yóujiàn', 'Danh từ', 'thư điện tử (email)', '我已经把报告通过邮件发给您了。', 'Wǒ yǐjīng bǎ bàogào tōngguò yóujiàn fā gěi nín le.', 'Tôi đã gửi báo cáo qua email cho ngài rồi ạ.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '打印', 'dǎyìn', 'Động từ', 'in ấn', '开会前请帮我打印十份资料。', 'Kāihuì qián qǐng bāng wǒ dǎyìn shí fèn zīliào.', 'Trước khi họp làm ơn in giúp tôi mười bản tài liệu.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '帮忙', 'bāngmáng', 'Động từ', 'giúp một tay', '这件事有点儿难，你能过来帮忙吗？', 'Zhè jiàn shì yǒudiǎnr nán, nǐ néng guòlái bāngmáng ma?', 'Việc này hơi khó, bạn qua giúp một tay được không?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '帮助', 'bāngzhù', 'Động từ / Danh từ', 'giúp đỡ, sự giúp đỡ', '非常感谢大家对我的帮助。', 'Fēicháng gǎnxiè dàjiā duì wǒ de bāngzhù.', 'Vô cùng cảm ơn sự giúp đỡ của mọi người dành cho tôi.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '辛苦', 'xīnkǔ', 'Tính từ', 'vất vả, cực nhọc', '今天加班这么晚，大家都辛苦了！', 'Jīntiān jiābān zhème wǎn, dàjiā dōu xīnkǔ le!', 'Hôm nay tăng ca muộn thế này, mọi người vất vả rồi!', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11), '容易', 'róngyì', 'Tính từ', 'dễ dàng', '熟悉笔画以后，记汉字就容易多了。', 'Shúxī bǐhuà yǐhòu, jì Hànzì jiù róngyì duō le.', 'Sau khi quen nét chữ rồi thì nhớ chữ Hán dễ hơn nhiều.', 12),

    -- Lesson 12 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '兴趣', 'xìngqù', 'Danh từ', 'hứng thú, sở thích', '他对学中国历史很有兴趣。', 'Tā duì xué Zhōngguó lìshǐ hěn yǒu xìngqù.', 'Cậu ấy rất có hứng thú với việc học lịch sử Trung Quốc.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '爱好', 'àihào', 'Danh từ / Động từ', 'sở thích, yêu thích', '你的业余爱好是什么？', 'Nǐ de yèyú àihào shì shénme?', 'Sở thích lúc rảnh rỗi của bạn là gì?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '音乐', 'yīnyuè', 'Danh từ', 'âm nhạc', '听轻音乐可以让人放松心情。', 'Tīng qīng yīnyuè kěyǐ ràng rén fàngsōng xīnqíng.', 'Nghe nhạc nhẹ có thể giúp con người thư giãn tinh thần.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '跳舞', 'tiàowǔ', 'Động từ', 'nhảy múa, khiêu vũ', '妹妹跳舞跳得像小天使一样好看。', 'Mèimei tiàowǔ tiào de xiàng xiǎo tiānshǐ yíyàng hǎokàn.', 'Em gái nhảy múa đẹp như thiên thần nhỏ vậy.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '画画', 'huàhuà', 'Động từ', 'vẽ tranh', '她周末常去湖边写生画画。', 'Tā zhōumò cháng qù húbiān xiěshēng huàhuà.', 'Cuối tuần cô ấy thường ra bờ hồ ký họa vẽ tranh.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '书法', 'shūfǎ', 'Danh từ', 'thư pháp', '爷爷每天早上都练一个小时毛笔书法。', 'Yéye měitiān zǎoshang dōu liàn yí gè xiǎoshí máobǐ shūfǎ.', 'Ông nội mỗi sáng đều luyện thư pháp bút lông một tiếng đồng hồ.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '聊天', 'liáotiān', 'Động từ', 'trò chuyện, tán gẫu', '下午茶时间我们常常坐在一起聊天。', 'Xiàwǔchá shíjiān wǒmen chángcháng zuò zài yìqǐ liáotiān.', 'Giờ trà chiều chúng tôi thường ngồi cùng nhau trò chuyện.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '散步', 'sànbù', 'Động từ', 'đi dạo', '晚饭以后跟家人在公园散步很舒服。', 'Wǎnfàn yǐhòu gēn jiārén zài gōngyuán sànbù hěn shūfu.', 'Sau bữa tối đi dạo trong công viên cùng gia đình rất thoải mái.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '爬山', 'páshān', 'Động từ', 'leo núi', '秋天天气凉爽，我们周六去爬山吧。', 'Qiūtiān tiānqì liángshuǎng, wǒmen zhōuliù qù páshān ba.', 'Mùa thu trời mát mẻ, thứ Bảy chúng ta đi leo núi nhé.', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '钓鱼', 'diàoyú', 'Động từ', 'câu cá', '叔叔最大的爱好就是周末去河边钓鱼。', 'Shūshu zuì dà de àihào jiù shì zhōumò qù hébiān diàoyú.', 'Sở thích lớn nhất của chú là cuối tuần ra bờ sông câu cá.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '有意思', 'yǒu yìsi', 'Tính từ', 'thú vị, hay', '这本中国文化故事书非常有意思。', 'Zhè běn Zhōngguó wénhuà gùshishū fēicháng yǒu yìsi.', 'Cuốn sách truyện văn hóa Trung Quốc này vô cùng thú vị.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12), '感兴趣', 'gǎn xìngqù', 'Cụm từ', 'hứng thú với', '很多年轻人都对中国茶文化很感兴趣。', 'Hěn duō niánqīngrén dōu duì Zhōngguó chá wénhuà hěn gǎn xìngqù.', 'Rất nhiều bạn trẻ đều rất hứng thú với văn hóa trà Trung Quốc.', 12),

    -- Lesson 13 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '告诉', 'gàosu', 'Động từ', 'nói cho biết, bảo', '请告诉我明天开会的时间和地点。', 'Qǐng gàosu wǒ míngtiān kāihuì de shíjiān hé dìdiǎn.', 'Xin cho tôi biết thời gian và địa điểm họp ngày mai.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '回答', 'huídá', 'Động từ', 'trả lời', '谁能用中文回答老师的这个问题？', 'Shéi néng yòng Zhōngwén huídá lǎoshī de zhège wèntí?', 'Ai có thể trả lời câu hỏi này của thầy cô bằng tiếng Trung?', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '解释', 'jiěshì', 'Động từ / Danh từ', 'giải thích', '老师把这个语法点解释得很清楚。', 'Lǎoshī bǎ zhège yǔfǎdiǎn jiěshì de hěn qīngchu.', 'Thầy giáo giải thích điểm ngữ pháp này rất rõ ràng.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '介绍', 'jièshào', 'Động từ', 'giới thiệu', '我先简单介绍一下我的家乡吧。', 'Wǒ xiān jiǎndān jièshào yíxià wǒ de jiāxiāng ba.', 'Trước tiên tôi xin giới thiệu ngắn gọn về quê hương mình.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '邀请', 'yāoqǐng', 'Động từ', 'mời', '我想邀请你周末来我家吃中国菜。', 'Wǒ xiǎng yāoqǐng nǐ zhōumò lái wǒ jiā chī Zhōngguó cài.', 'Tôi muốn mời bạn cuối tuần tới nhà tôi ăn món Trung Quốc.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '同意', 'tóngyì', 'Động từ', 'đồng ý', '大家都同意你的这个好建议。', 'Dàjiā dōu tóngyì nǐ de zhège hǎo jiànyì.', 'Mọi người đều đồng ý với đề xuất hay này của bạn.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '拒绝', 'jùjué', 'Động từ', 'từ chối', '他太客气了，我不好意思拒绝他的邀请。', 'Tā tài kèqi le, wǒ bù hǎoyìsi jùjué tā de yāoqǐng.', 'Anh ấy khách sáo quá, tôi ngại không dám từ chối lời mời của anh ấy.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '建议', 'jiànyì', 'Động từ / Danh từ', 'đề xuất, gợi ý', '我建议我们先坐地铁，然后再骑共享单车。', 'Wǒ jiànyì wǒmen xiān zuò dìtiě, ránhòu zài qí gòngxiǎng dānchē.', 'Tôi đề nghị chúng ta đi tàu điện ngầm trước, rồi mới đạp xe công cộng.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '意思', 'yìsi', 'Danh từ', 'ý nghĩa, ý tứ', '请问“加油”在汉语里是什么意思？', 'Qǐngwèn "jiāyóu" zài Hànyǔ lǐ shì shénme yìsi?', 'Xin hỏi từ "加油" trong tiếng Hán có nghĩa là gì?', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '明白', 'míngbai', 'Động từ / Tính từ', 'hiểu rõ', '我完全明白你的意思了，请放心吧。', 'Wǒ wánquán míngbai nǐ de yìsi le, qǐng fàngxīn ba.', 'Tôi hoàn toàn hiểu rõ ý của bạn rồi, hãy yên tâm nhé.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '清楚', 'qīngchu', 'Tính từ', 'rõ ràng', '请再说一遍，刚才声音太小，我没听清楚。', 'Qǐng zài shuō yí biàn, gāngcái shēngyīn tài xiǎo, wǒ méi tīng qīngchu.', 'Xin nói lại một lần nữa, vừa nãy tiếng nhỏ quá tôi nghe chưa rõ.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13), '声音', 'shēngyīn', 'Danh từ', 'âm thanh, giọng nói', '她在台上唱歌的声音真好听！', 'Tā zài tái shàng chànggē de shēngyīn zhēn hǎotīng!', 'Giọng hát của cô ấy trên sân khấu thật hay!', 12),

    -- Lesson 14 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '次', 'cì', 'Lượng từ', 'lần (đếm số lần)', '我一共去过三次上海。', 'Wǒ yígòng qùguo sān cì Shànghǎi.', 'Tôi tổng cộng đã từng đi Thượng Hải ba lần.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '遍', 'biàn', 'Lượng từ', 'lượt, lần (trọn quy trình)', '这篇短文很有用，请你再读一遍。', 'Zhè piān duǎnwén hěn yǒuyòng, qǐng nǐ zài dú yí biàn.', 'Đoạn văn ngắn này rất hữu ích, mời bạn đọc lại một lượt nữa.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '马上', 'mǎshàng', 'Phó từ', 'ngay lập tức', '请坐一下，饭马上就做好了。', 'Qǐng zuò yíxià, fàn mǎshàng jiù zuò hǎo le.', 'Mời ngồi một lát, cơm sắp làm xong ngay đây.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '立刻', 'lìkè', 'Phó từ', 'lập tức, tức khắc', '收到经理的消息，他立刻回到了办公室。', 'Shōudào jīnglǐ de xiāoxi, tā lìkè huídào le bàngōngshì.', 'Nhận được tin nhắn của giám đốc, cậu ấy lập tức quay về văn phòng.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '突然', 'tūrán', 'Phó từ / Tính từ', 'đột nhiên, bất ngờ', '天本来是晴的，突然刮风下起雨来。', 'Tiān běnlái shì qíng de, tūrán guā fēng xià qǐ yǔ lái.', 'Trời vốn đang nắng, đột nhiên nổi gió rồi đổ mưa.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '经常', 'jīngcháng', 'Phó từ', 'thường xuyên', '我经常跟中国同事用微信语音练习口语。', 'Wǒ jīngcháng gēn Zhōngguó tóngshì yòng Wēixìn yǔyīn liànxí kǒuyǔ.', 'Tôi thường xuyên luyện khẩu ngữ với đồng nghiệp Trung Quốc bằng thoại WeChat.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '总是', 'zǒngshì', 'Phó từ', 'luôn luôn', '为什么他开会总是比别人早到十分钟？', 'Wèishénme tā kāihuì zǒngshì bǐ biérén zǎo dào shí fēnzhōng?', 'Tại sao khi họp anh ấy luôn luôn đến sớm hơn người khác 10 phút?', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '有时候', 'yǒu shíhou', 'Phó từ', 'có lúc, thỉnh thoảng', '周末我有时候爬山，有时候在家画画。', 'Zhōumò wǒ yǒu shíhou páshān, yǒu shíhou zài jiā huàhuà.', 'Cuối tuần tôi thỉnh thoảng đi leo núi, có lúc ở nhà vẽ tranh.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '终于', 'zhōngyú', 'Phó từ', 'cuối cùng thì', '找了半个小时，我们终于找到地铁口了！', 'Zhǎo le bàn gè xiǎoshí, wǒmen zhōngyú zhǎodào dìtiěkǒu le!', 'Tìm nửa tiếng đồng hồ, cuối cùng chúng tôi cũng tìm thấy cửa tàu điện ngầm!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '还是', 'háishi', 'Liên từ', 'hay là (câu hỏi)', '明天我们去爬山还是去游泳？', 'Míngtiān wǒmen qù páshān háishi qù yóuyǒng?', 'Ngày mai chúng ta đi leo núi hay là đi bơi?', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '或者', 'huòzhě', 'Liên từ', 'hoặc là (câu trần thuật)', '下午你可以坐公共汽车或者坐地铁回去。', 'Xiàwǔ nǐ kěyǐ zuò gōnggòng qìchē huòzhě zuò dìtiě huíqù.', 'Buổi chiều bạn có thể đi xe buýt hoặc tàu điện ngầm về.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14), '就', 'jiù', 'Phó từ', 'liền, ngay, đã (sớm)', '爸爸早上六点半就去公司上班了。', 'Bàba zǎoshang liù diǎn bàn jiù qù gōngsī shàngbān le.', 'Bố 6 giờ rưỡi sáng đã đi làm ở công ty rồi.', 12),

    -- Lesson 15 (12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '虽然', 'suīrán', 'Liên từ', 'tuy rằng, mặc dù', '虽然汉字有点儿多，但是很有规律。', 'Suīrán Hànzì yǒudiǎnr duō, dànshì hěn yǒu guīlǜ.', 'Tuy chữ Hán hơi nhiều một chút nhưng lại rất có quy luật.', 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '但是', 'dànshì', 'Liên từ', 'nhưng mà', '他感冒还没完全好，但是还是来开会了。', 'Tā gǎnmào hái méi wánquán hǎo, dànshì háishi lái kāihuì le.', 'Cậu ấy vẫn chưa khỏi hẳn cảm cúm nhưng vẫn đến dự họp.', 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '如果', 'rúguǒ', 'Liên từ', 'nếu như', '如果明天是晴天，我们就骑自行车去郊游。', 'Rúguǒ míngtiān shì qíngtiān, wǒmen jiù qí zìxíngchē qù jiāoyóu.', 'Nếu ngày mai trời nắng đẹp, chúng ta sẽ đạp xe đi dã ngoại.', 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '不仅', 'bùjǐn', 'Liên từ', 'không những, chẳng những', '她不仅会说汉语，而且还会写毛笔书法。', 'Tā bùjǐn huì shuō Hànyǔ, érqiě hái huì xiě máobǐ shūfǎ.', 'Cô ấy không những biết nói tiếng Hán mà còn biết viết thư pháp bút lông.', 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '而且', 'érqiě', 'Liên từ', 'mà còn, hơn nữa', '这家餐厅的菜不仅好吃，而且非常便宜。', 'Zhè jiā cāntīng de cài bùjǐn hǎochī, érqiě fēicháng piányi.', 'Món ăn của nhà hàng này không những ngon mà còn rất rẻ.', 5),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '只要', 'zhǐyào', 'Liên từ', 'chỉ cần', '只要每天坚持练习，就能写出一手好字。', 'Zhǐyào měitiān jiānchí liànxí, jiù néng xiě chū yì shǒu hǎo zì.', 'Chỉ cần kiên trì luyện tập mỗi ngày thì sẽ viết được chữ đẹp.', 6),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '一定', 'yídìng', 'Phó từ', 'nhất định, chắc chắn', '努力准备这次比赛，我们一定会取得好成绩。', 'Nǔlì zhǔnbèi zhè cì bǐsài, wǒmen yídìng huì qǔdé hǎo chéngjì.', 'Nỗ lực chuẩn bị cho cuộc thi lần này, chúng ta nhất định sẽ đạt thành tích tốt.', 7),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '可能', 'kěnéng', 'Động từ / Phó từ', 'có thể, có lẽ', '下午天阴了，可能会刮风或者下雨。', 'Xiàwǔ tiān yīn le, kěnéng huì guā fēng huòzhě xià yǔ.', 'Buổi chiều trời âm u rồi, có lẽ sẽ nổi gió hoặc trời mưa.', 8),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '成功', 'chénggōng', 'Động từ / Danh từ', 'thành công', '祝你们的项目早日成功！', 'Zhù nǐmen de xiàngmù zǎorì chénggōng!', 'Chúc dự án của các bạn sớm ngày thành công!', 9),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '努力', 'nǔlì', 'Tính từ / Động từ', 'nỗ lực, cố gắng', '学习外语没有捷径，最重要的是天天努力。', 'Xuéxí wàiyǔ méiyǒu jiéjìng, zuì zhòngyào de shì tiāntiān nǔlì.', 'Học ngoại ngữ không có đường tắt, quan trọng nhất là ngày nào cũng nỗ lực.', 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '梦想', 'mèngxiǎng', 'Danh từ / Động từ', 'ước mơ, mơ ước', '我的梦想是成为一名优秀的中越翻译。', 'Wǒ de mèngxiǎng shì chéngwéi yì míng yōuxiù de Zhōng-Yuè fānyì.', 'Ước mơ của tôi là trở thành một phiên dịch viên Trung-Việt xuất sắc.', 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15), '未来', 'wèilái', 'Danh từ', 'tương lai', '让我们一起努力，创造更美好的未来！', 'Ràng wǒmen yìqǐ nǔlì, chuàngzào gèng měihǎo de wèilái!', 'Hãy cùng nhau nỗ lực để tạo nên một tương lai tươi đẹp hơn!', 12);

-- Auto-populate vocab_hanzi_map for all HSK 2 vocabularies
INSERT INTO vocab_hanzi_map (vocab_id, hanzi_char, position)
SELECT v.id, c.char_value, pos.idx
FROM vocabularies v
JOIN lessons l ON l.id = v.lesson_id
JOIN courses co ON co.id = l.course_id
CROSS JOIN LATERAL regexp_split_to_table(v.simplified, '') WITH ORDINALITY AS pos(ch, idx)
JOIN hanzi_characters c ON c.char_value = pos.ch
WHERE co.code = 'HSK2_V3'
ON CONFLICT DO NOTHING;

-- Insert 30 Grammar Points (2 per lesson across Lessons 1-15)
INSERT INTO grammar_points (lesson_id, title, pattern, explanation_vi, examples_json, order_index)
VALUES
    -- Lesson 1
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'Câu nhân quả 因为…所以…', '因为 + Nguyên nhân, 所以 + Kết quả',
     'Dùng để nối nguyên nhân và kết quả trong câu phức. Trong tiếng Trung, 因为 và 所以 thường đi cùng cặp (hoặc có thể lược bỏ một vế trong văn nói).',
     '[{"zh":"因为秋天不冷也不热，所以最适合旅游。","pinyin":"Yīnwèi qiūtiān bù lěng yě bú rè, suǒyǐ zuì shìhé lǚyóu.","vi":"Bởi vì mùa thu không lạnh cũng không nóng nên thích hợp đi du lịch nhất."},{"zh":"因为今天刮风，所以我不去公园了。","pinyin":"Yīnwèi jīntiān guā fēng, suǒyǐ wǒ bú qù gōngyuán le.","vi":"Vì hôm nay có gió nên tôi không đi công viên nữa."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'Phó từ khuyên nhủ 最好 & Bậc nhất 最', 'Chủ ngữ + 最好 + Động từ · 最 + Tính từ / Động từ tâm lý',
     '最好 đứng trước động từ mang nghĩa "tốt nhất là nên làm gì". 最 đứng trước tính từ (最好, 最美) hoặc động từ tâm lý (最喜欢) chỉ mức độ cao nhất.',
     '[{"zh":"今天阴天，你最好带一把伞。","pinyin":"Jīntiān yīntiān, nǐ zuìhǎo dài yì bǎ sǎn.","vi":"Hôm nay trời âm u, tốt nhất bạn nên mang theo một chiếc ô."},{"zh":"一年四个季节里，我最喜欢春天。","pinyin":"Yì nián sì gè jìjié lǐ, wǒ zuì xǐhuan chūntiān.","vi":"Trong bốn mùa một năm, tôi thích nhất mùa xuân."}]'::jsonb, 2),

    -- Lesson 2
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'Cấu trúc bao hàm 每…都…', '每 + (Lượng từ) + Danh từ + 都 + Vị ngữ',
     '每 biểu thị "mỗi / mọi", thường kết hợp với phó từ 都 ở trước động từ để nhấn mạnh không ngoại lệ.',
     '[{"zh":"我每天都去公园跑步。","pinyin":"Wǒ měi tiān dōu qù gōngyuán pǎobù.","vi":"Mỗi ngày tôi đều ra công viên chạy bộ."},{"zh":"每个周末我们都去打篮球。","pinyin":"Měi gè zhōumò wǒmen dōu qù dǎ lánqiú.","vi":"Mỗi cuối tuần chúng tôi đều đi chơi bóng rổ."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'Phân biệt 已经 (đã) và 刚才 (vừa nãy)', '已经 + Động từ + 了 · 刚才 + Hành động vừa xảy ra',
     '已经 nhấn mạnh trạng thái đã hoàn thành tính đến hiện tại (thường có 了 cuối câu). 刚才 là danh từ chỉ thời gian "ngay lúc nãy", có thể đứng trước hoặc sau chủ ngữ.',
     '[{"zh":"他已经游泳半个小时了。","pinyin":"Tā yǐjīng yóuyǒng bàn gè xiǎoshí le.","vi":"Cậu ấy đã bơi nửa tiếng rồi."},{"zh":"刚才哥哥打电话叫我去踢足球。","pinyin":"Gāngcái gēge dǎ diànhuà jiào wǒ qù tī zúqiú.","vi":"Vừa nãy anh trai gọi điện rủ tôi đi đá bóng."}]'::jsonb, 2),

    -- Lesson 3
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'Giới từ chỉ khoảng cách 离', 'A + 离 + B + 很近 / 很远 / Số khoảng cách',
     'Để nói A cách B bao xa trong tiếng Trung, luôn đặt 离 ở giữa A và B, rồi mới đến tính từ 远/近 hoặc cự ly ở cuối câu.',
     '[{"zh":"学校离地铁站很近。","pinyin":"Xuéxiào lí dìtiězhàn hěn jìn.","vi":"Trường học cách trạm tàu điện ngầm rất gần."},{"zh":"我家离机场不太远。","pinyin":"Wǒ jiā lí jīchǎng bú tài yuǎn.","vi":"Nhà tôi cách sân bay không xa lắm."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'Chỉ phương hướng với 往 & Phương vị 旁边', '一直 + 往 + Phương hướng + 走 · A + 在 + B + 旁边',
     'Dùng 往 + hướng (前/左/右) + động từ di chuyển để chỉ đường. 左边/右边/旁边 ghép sau danh từ mốc để xác định vị trí.',
     '[{"zh":"一直往前走，公共汽车站在右边。","pinyin":"Yìzhí wǎng qián zǒu, gōnggòng qìchēzhàn zài yòubiān.","vi":"Cứ đi thẳng về phía trước, trạm xe buýt ở bên phải."},{"zh":"银行旁边有一个超市。","pinyin":"Yínháng pángbiān yǒu yí gè chāoshì.","vi":"Bên cạnh ngân hàng có một siêu thị."}]'::jsonb, 2),

    -- Lesson 4
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'Câu so sánh hơn với 比 & So sánh bằng 跟…一样', 'A + 比 + B + Tính từ (+ 一点儿/得多) · A + 跟 + B + 一样 (+ Tính từ)',
     'Trong câu chữ 比 KHÔNG được thêm 很/非常 trước tính từ; có thể thêm 更 phía trước hoặc 一点儿/多了 phía sau. Phủ định dùng 没有 hoặc 不比.',
     '[{"zh":"哥哥比我高大一点儿。","pinyin":"Gēge bǐ wǒ gāodà yìdiǎnr.","vi":"Anh trai cao lớn hơn tôi một chút."},{"zh":"我的书包跟你的书包一样。","pinyin":"Wǒ de shūbāo gēn nǐ de shūbāo yíyàng.","vi":"Cặp sách của tôi giống hệt cặp sách của bạn."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'Biến đổi tăng tiến 越来越 + Tính từ', 'Chủ ngữ + 越来越 + Tính từ / Động từ tâm lý + 了',
     'Diễn tả mức độ thay đổi tăng dần theo thời gian ("càng ngày càng..."). Không dùng kết hợp với 很.',
     '[{"zh":"天气越来越冷了，多穿衣服。","pinyin":"Tiānqì yuèláiyuè lěng le, duō chuān yīfu.","vi":"Thời tiết càng ngày càng lạnh rồi, mặc thêm quần áo nhé."},{"zh":"我们城市的变化越来越大。","pinyin":"Wǒmen chéngshì de biànhuà yuèláiyuè dà.","vi":"Sự thay đổi của thành phố chúng tôi càng lúc càng lớn."}]'::jsonb, 2),

    -- Lesson 5
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'Trợ từ trải nghiệm Động từ + 过', 'Chủ ngữ + Động từ + 过 + Tân ngữ (Phủ định: 没(有) + V + 过)',
     '过 đứng ngay sau động từ nhấn mạnh kinh nghiệm từng trải trong quá khứ. Câu hỏi dùng 吗 hoặc …过没有?',
     '[{"zh":"我去过中国两次，拍了很多照片。","pinyin":"Wǒ qùguo Zhōngguó liǎng cì, pāi le hěn duō zhàopiàn.","vi":"Tôi từng đi Trung Quốc hai lần, chụp rất nhiều ảnh."},{"zh":"我以前没吃过这个菜。","pinyin":"Wǒ yǐqián méi chīguo zhège cài.","vi":"Trước đây tôi chưa từng ăn món này."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'Mệnh đề thời gian với 以前 / 以后', '(Mệnh đề / Thời gian) + 以前 / 以后，Mệnh đề chính',
     'Khác với tiếng Việt ("trước khi ăn" -> "ăn trước"), tiếng Trung đặt 以前 hoặc 以后 ở CUỐI cụm từ/mệnh đề thời gian.',
     '[{"zh":"睡觉以前别喝咖啡。","pinyin":"Shuìjiào yǐqián bié hē kāfēi.","vi":"Trước khi đi ngủ đừng uống cà phê."},{"zh":"下课以后我们去照相吧。","pinyin":"Xiàkè yǐhòu wǒmen qù zhàoxiàng ba.","vi":"Sau khi tan học chúng ta đi chụp ảnh nhé."}]'::jsonb, 2),

    -- Lesson 6
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'Diễn đạt dự định: 准备 / 打算 / 决定', 'Chủ ngữ + 准备 / 打算 / 决定 + Động từ',
     '打算 chỉ ý định chưa chắc chắn bằng 决定 (quyết định dứt khoát); 准备 là chuẩn bị bắt tay làm việc gì.',
     '[{"zh":"他打算下个月参加汉语比赛。","pinyin":"Tā dǎsuàn xià gè yuè cānjiā Hànyǔ bǐsài.","vi":"Cậu ấy dự định tháng sau tham gia cuộc thi tiếng Hán."},{"zh":"我决定每天认真复习汉字。","pinyin":"Wǒ juédìng měitiān rènzhēn fùxí Hànzì.","vi":"Tôi quyết định mỗi ngày ôn tập chữ Hán nghiêm túc."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'Cách dùng 认真 & Lặp lại động từ nhẹ nhàng', '认真 + Động từ · V + 得 + 很认真',
     '认真 làm trạng ngữ đặt trước động từ (认真练习) hoặc làm bổ ngữ trình độ sau 得 (写得很认真).',
     '[{"zh":"认真复习就能考出好成绩！","pinyin":"Rènzhēn fùxí jiù néng kǎochū hǎo chéngjì!","vi":"Ôn tập nghiêm túc thì có thể thi đạt thành tích tốt!"},{"zh":"大家都在准备考试，加油！","pinyin":"Dàjiā dōu zài zhǔnbèi kǎoshì, jiāyóu!","vi":"Mọi người đều đang chuẩn bị thi rồi, cố lên!"}]'::jsonb, 2),

    -- Lesson 7
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'Khuyên nhủ & Nghĩa vụ: 应该 vs 必须', 'Chủ ngữ + 应该 / 必须 + Động từ',
     '应该 mang sắc thái khuyên nhủ hợp lý ("nên"); 必须 mang tính bắt buộc nghiêm ngặt ("phải, nhất thiết phải").',
     '[{"zh":"你发烧了，应该按时吃药。","pinyin":"Nǐ fāshāo le, yīnggāi ànshí chī yào.","vi":"Bạn sốt rồi, nên uống thuốc đúng giờ."},{"zh":"感冒的时候必须多休息。","pinyin":"Gǎnmào de shíhou bìxū duō xiūxi.","vi":"Lúc bị cảm nhất thiết phải nghỉ ngơi nhiều."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'Tân ngữ kép & Động từ tách hợp 感冒 / 吃药', '照顾 + Người · 为/替 + Người + 担心 · 注意 + Danh từ',
     '注意 và 照顾 nhận trực tiếp tân ngữ phía sau; 吃药 có thể xen từ bổ sung vào giữa nếu cần (吃了三天药).',
     '[{"zh":"谢谢你这几天照顾我，别担心。","pinyin":"Xièxie nǐ zhè jǐ tiān zhàogù wǒ, bié dānxīn.","vi":"Cảm ơn bạn mấy hôm nay chăm sóc tôi, đừng lo nhé."},{"zh":"请大家注意身体健康。","pinyin":"Qǐng dàjiā zhùyì shēntǐ jiànkāng.","vi":"Mọi người hãy chú ý sức khỏe thân thể nhé."}]'::jsonb, 2),

    -- Lesson 8
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'Trạng thái duy trì Động từ + 着', 'Danh từ / Vị trí + Động từ + 着 (+ Tân ngữ)',
     '着 đứng sau động từ biểu thị trạng thái kết quả vẫn đang tiếp tục giữ nguyên (cửa đang mở: 门开着, trên bàn đặt sách: 桌子上放着书).',
     '[{"zh":"客厅的窗户开着呢，很凉快。","pinyin":"Kètīng de chuānghu kāizhe ne, hěn liángkuai.","vi":"Cửa sổ phòng khách đang mở đấy, rất mát mẻ."},{"zh":"阳台上放着很多花。","pinyin":"Yángtái shàng fàngzhe hěn duō huā.","vi":"Trên ban công đặt rất nhiều hoa."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'Tả không gian nhà ở & Dọn dẹp 干净 / 乱', 'Ở + Phòng + Động từ · 把 + Phòng + 打扫得 + 干净',
     'Kết hợp các danh từ không gian sống (客厅, 厨房, 卧室, 洗手间, 阳台) với động từ 打扫 và tính từ đánh giá 干净 / 乱.',
     '[{"zh":"卧室打扫得非常干净。","pinyin":"Wòshì dǎsǎo de fēicháng gānjìng.","vi":"Phòng ngủ được dọn dẹp vô cùng sạch sẽ."},{"zh":"冰箱里放着西瓜和牛奶。","pinyin":"Bīngxiāng lǐ fàngzhe xīguā hé niúnǎi.","vi":"Trong tủ lạnh có để dưa hấu và sữa bò."}]'::jsonb, 2),

    -- Lesson 9
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'Màu sắc với chữ 的 & Cấu trúc 的 đại diện danh từ', 'Màu sắc + 的 + Danh từ · Màu sắc + 的 (cái màu...)',
     'Các từ màu sắc 2 âm tiết (红色, 蓝色, 白色...) thường kết hợp 的 trước danh từ; khi đã rõ danh từ có thể lược bỏ danh từ thành cụm 红色的 (chiếc màu đỏ).',
     '[{"zh":"我喜欢那件蓝色的衬衫。","pinyin":"Wǒ xǐhuan nà jiàn lánsè de chènshān.","vi":"Tôi thích chiếc áo sơ mi màu xanh lam kia."},{"zh":"这双白色的鞋比黑色的好看。","pinyin":"Zhè shuāng báisè de xié bǐ hēisè de hǎokàn.","vi":"Đôi giày màu trắng này đẹp hơn đôi màu đen."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'Lặp lại 试一下 / 试试 & Đánh giá 合适', '可以 + 试(一)试 / 试一下 + ... + 吗？',
     'Dùng 试一下 hoặc 试试 khi muốn xin mặc thử / đi thử đồ ở cửa hàng một cách lịch sự.',
     '[{"zh":"这条裤子我可以试一下吗？","pinyin":"Zhè tiáo kùzi wǒ kěyǐ shì yíxià ma?","vi":"Chiếc quần này tôi có thể mặc thử một chút không?"},{"zh":"大小刚刚合适，我就买这件吧。","pinyin":"Dàxiǎo gānggāng héshì, wǒ jiù mǎi zhè jiàn ba.","vi":"Kích cỡ vừa vặn luôn, tôi lấy chiếc này nhé."}]'::jsonb, 2),

    -- Lesson 10
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'Động từ ly hợp 请客 / 点菜', '今天我请客 · 请 + Ai + 吃饭 · 点 + Tên món',
     '请客 là động từ ly hợp (bản thân đã chứa tân ngữ 客 nên không nói 请客你, mà nói 我请你 hoặc 今天我请客).',
     '[{"zh":"今天我请客，你想吃甜的还是辣的？","pinyin":"Jīntiān wǒ qǐngkè, nǐ xiǎng chī tián de háishi là de?","vi":"Hôm nay tôi mời, bạn muốn ăn đồ ngọt hay đồ cay?"},{"zh":"服务员，请给我菜单，我们要点菜。","pinyin":"Fúwùyuán, qǐng gěi wǒ càidān, wǒmen yào diǎncài.","vi":"Phục vụ ơi, cho tôi thực đơn nhé, chúng tôi muốn gọi món."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'Mô tả vị giác & Trạng thái 饱 / 饿', '又 + Vị 1 + 又 + Vị 2 · 一点儿也不 + Tính từ',
     'Dùng 一点儿也不 / 一点儿都没 để nhấn mạnh mức độ phủ định hoàn toàn ("một chút cũng không...").',
     '[{"zh":"这道菜一点儿也不咸，味道真好。","pinyin":"Zhè dào cài yìdiǎnr yě bù xián, wèidào zhēn hǎo.","vi":"Món này không mặn chút nào, hương vị ngon thật."},{"zh":"我吃饱了，啤酒和咖啡都不用了。","pinyin":"Wǒ chī bǎo le, píjiǔ hé kāfēi dōu búyòng le.","vi":"Tôi ăn no rồi, bia và cà phê đều không cần nữa."}]'::jsonb, 2),

    -- Lesson 11
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'Bổ ngữ kết quả Động từ + 完 / 好 / 见 / 清楚', 'Động từ + 完 / 好 / 清楚 (Phủ định: 没 + V + Bổ ngữ)',
     'Đặt 完 (xong), 好 (ổn thỏa) ngay sau động từ để nêu kết quả trực tiếp của hành động công việc.',
     '[{"zh":"我已经打印好会议资料了。","pinyin":"Wǒ yǐjīng dǎyìn hǎo huìyì zīliào le.","vi":"Tôi đã in xong tài liệu cuộc họp rồi."},{"zh":"经理还没看完这封邮件呢。","pinyin":"Jīnglǐ hái méi kànwán zhè fēng yóujiàn ne.","vi":"Giám đốc vẫn chưa xem xong bức email này."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'Phân biệt 帮忙 (động từ ly hợp) và 帮助 (động từ mang tân ngữ)', '帮 + Ai + Động từ · 请来帮忙 · 帮助 + Tân ngữ',
     'Không nói 帮忙我 mà phải tách thành 帮我忙 hoặc dùng 帮助我. 帮助 có thể làm cả danh từ và động từ.',
     '[{"zh":"谢谢同事们经常来帮我忙。","pinyin":"Xièxie tóngshìmen jīngcháng lái bāng wǒ máng.","vi":"Cảm ơn các đồng nghiệp thường xuyên tới giúp tôi một tay."},{"zh":"老板的帮助让工作变得更容易了。","pinyin":"Lǎobǎn de bāngzhù ràng gōngzuò biàn de gèng róngyì le.","vi":"Sự giúp đỡ của sếp giúp công việc trở nên dễ dàng hơn."}]'::jsonb, 2),

    -- Lesson 12
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'Bổ ngữ trình độ Động từ + 得 + Tính từ', '(Động từ + Tân ngữ) + Động từ + 得 + (很/非常) + Tính từ',
     'Để đánh giá mức độ/chất lượng của hành động: nếu có tân ngữ (như 跳舞, 画画), phải lặp lại động từ một lần nữa trước 得!',
     '[{"zh":"她跳舞跳得非常好！","pinyin":"Tā tiàowǔ tiào de fēicháng hǎo!","vi":"Cô ấy nhảy múa rất đẹp!"},{"zh":"爷爷毛笔书法写得真不错。","pinyin":"Yéye máobǐ shūfǎ xiě de zhēn búcuò.","vi":"Ông nội viết thư pháp bút lông thật xuất sắc."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'Diễn đạt sở thích: 对…感兴趣 & 对…有兴趣', 'Chủ ngữ + 对 + Danh từ/Hoạt động + 很感兴趣',
     'Phó từ mức độ (很, 非常, 不) đặt TRƯỚC 感兴趣 hoặc 有兴趣 (không nói 感兴趣很).',
     '[{"zh":"我对中国音乐和书法都很感兴趣。","pinyin":"Wǒ duì Zhōngguó yīnyuè hé shūfǎ dōu hěn gǎn xìngqù.","vi":"Tôi đều rất hứng thú với âm nhạc và thư pháp Trung Quốc."},{"zh":"周末去爬山或者钓鱼很有意思。","pinyin":"Zhōumò qù páshān huòzhě diàoyú hěn yǒu yìsi.","vi":"Cuối tuần đi leo núi hoặc câu cá rất thú vị."}]'::jsonb, 2),

    -- Lesson 13
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'Câu kiêm ngữ / sai khiến 请 / 让 / 叫 / 邀请', 'A + 请 / 让 / 叫 / 邀请 + B + Làm gì',
     'B vừa là tân ngữ của động từ 1 (请/让/邀请), vừa là chủ ngữ thực hiện hành động 2 phía sau.',
     '[{"zh":"老师让我解释一下这句话的意思。","pinyin":"Lǎoshī ràng wǒ jiěshì yíxià zhè jù huà de yìsi.","vi":"Thầy giáo bảo tôi giải thích một chút ý nghĩa câu nói này."},{"zh":"我邀请他周末来我家做客。","pinyin":"Wǒ yāoqǐng tā zhōumò lái wǒ jiā zuòkè.","vi":"Tôi mời anh ấy cuối tuần tới nhà tôi chơi."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'Bổ ngữ kết quả nghe/hiểu: 听清楚 / 看明白', '听得清楚 / 没听清楚 · 看明白 / 回答得对',
     'Động từ tri giác (听, 看, 说) đi với 清楚 / 明白 để biểu đạt nghe rõ hay hiểu rõ ràng nội dung.',
     '[{"zh":"刚才声音太小，大家没听清楚。","pinyin":"Gāngcái shēngyīn tài xiǎo, dàjiā méi tīng qīngchu.","vi":"Vừa nãy tiếng nhỏ quá, mọi người nghe không rõ."},{"zh":"他的建议我完全明白了，我同意！","pinyin":"Tā de jiànyì wǒ wánquán míngbai le, wǒ tóngyì!","vi":"Đề xuất của anh ấy tôi hoàn toàn hiểu rồi, tôi đồng ý!"}]'::jsonb, 2),

    -- Lesson 14
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'Phân biệt bổ ngữ số lần 次 vs 遍 & Phó từ 就 vs 才', 'V + 过 + Số + 次/遍 · Thời gian + 就 / 才 + V',
     '次 đếm số lần nói chung; 遍 nhấn mạnh thực hiện trọn vẹn từ đầu tới cuối. 就 chỉ việc xảy ra sớm/nhanh; 才 chỉ việc xảy ra muộn hơn dự kiến.',
     '[{"zh":"这首歌我听过很多遍了。","pinyin":"Zhè shǒu gē wǒ tīngguo hěn duō biàn le.","vi":"Bài hát này tôi đã nghe đi nghe lại rất nhiều lượt rồi."},{"zh":"昨天七点他就到了，我八点才到。","pinyin":"Zuótiān qī diǎn tā jiù dào le, wǒ bā diǎn cái dào.","vi":"Hôm qua 7 giờ cậu ấy đã đến rồi, 8 giờ tôi mới tới."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'Phân biệt 还是 (câu hỏi) và 或者 (câu trần thuật)', 'A 还是 B？ · 可以 A 或者 B。',
     'Cùng nghĩa là "hoặc / hay là", nhưng 还是 dùng trong câu nghi vấn lựa chọn (hoặc mệnh đề gián tiếp chưa biết), còn 或者 dùng trong câu kể trần thuật.',
     '[{"zh":"你喝热茶还是喝冰咖啡？","pinyin":"Nǐ hē rè chá háishi hē bīng kāfēi?","vi":"Bạn uống trà nóng hay là uống cà phê đá?"},{"zh":"周末我经常爬山或者在公园散步。","pinyin":"Zhōumò wǒ jīngcháng páshān huòzhě zài gōngyuán sànbù.","vi":"Cuối tuần tôi thường xuyên leo núi hoặc đi dạo trong công viên."}]'::jsonb, 2),

    -- Lesson 15
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'Các cặp liên từ tương phản & tăng tiến: 虽然…但是… / 不仅…而且…', '虽然…, 但是… · 不仅…, 而且…',
     '虽然…但是… biểu thị sự chuyển ngoặt nhượng bộ ("tuy... nhưng..."). Chú ý không ghép 因为 cùng với 但是. 不仅…而且… bổ sung ý tăng tiến.',
     '[{"zh":"虽然练习很辛苦，但是大家都不放弃。","pinyin":"Suīrán liànxí hěn xīnkǔ, dànshì dàjiā dōu bú fàngqì.","vi":"Tuy luyện tập rất vất vả nhưng mọi người đều không bỏ cuộc."},{"zh":"学习汉语不仅有意思，而且对未来很有帮助。","pinyin":"Xuéxí Hànyǔ bùjǐn yǒu yìsi, érqiě duì wèilái hěn yǒu bāngzhù.","vi":"Học tiếng Hán không những thú vị mà còn rất giúp ích cho tương lai."}]'::jsonb, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'Câu điều kiện 如果…就… & 只要…就…', '如果 + Giả thiết, 就 + Kết quả · 只要 + Điều kiện đủ, 就 + Kết quả',
     '如果 nêu điều kiện giả thiết ("nếu... thì..."); 只要 nhấn mạnh điều kiện cần thiết tối thiểu ("chỉ cần... là có thể...").',
     '[{"zh":"如果天气好，我们就去旅游。","pinyin":"Rúguǒ tiānqì hǎo, wǒmen jiù qù lǚyóu.","vi":"Nếu thời tiết đẹp, chúng ta sẽ đi du lịch."},{"zh":"只要天天努力，梦想就一定会成功！","pinyin":"Zhǐyào tiāntiān nǔlì, mèngxiǎng jiù yídìng huì chénggōng!","vi":"Chỉ cần nỗ lực mỗi ngày thì ước mơ nhất định sẽ thành công!"}]'::jsonb, 2);


-- Insert 175 Exercises for HSK 2 Lessons 1-15 (Lessons 1-8 below)
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- HSK 2 LESSON 1 (旅游与季节)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Vì mùa thu không lạnh cũng không nóng nên thích hợp đi du lịch nhất.","tokens":["最适合旅游","不冷也不热，所以","因为秋天"],"pinyin":"Yīnwèi qiūtiān bù lěng yě bú rè, suǒyǐ zuì shìhé lǚyóu.","meaningVi":"Vì mùa thu không lạnh cũng không nóng nên thích hợp đi du lịch nhất."}'::jsonb, '["因为秋天不冷也不热所以最适合旅游"]'::jsonb, '[]'::jsonb, 1, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Ngày mai trời nắng đẹp, chúng ta đi công viên nhé!","tokens":["去公园吧","明天是晴天，","我们一起"],"pinyin":"Míngtiān shì qíngtiān, wǒmen yìqǐ qù gōngyuán ba!","meaningVi":"Ngày mai trời nắng đẹp, chúng ta cùng đi công viên nhé!"}'::jsonb, '["明天是晴天我们一起去公园吧"]'::jsonb, '[]'::jsonb, 1, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bên ngoài gió to lắm, tốt nhất bạn mặc thêm áo.","tokens":["多穿一件衣服","外边刮大风了，","你最好"],"pinyin":"Wàibian guā dàfēng le, nǐ zuìhǎo duō chuān yí jiàn yīfu.","meaningVi":"Bên ngoài gió to rồi, tốt nhất bạn mặc thêm một chiếc áo."}'::jsonb, '["外边刮大风了你最好多穿一件衣服"]'::jsonb, '[]'::jsonb, 1, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"一年有四个____：春天、夏天、秋天和冬天。","options":["季节","旅游","晴天","阴天"],"pinyin":"Yì nián yǒu sì gè jìjié.","meaningVi":"Một năm có bốn mùa: xuân, hạ, thu, đông."}'::jsonb, '["季节"]'::jsonb, '[]'::jsonb, 1, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"今天天气不好，一直在____，我们别出去了。","options":["刮风","旅游","晴天","夏天"],"pinyin":"Jīntiān tiānqì bù hǎo, yìzhí zài guāfēng.","meaningVi":"Hôm nay thời tiết không tốt, gió thổi suốt, chúng ta đừng ra ngoài."}'::jsonb, '["刮风"]'::jsonb, '[]'::jsonb, 1, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"因为明天是____，所以我们打算去河内旅游。","options":["晴天","冬天","刮风","最好"],"pinyin":"Yīnwèi míngtiān shì qíngtiān, suǒyǐ wǒmen dǎsuàn qù Hénèi lǚyóu.","meaningVi":"Vì ngày mai trời nắng đẹp nên chúng tôi dự định đi Hà Nội du lịch."}'::jsonb, '["晴天"]'::jsonb, '[]'::jsonb, 1, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'TRANSLATION', 1, '{"meaningVi":"Bởi vì hôm nay trời âm u cho nên tôi ở nhà đọc sách.","pinyin":"Yīnwèi jīntiān shì yīntiān, suǒyǐ wǒ zài jiā kànshū."}'::jsonb, '["因为今天是阴天所以我在家看书"]'::jsonb, '[]'::jsonb, 1, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'TRANSLATION', 2, '{"meaningVi":"Trong bốn mùa, bạn thích mùa xuân hay mùa thu nhất?","pinyin":"Zài sì gè jìjié lǐ, nǐ zuì xǐhuan chūntiān háishi qiūtiān?"}'::jsonb, '["在四个季节里你最喜欢春天还是秋天","四个季节里你最喜欢春天还是秋天"]'::jsonb, '[]'::jsonb, 1, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"因为天气很好，所以我们去旅游。","pinyin":"Yīnwèi tiānqì hěn hǎo, suǒyǐ wǒmen qù lǚyóu.","meaningVi":"Vì thời tiết rất đẹp nên chúng tôi đi du lịch.","highlightVocab":["因为","所以","旅游"]}'::jsonb, '["因为天气很好所以我们去旅游"]'::jsonb, '[]'::jsonb, 1, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"秋天的时候，最好去公园玩。","pinyin":"Qiūtiān de shíhou, zuìhǎo qù gōngyuán wán.","meaningVi":"Vào mùa thu, tốt nhất nên đi công viên chơi.","highlightVocab":["秋天","最好"]}'::jsonb, '["秋天的时候最好去公园玩"]'::jsonb, '[]'::jsonb, 1, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 1),
     'ESSAY', 2, '{"topicVi":"Viết đoạn 4–5 câu giới thiệu bốn mùa ở quê hương bạn và mùa bạn thích đi du lịch nhất, dùng cấu trúc 因为…所以… và 最好.","requiredWords":["季节","春天","夏天","秋天","冬天","旅游","因为","所以"],"grammarHints":["因为…所以…","最好 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 1, 40),

    -- =========================================================================
    -- HSK 2 LESSON 2 (每天的习惯)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Mỗi sáng tôi đều ra công viên chạy bộ.","tokens":["去公园跑步","都","每天早上","我"],"pinyin":"Wǒ měitiān zǎoshang dōu qù gōngyuán pǎobù.","meaningVi":"Mỗi sáng tôi đều đi công viên chạy bộ."}'::jsonb, '["我每天早上都去公园跑步","每天早上我都去公园跑步"]'::jsonb, '[]'::jsonb, 2, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Vừa nãy anh trai gọi điện rủ tôi đi đá bóng.","tokens":["去踢足球","叫我","刚才哥哥","打电话"],"pinyin":"Gāngcái gēge dǎ diànhuà jiào wǒ qù tī zúqiú.","meaningVi":"Vừa nãy anh trai gọi điện rủ tôi đi đá bóng."}'::jsonb, '["刚才哥哥打电话叫我去踢足球"]'::jsonb, '[]'::jsonb, 2, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Cậu ấy đã chơi bóng rổ một tiếng rồi, giờ rất mệt.","tokens":["打篮球一个小时了，","他已经","现在很累"],"pinyin":"Tā yǐjīng dǎ lánqiú yí gè xiǎoshí le, xiànzài hěn lèi.","meaningVi":"Cậu ấy đã chơi bóng rổ một tiếng rồi, bây giờ rất mệt."}'::jsonb, '["他已经打篮球一个小时了现在很累"]'::jsonb, '[]'::jsonb, 2, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"多做运动对我们的____很有帮助。","options":["身体","生气","刚才","已经"],"pinyin":"Duō zuò yùndòng duì wǒmen de shēntǐ hěn yǒu bāngzhù.","meaningVi":"Vận động nhiều rất có ích cho cơ thể chúng ta."}'::jsonb, '["身体"]'::jsonb, '[]'::jsonb, 2, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"现在已经八点半了，弟弟____去学校了。","options":["已经","每","刚才","累"],"pinyin":"Xiànzài yǐjīng bā diǎn bàn le, dìdi yǐjīng qù xuéxiào le.","meaningVi":"Bây giờ đã 8 giờ rưỡi rồi, em trai đã tới trường rồi."}'::jsonb, '["已经"]'::jsonb, '[]'::jsonb, 2, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"跑完步我觉得有点儿____，想喝水休息一下。","options":["累","健康","游泳","生气"],"pinyin":"Pǎowán bù wǒ juéde yǒudiǎnr lèi.","meaningVi":"Chạy bộ xong tôi cảm thấy hơi mệt, muốn uống nước nghỉ chút."}'::jsonb, '["累"]'::jsonb, '[]'::jsonb, 2, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'TRANSLATION', 1, '{"meaningVi":"Cuối tuần tôi thường xuyên cùng bạn bè đi bơi lội.","pinyin":"Zhōumò wǒ chángcháng hé péngyou yìqǐ qù yóuyǒng."}'::jsonb, '["周末我常常和朋友一起去游泳"]'::jsonb, '[]'::jsonb, 2, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'TRANSLATION', 2, '{"meaningVi":"Đừng tức giận nữa, giữ tinh thần vui vẻ mới khỏe mạnh!","pinyin":"Bié shēngqì le, kāixīn yìdiǎn shēntǐ cái jiànkāng!"}'::jsonb, '["别生气了开心一点身体才健康","不要生气了开心一点才健康"]'::jsonb, '[]'::jsonb, 2, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我每天早上都跑步半个小时。","pinyin":"Wǒ měitiān zǎoshang dōu pǎobù bàn gè xiǎoshí.","meaningVi":"Mỗi sáng tôi đều chạy bộ nửa tiếng.","highlightVocab":["每","跑步"]}'::jsonb, '["我每天早上都跑步半个小时"]'::jsonb, '[]'::jsonb, 2, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"多运动身体才会健康。","pinyin":"Duō yùndòng shēntǐ cái huì jiànkāng.","meaningVi":"Vận động nhiều cơ thể mới khỏe mạnh được.","highlightVocab":["运动","身体","健康"]}'::jsonb, '["多运动身体才会健康"]'::jsonb, '[]'::jsonb, 2, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 2),
     'ESSAY', 2, '{"topicVi":"Kể về thói quen tập thể thao hằng ngày của bạn và gia đình (bạn tập môn gì, mỗi ngày mấy giờ, cảm nhận ra sao).","requiredWords":["运动","跑步","游泳","身体","健康","每","已经"],"grammarHints":["每…都…","已经…了"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 2, 40),

    -- =========================================================================
    -- HSK 2 LESSON 3 (问路与交通) + MILESTONE #1
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Nhà tôi cách trường học rất gần.","tokens":["很近","学校","离","我家"],"pinyin":"Wǒ jiā lí xuéxiào hěn jìn.","meaningVi":"Nhà tôi cách trường học rất gần."}'::jsonb, '["我家离学校很近"]'::jsonb, '[]'::jsonb, 3, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cứ đi thẳng về phía trước, nhà sách ở bên phải.","tokens":["书店在右边","往前走，","一直"],"pinyin":"Yìzhí wǎng qián zǒu, shūdiàn zài yòubiān.","meaningVi":"Cứ đi thẳng về phía trước, hiệu sách ở bên phải."}'::jsonb, '["一直往前走书店在右边"]'::jsonb, '[]'::jsonb, 3, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Hằng ngày tôi đạp xe đi làm, rất nhanh.","tokens":["骑自行车去上班，","很快","我每天"],"pinyin":"Wǒ měitiān qí zìxíngchē qù shàngbān, hěn kuài.","meaningVi":"Hằng ngày tôi đạp xe đi làm, rất nhanh."}'::jsonb, '["我每天骑自行车去上班很快"]'::jsonb, '[]'::jsonb, 3, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"坐____去机场不塞车，只需要半个小时。","options":["地铁","自行车","旁边","一直"],"pinyin":"Zuò dìtiě qù jīchǎng bù sāichē.","meaningVi":"Đi tàu điện ngầm ra sân bay không kẹt xe, chỉ mất nửa tiếng."}'::jsonb, '["地铁"]'::jsonb, '[]'::jsonb, 3, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"图书馆____我家很远，所以我坐公共汽车去。","options":["离","往","骑","对"],"pinyin":"Túshūguǎn lí wǒ jiā hěn yuǎn.","meaningVi":"Thư viện cách nhà tôi rất xa nên tôi đi xe buýt."}'::jsonb, '["离"]'::jsonb, '[]'::jsonb, 3, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"超市就在电影院____，你走过去两分钟就到。","options":["旁边","公共汽车","一直","地铁"],"pinyin":"Chāoshì jiù zài diànyǐngyuàn pángbiān.","meaningVi":"Siêu thị ở ngay bên cạnh rạp chiếu phim, bạn đi bộ hai phút là tới."}'::jsonb, '["旁边"]'::jsonb, '[]'::jsonb, 3, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'TRANSLATION', 1, '{"meaningVi":"Hiệu sách ở bên trái bệnh viện.","pinyin":"Shūdiàn zài yīyuàn de zuǒbiān."}'::jsonb, '["书店在医院的左边","书店在医院左边"]'::jsonb, '[]'::jsonb, 3, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'TRANSLATION', 2, '{"meaningVi":"Nhà bạn cách ga tàu hỏa có xa không?","pinyin":"Nǐ jiā lí huǒchēzhàn yuǎn bu yuǎn?"}'::jsonb, '["你家离火车站远不远","你家离火车站远吗"]'::jsonb, '[]'::jsonb, 3, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我家离学校很近，走路十分钟。","pinyin":"Wǒ jiā lí xuéxiào hěn jìn, zǒulù shí fēnzhōng.","meaningVi":"Nhà tôi cách trường rất gần, đi bộ 10 phút.","highlightVocab":["离","近"]}'::jsonb, '["我家离学校很近走路十分钟"]'::jsonb, '[]'::jsonb, 3, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"一直往前走，地铁站在左边。","pinyin":"Yìzhí wǎng qián zǒu, dìtiězhàn zài zuǒbiān.","meaningVi":"Cứ đi thẳng về phía trước, trạm tàu điện ngầm ở bên trái.","highlightVocab":["一直","往","地铁","左边"]}'::jsonb, '["一直往前走地铁站在左边"]'::jsonb, '[]'::jsonb, 3, 26),

    -- HSK 2 Milestone #1 Reading Passages (Bài 1-3)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Thời tiết bốn mùa & Thói quen vận động buổi sáng",
       "milestoneLabel": "Cột mốc HSK 2 #1 · Tổng hợp Bài 1–3",
       "passageZh": "一年有春、夏、秋、冬四个季节。我最喜欢秋天，因为秋天不冷也不热，天气经常是晴天，最适合出去旅游。我家离公园很近，所以我每天早上六点都去公园跑步。刚才我哥哥打电话叫我下午去踢足球，可是外边正在刮风，我们最好还是去体育馆打篮球吧！",
       "passagePinyin": "Yì nián yǒu chūn, xià, qiū, dōng sì gè jìjié. Wǒ zuì xǐhuan qiūtiān, yīnwèi qiūtiān bù lěng yě bú rè, tiānqì jīngcháng shì qíngtiān, zuì shìhé chūqù lǚyóu. Wǒ jiā lí gōngyuán hěn jìn, suǒyǐ wǒ měitiān zǎoshang liù diǎn dōu qù gōngyuán pǎobù. Gāngcái wǒ gēge dǎ diànhuà jiào wǒ xiàwǔ qù tī zúqiú, kěshì wàibian zhèngzài guā fēng, wǒmen zuìhǎo háishi qù tǐyùguǎn dǎ lánqiú ba!",
       "referenceVi": "Một năm có bốn mùa xuân, hạ, thu, đông. Tôi thích nhất mùa thu, vì mùa thu không lạnh cũng không nóng, thời tiết thường nắng đẹp, thích hợp nhất để ra ngoài du lịch. Nhà tôi cách công viên rất gần, cho nên mỗi sáng 6 giờ tôi đều ra công viên chạy bộ. Vừa nãy anh trai gọi điện rủ tôi buổi chiều đi đá bóng, nhưng bên ngoài đang có gió, tốt nhất chúng tôi vẫn nên tới nhà thi đấu chơi bóng rổ nhé!",
       "keyPointsVi": ["Thích mùa thu nhất vì không lạnh không nóng, hay nắng đẹp, hợp du lịch", "Nhà gần công viên nên sáng nào 6 giờ cũng chạy bộ", "Anh trai vừa gọi rủ đá bóng nhưng ngoài trời đang có gió nên chuyển sang chơi bóng rổ"],
       "vocabFocus": ["季节", "秋天", "晴天", "因为", "所以", "离", "近", "跑步", "刚才", "刮风", "最好", "打篮球"],
       "sentencePairs": [
         {"zh": "一年有春、夏、秋、冬四个季节，我最喜欢秋天。", "pinyin": "Yì nián yǒu chūn, xià, qiū, dōng sì gè jìjié, wǒ zuì xǐhuan qiūtiān.", "vi": "Một năm có bốn mùa xuân, hạ, thu, đông, tôi thích nhất mùa thu."},
         {"zh": "因为秋天不冷也不热，最适合出去旅游。", "pinyin": "Yīnwèi qiūtiān bù lěng yě bú rè, zuì shìhé chūqù lǚyóu.", "vi": "Vì mùa thu không lạnh cũng không nóng, thích hợp đi du lịch nhất."},
         {"zh": "我家离公园很近，所以我每天早上都去跑步。", "pinyin": "Wǒ jiā lí gōngyuán hěn jìn, suǒyǐ wǒ měitiān zǎoshang dōu qù pǎobù.", "vi": "Nhà tôi cách công viên rất gần nên mỗi sáng tôi đều đi chạy bộ."},
         {"zh": "外边正在刮风，我们最好去体育馆打篮球吧！", "pinyin": "Wàibian zhèngzài guā fēng, wǒmen zuìhǎo qù tǐyùguǎn dǎ lánqiú ba!", "vi": "Bên ngoài đang nổi gió, tốt nhất chúng ta đi nhà thi đấu chơi bóng rổ nhé!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 3, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Hỏi đường tới trạm tàu điện & Đi làm đúng giờ",
       "milestoneLabel": "Cột mốc HSK 2 #1 · Tổng hợp Bài 1–3",
       "passageZh": "我每天坐地铁去公司上班，因为公司离我家比较远，坐公共汽车有点儿慢，而地铁二十分钟就到了。今天早上我骑自行车到地铁站，旁边正好有一家面包店。刚才有一位朋友问路，我告诉他：一直往前走，书店在你的左边，银行右边就是地铁口。帮助别人让我觉得非常开心，一天都充满了能量！",
       "passagePinyin": "Wǒ měitiān zuò dìtiě qù gōngsī shàngbān, yīnwèi gōngsī lí wǒ jiā bǐjiào yuǎn, zuò gōnggòng qìchē yǒudiǎnr màn, ér dìtiě èrshí fēnzhōng jiù dào le. Jīntiān zǎoshang wǒ qí zìxíngchē dào dìtiězhàn, pángbiān zhènghǎo yǒu yì jiā miànbāodiàn. Gāngcái yǒu yí wèi péngyou wènlù, wǒ gàosu tā: yìzhí wǎng qián zǒu, shūdiàn zài nǐ de zuǒbiān, yínháng yòubiān jiù shì dìtiěkǒu.",
       "referenceVi": "Mỗi ngày tôi đi tàu điện ngầm tới công ty làm việc, vì công ty cách nhà tôi khá xa, đi xe buýt hơi chậm, còn tàu điện chỉ 20 phút là tới nơi. Sáng nay tôi đạp xe tới trạm tàu điện, bên cạnh vừa khéo có một tiệm bánh mì. Vừa nãy có một người bạn hỏi đường, tôi chỉ cho anh ấy: cứ đi thẳng về phía trước, hiệu sách ở bên trái bạn, bên phải ngân hàng chính là cửa tàu điện ngầm. Giúp đỡ người khác làm tôi thấy rất vui vẻ!",
       "keyPointsVi": ["Đi làm bằng tàu điện ngầm (20 phút) vì công ty xa nhà, xe buýt hơi chậm", "Sáng nay đạp xe đến trạm tàu điện, bên cạnh có tiệm bánh mì", "Chỉ đường cho bạn: đi thẳng, hiệu sách bên trái, cửa tàu điện bên phải ngân hàng"],
       "vocabFocus": ["地铁", "公共汽车", "离", "远", "骑", "自行车", "旁边", "一直", "往", "左边", "右边"],
       "sentencePairs": [
         {"zh": "因为公司离我家比较远，所以我每天坐地铁上班。", "pinyin": "Yīnwèi gōngsī lí wǒ jiā bǐjiào yuǎn, suǒyǐ wǒ měitiān zuò dìtiě shàngbān.", "vi": "Vì công ty cách nhà tôi khá xa nên mỗi ngày tôi đi tàu điện ngầm đi làm."},
         {"zh": "今天早上我骑自行车到地铁站，旁边有面包店。", "pinyin": "Jīntiān zǎoshang wǒ qí zìxíngchē dào dìtiězhàn, pángbiān yǒu miànbāodiàn.", "vi": "Sáng nay tôi đạp xe tới trạm tàu điện, bên cạnh có tiệm bánh mì."},
         {"zh": "一直往前走，书店在你的左边，银行在右边。", "pinyin": "Yìzhí wǎng qián zǒu, shūdiàn zài nǐ de zuǒbiān, yínháng zài yòubiān.", "vi": "Cứ đi thẳng về phía trước, hiệu sách ở bên trái bạn, ngân hàng ở bên phải."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 3, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 3),
     'ESSAY', 2, '{"topicVi":"Mô tả quãng đường và phương tiện bạn đi học/đi làm mỗi ngày, kèm chỉ đường tới một địa điểm quen thuộc quanh nhà bạn.","requiredWords":["离","远","近","地铁","公共汽车","往","左边","右边","一直"],"grammarHints":["A 离 B 很近/远","一直往…走"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 3, 40),

    -- =========================================================================
    -- HSK 2 LESSON 4 (比较与变化)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Anh trai cao lớn hơn tôi một chút.","tokens":["高大一点儿","我","哥哥","比"],"pinyin":"Gēge bǐ wǒ gāodà yìdiǎnr.","meaningVi":"Anh trai cao lớn hơn tôi một chút."}'::jsonb, '["哥哥比我高大一点儿"]'::jsonb, '[]'::jsonb, 4, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tiếng Hán của cậu ấy càng ngày càng tốt hơn rồi.","tokens":["越来越好了","他的汉语","说得"],"pinyin":"Tā de Hànyǔ shuō de yuèláiyuè hǎo le.","meaningVi":"Tiếng Hán của cậu ấy nói càng ngày càng tốt rồi."}'::jsonb, '["他的汉语说得越来越好了"]'::jsonb, '[]'::jsonb, 4, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sở thích của tôi giống hệt sở thích của bạn.","tokens":["一样","我的爱好","你的爱好","跟"],"pinyin":"Wǒ de àihào gēn nǐ de àihào yíyàng.","meaningVi":"Sở thích của tôi giống hệt sở thích của bạn."}'::jsonb, '["我的爱好跟你的爱好一样"]'::jsonb, '[]'::jsonb, 4, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"冬天白天____，黑夜长。","options":["短","高大","胖","一样"],"pinyin":"Dōngtiān báitiān duǎn, hēiyè cháng.","meaningVi":"Mùa đông ban ngày ngắn, ban đêm dài."}'::jsonb, '["短"]'::jsonb, '[]'::jsonb, 4, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"这几年我的家乡____非常大，多了很多新路。","options":["变化","瘦","矮","最"],"pinyin":"Zhè jǐ nián wǒ de jiāxiāng biànhuà fēicháng dà.","meaningVi":"Mấy năm nay quê hương tôi thay đổi rất lớn, có thêm nhiều con đường mới."}'::jsonb, '["变化"]'::jsonb, '[]'::jsonb, 4, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"这件蓝衣服比那件红衣服____贵一点儿。","options":["更","一样","最","越来越"],"pinyin":"Zhè jiàn lán yīfu bǐ nà jiàn hóng yīfu gèng guì yìdiǎnr.","meaningVi":"Chiếc áo xanh này còn đắt hơn chiếc áo đỏ kia một chút."}'::jsonb, '["更"]'::jsonb, '[]'::jsonb, 4, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'TRANSLATION', 1, '{"meaningVi":"Thời tiết mùa hè nóng hơn mùa xuân nhiều.","pinyin":"Xiàtiān de tiānqì bǐ chūntiān rè duō le."}'::jsonb, '["夏天的天气比春天热多了","夏天比春天热多了"]'::jsonb, '[]'::jsonb, 4, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'TRANSLATION', 2, '{"meaningVi":"Em gái thấp hơn tôi một chút nhưng rất thích vận động.","pinyin":"Mèimei bǐ wǒ ǎi yìdiǎnr, dànshì hěn xǐhuan yùndòng."}'::jsonb, '["妹妹比我矮一点儿但是很喜欢运动","妹妹比我矮一点但是很喜欢运动"]'::jsonb, '[]'::jsonb, 4, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"今天的气温比昨天更冷了。","pinyin":"Jīntiān de qìwēn bǐ zuótiān gèng lěng le.","meaningVi":"Nhiệt độ hôm nay còn lạnh hơn hôm qua nữa.","highlightVocab":["比","更"]}'::jsonb, '["今天的气温比昨天更冷了"]'::jsonb, '[]'::jsonb, 4, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"每天学习，我的汉语越来越好。","pinyin":"Měitiān xuéxí, wǒ de Hànyǔ yuèláiyuè hǎo.","meaningVi":"Học mỗi ngày, tiếng Hán của tôi càng ngày càng giỏi.","highlightVocab":["越来越"]}'::jsonb, '["每天学习我的汉语越来越好"]'::jsonb, '[]'::jsonb, 4, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 4),
     'ESSAY', 2, '{"topicVi":"So sánh bạn với một người bạn hoặc anh chị em trong gia đình (ngoại hình, sở thích, thói quen) và nêu một thay đổi gần đây của bạn.","requiredWords":["比","更","最","一样","高大","矮","越来越","变化"],"grammarHints":["A 比 B + Adj","A 跟 B 一样"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 4, 40),

    -- =========================================================================
    -- HSK 2 LESSON 5 (经历与回忆)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi từng đi Bắc Kinh hai lần rồi.","tokens":["两次了","北京","去过","我"],"pinyin":"Wǒ qùguo Běijīng liǎng cì le.","meaningVi":"Tôi từng đi Bắc Kinh hai lần rồi."}'::jsonb, '["我去过北京两次了"]'::jsonb, '[]'::jsonb, 5, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Sau khi tan học chúng ta cùng đi chụp ảnh nhé!","tokens":["照相吧","一起去","下课以后","我们"],"pinyin":"Xiàkè yǐhòu wǒmen yìqǐ qù zhàoxiàng ba!","meaningVi":"Sau khi tan học chúng ta cùng đi chụp ảnh nhé!"}'::jsonb, '["下课以后我们一起去照相吧"]'::jsonb, '[]'::jsonb, 5, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi hy vọng năm sau có thể đi du lịch Trung Quốc.","tokens":["去中国旅游","明年可以","我","希望"],"pinyin":"Wǒ xīwàng míngnián kěyǐ qù Zhōngguó lǚyóu.","meaningVi":"Tôi hy vọng năm sau có thể đi Trung Quốc du lịch."}'::jsonb, '["我希望明年可以去中国旅游"]'::jsonb, '[]'::jsonb, 5, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"出门____记得带雨伞，今天可能会下雨。","options":["以前","以后","过去","故事"],"pinyin":"Chūmén yǐqián jìde dài yǔsǎn.","meaningVi":"Trước khi ra khỏi nhà nhớ mang ô, hôm nay có thể mưa đấy."}'::jsonb, '["以前"]'::jsonb, '[]'::jsonb, 5, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"对不起，我____把你的中文书带来了！","options":["忘记","记得","希望","觉得"],"pinyin":"Duìbuqǐ, wǒ wàngjì bǎ nǐ de Zhōngwén shū dàilái le!","meaningVi":"Xin lỗi, tôi quên mang quyển sách tiếng Trung của bạn tới rồi!"}'::jsonb, '["忘记"]'::jsonb, '[]'::jsonb, 5, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"和老朋友在一起说话，大家都特别____。","options":["开心","过去","忘记","照相"],"pinyin":"Hé lǎo péngyou zài yìqǐ shuōhuà, dàjiā dōu tèbié kāixīn.","meaningVi":"Nói chuyện cùng bạn cũ, mọi người đều đặc biệt vui vẻ."}'::jsonb, '["开心"]'::jsonb, '[]'::jsonb, 5, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'TRANSLATION', 1, '{"meaningVi":"Bức ảnh này chụp đẹp thật, tôi rất thích.","pinyin":"Zhè zhāng zhàopiàn pāi de zhēn hǎo, wǒ hěn xǐhuan."}'::jsonb, '["这张照片拍得真好我很喜欢"]'::jsonb, '[]'::jsonb, 5, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'TRANSLATION', 2, '{"meaningVi":"Trước đây tôi chưa từng ăn sủi cảo, nhưng thấy rất ngon.","pinyin":"Wǒ yǐqián méi chīguo jiǎozi, dànshì juéde hěn hǎochī."}'::jsonb, '["我以前没吃过饺子但是觉得很好吃","以前我没吃过饺子但是觉得很好吃"]'::jsonb, '[]'::jsonb, 5, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我还记得这个有趣的故事。","pinyin":"Wǒ hái jìde zhège yǒuqù de gùshi.","meaningVi":"Tôi vẫn còn nhớ câu chuyện thú vị này.","highlightVocab":["记得","故事"]}'::jsonb, '["我还记得这个有趣的故事"]'::jsonb, '[]'::jsonb, 5, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我希望以后能再去旅游。","pinyin":"Wǒ xīwàng yǐhòu néng zài qù lǚyóu.","meaningVi":"Tôi hy vọng sau này có thể đi du lịch lần nữa.","highlightVocab":["希望","以后","旅游"]}'::jsonb, '["我希望以后能再去旅游"]'::jsonb, '[]'::jsonb, 5, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 5),
     'ESSAY', 2, '{"topicVi":"Kể về một chuyến đi hoặc kỷ niệm đáng nhớ trong quá khứ của bạn (từng đi đâu, chụp ảnh với ai, cảm thấy thế nào và mong muốn sau này).","requiredWords":["过","以前","以后","希望","觉得","照片","照相","开心"],"grammarHints":["V + 过","…以前 / …以后"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 5, 40),

    -- =========================================================================
    -- HSK 2 LESSON 6 (准备与计划) + MILESTONE #2
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cô ấy dự định tháng sau tham gia cuộc thi tiếng Trung.","tokens":["中文比赛","参加下个月的","她打算"],"pinyin":"Tā dǎsuàn cānjiā xià gè yuè de Zhōngwén bǐsài.","meaningVi":"Cô ấy dự định tham gia cuộc thi tiếng Trung tháng sau."}'::jsonb, '["她打算参加下个月的中文比赛"]'::jsonb, '[]'::jsonb, 6, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi quyết định mỗi ngày ôn tập 30 phút.","tokens":["复习三十分钟","每天","我决定"],"pinyin":"Wǒ juédìng měitiān fùxí sānshí fēnzhōng.","meaningVi":"Tôi quyết định mỗi ngày ôn tập 30 phút."}'::jsonb, '["我决定每天复习三十分钟"]'::jsonb, '[]'::jsonb, 6, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Sắp thi rồi, mọi người cùng cố lên nhé!","tokens":["加油吧","快要考试了，","我们一起"],"pinyin":"Kuài yào kǎoshì le, wǒmen yìqǐ jiāyóu ba!","meaningVi":"Sắp thi rồi, chúng ta cùng cố lên nhé!"}'::jsonb, '["快要考试了我们一起加油吧"]'::jsonb, '[]'::jsonb, 6, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"他学习非常____，所以每次考试的成绩都很好。","options":["认真","打算","参加","比赛"],"pinyin":"Tā xuéxí fēicháng rènzhēn, suǒyǐ měi cì kǎoshì de chéngjì dōu hěn hǎo.","meaningVi":"Cậu ấy học tập vô cùng chăm chỉ, nên lần thi nào điểm cũng rất cao."}'::jsonb, '["认真"]'::jsonb, '[]'::jsonb, 6, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"我们已经____好明天的学习计划了。","options":["准备","加油","比赛","考试"],"pinyin":"Wǒmen yǐjīng zhǔnbèi hǎo míngtiān de xuéxí jìhuà le.","meaningVi":"Chúng tôi đã chuẩn bị xong kế hoạch học tập ngày mai rồi."}'::jsonb, '["准备"]'::jsonb, '[]'::jsonb, 6, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"汉字要多写多____才能记住。","options":["练习","决定","参加","成绩"],"pinyin":"Hànzì yào duō xiě duō liànxí cái néng jìzhù.","meaningVi":"Chữ Hán cần viết nhiều luyện nhiều mới nhớ được."}'::jsonb, '["练习"]'::jsonb, '[]'::jsonb, 6, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'TRANSLATION', 1, '{"meaningVi":"Ngày mai có kỳ thi tiếng Hán, tối nay tôi phải ôn tập thật kỹ.","pinyin":"Míngtiān yǒu Hànyǔ kǎoshì, jīntiān wǎnshang wǒ yào hǎohao fùxí."}'::jsonb, '["明天有汉语考试今天晚上我要好好复习"]'::jsonb, '[]'::jsonb, 6, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'TRANSLATION', 2, '{"meaningVi":"Thành tích của cô ấy tiến bộ càng ngày càng rõ rệt.","pinyin":"Tā de chéngjì yuèláiyuè hǎo le."}'::jsonb, '["她的成绩越来越好了"]'::jsonb, '[]'::jsonb, 6, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我们要认真准备下周的考试。","pinyin":"Wǒmen yào rènzhēn zhǔnbèi xià zhōu de kǎoshì.","meaningVi":"Chúng ta cần chuẩn bị nghiêm túc cho kỳ thi tuần sau.","highlightVocab":["认真","准备","考试"]}'::jsonb, '["我们要认真准备下周的考试"]'::jsonb, '[]'::jsonb, 6, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我的计划是每天练习写汉字。","pinyin":"Wǒ de jìhuà shì měitiān liànxí xiě Hànzì.","meaningVi":"Kế hoạch của tôi là mỗi ngày luyện viết chữ Hán.","highlightVocab":["计划","练习"]}'::jsonb, '["我的计划是每天练习写汉字"]'::jsonb, '[]'::jsonb, 6, 26),

    -- HSK 2 Milestone #2 Reading Passages (Bài 4-6)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Tiến bộ qua từng ngày trước kỳ thi HSK",
       "milestoneLabel": "Cột mốc HSK 2 #2 · Tổng hợp Bài 4–6",
       "passageZh": "以前我觉得写汉字很难，常常写完就忘记。但是这三个月来，我制定了一个学习计划：每天下课以后复习十五个生词，周末认真练习写句子。现在我的汉语越来越好了，比以前记住的汉字多了很多！下个月我决定参加学校的中文考试，希望能取得好成绩，大家一起加油吧！",
       "passagePinyin": "Yǐqián wǒ juéde xiě Hànzì hěn nán, chángcháng xiěwán jiù wàngjì. Dànshì zhè sān gè yuè lái, wǒ zhìdìng le yí gè xuéxí jìhuà: měitiān xiàkè yǐhòu fùxí shíwǔ gè shēngcí, zhōumò rènzhēn liànxí xiě jùzi. Xiànzài wǒ de Hànyǔ yuèláiyuè hǎo le, bǐ yǐqián jìzhù de Hànzì duō le hěn duō! Xià gè yuè wǒ juédìng cānjiā xuéxiào de Zhōngwén kǎoshì, xīwàng néng qǔdé hǎo chéngjì, dàjiā yìqǐ jiāyóu ba!",
       "referenceVi": "Trước đây tôi cảm thấy viết chữ Hán rất khó, thường viết xong là quên ngay. Nhưng ba tháng nay tôi đã lập một kế hoạch học tập: mỗi ngày sau khi tan học ôn 15 từ mới, cuối tuần nghiêm túc luyện viết câu. Giờ đây tiếng Hán của tôi càng ngày càng tiến bộ, số chữ Hán nhớ được nhiều hơn trước rất nhiều! Tháng sau tôi quyết định tham gia kỳ thi tiếng Trung của trường, hy vọng có thể đạt thành tích tốt, mọi người cùng cố lên nhé!",
       "keyPointsVi": ["Trước kia viết chữ hay quên, nay lập kế hoạch mỗi ngày ôn 15 từ sau giờ học và luyện câu cuối tuần", "Tiếng Hán càng ngày càng tốt hơn, nhớ nhiều chữ hơn trước", "Quyết định thi tiếng Trung tháng sau và hy vọng đạt điểm cao"],
       "vocabFocus": ["以前", "觉得", "忘记", "计划", "以后", "复习", "认真", "练习", "越来越", "比", "决定", "参加", "考试", "希望", "成绩", "加油"],
       "sentencePairs": [
         {"zh": "以前我觉得写汉字很难，常常写完就忘记。", "pinyin": "Yǐqián wǒ juéde xiě Hànzì hěn nán, chángcháng xiěwán jiù wàngjì.", "vi": "Trước đây tôi thấy viết chữ Hán rất khó, thường viết xong là quên."},
         {"zh": "每天下课以后我认真复习生词和练习写句子。", "pinyin": "Měitiān xiàkè yǐhòu wǒ rènzhēn fùxí shēngcí hé liànxí xiě jùzi.", "vi": "Mỗi ngày sau khi tan học tôi nghiêm túc ôn từ mới và luyện viết câu."},
         {"zh": "现在我的汉语比以前好多了，也越来越有信心。", "pinyin": "Xiànzài wǒ de Hànyǔ bǐ yǐqián hǎo duō le, yě yuèláiyuè yǒu xìnxīn.", "vi": "Giờ đây tiếng Hán của tôi tốt hơn trước nhiều rồi, cũng càng lúc càng tự tin."},
         {"zh": "下个月我决定参加考试，希望能取得好成绩！", "pinyin": "Xià gè yuè wǒ juédìng cānjiā kǎoshì, xīwàng néng qǔdé hǎo chéngjì!", "vi": "Tháng sau tôi quyết định tham gia kỳ thi, hy vọng đạt được thành tích tốt!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 6, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Cuộc thi bóng rổ cuối tuần & Những bức ảnh kỷ niệm",
       "milestoneLabel": "Cột mốc HSK 2 #2 · Tổng hợp Bài 4–6",
       "passageZh": "我哥哥长得很高大，比我高十厘米，他最喜欢的运动就是打篮球。去年冬天他参加过一次市里的篮球比赛，我们全家都去给他加油。比赛的时候虽然天气很冷，但是大家看得很开心！比赛以后我们在体育馆门口照相，我还记得那天的每个故事。今年哥哥打算准备参加更大的比赛，我相信今年的变化一定比去年更棒！",
       "passagePinyin": "Wǒ gēge zhǎng de hěn gāodà, bǐ wǒ gāo shí límǐ, tā zuì xǐhuan de yùndòng jiù shì dǎ lánqiú. Qùnián dōngtiān tā cānjiāguo yí cì shì lǐ de lánqiú bǐsài, wǒmen quánjiā dōu qù gěi tā jiāyóu. Bǐsài de shíhou suīrán tiānqì hěn lěng, dànshì dàjiā kàn de hěn kāixīn! Bǐsài yǐhòu wǒmen zài tǐyùguǎn ménkǒu zhàoxiàng, wǒ hái jìde nà tiān de měi gè gùshi.",
       "referenceVi": "Anh trai tôi dáng người cao lớn, cao hơn tôi 10 cm, môn thể thao anh thích nhất chính là bóng rổ. Mùa đông năm ngoái anh từng tham gia một giải đấu bóng rổ của thành phố, cả nhà tôi đều đến cổ vũ cho anh. Lúc thi đấu tuy trời rất lạnh nhưng mọi người xem rất vui vẻ! Sau trận đấu chúng tôi chụp ảnh ở cổng nhà thi đấu, tôi vẫn nhớ từng câu chuyện ngày hôm đó. Năm nay anh dự định chuẩn bị tham gia giải lớn hơn nữa, tôi tin sự tiến bộ năm nay chắc chắn sẽ tuyệt hơn năm ngoái!",
       "keyPointsVi": ["Anh trai cao lớn hơn 10 cm, thích nhất chơi bóng rổ", "Từng dự giải bóng rổ thành phố mùa đông năm ngoái, cả nhà đi cổ vũ và chụp ảnh kỷ niệm", "Năm nay anh chuẩn bị tham gia giải đấu lớn hơn"],
       "vocabFocus": ["高大", "比", "最", "参加", "过", "比赛", "加油", "开心", "以后", "照相", "记得", "故事", "打算", "准备", "变化"],
       "sentencePairs": [
         {"zh": "我哥哥长得很高大，比我高得多，最喜欢打篮球。", "pinyin": "Wǒ gēge zhǎng de hěn gāodà, bǐ wǒ gāo de duō, zuì xǐhuan dǎ lánqiú.", "vi": "Anh trai tôi dáng cao lớn, cao hơn tôi nhiều, thích chơi bóng rổ nhất."},
         {"zh": "去年冬天他参加过一次比赛，我们全家去加油。", "pinyin": "Qùnián dōngtiān tā cānjiāguo yí cì bǐsài, wǒmen quánjiā qù jiāyóu.", "vi": "Mùa đông năm ngoái anh ấy từng tham gia một cuộc thi, cả nhà tôi đi cổ vũ."},
         {"zh": "比赛以后我们在门口照相，大家都很开心。", "pinyin": "Bǐsài yǐhòu wǒmen zài ménkǒu zhàoxiàng, dàjiā dōu hěn kāixīn.", "vi": "Sau trận đấu chúng tôi chụp ảnh ở cổng, mọi người đều rất vui."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 6, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 6),
     'ESSAY', 2, '{"topicVi":"Viết về kế hoạch học tập hoặc thi cử sắp tới của bạn (dự định gì, ôn tập ra sao, kỳ vọng kết quả thế nào).","requiredWords":["打算","计划","决定","准备","考试","复习","认真","成绩","加油"],"grammarHints":["打算 / 决定 + Động từ","认真 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 6, 40),

    -- =========================================================================
    -- HSK 2 LESSON 7 (生病与照顾)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bạn bị cảm sốt rồi, nên uống nhiều nước và nghỉ ngơi.","tokens":["多喝水休息","你感冒发烧了，","应该"],"pinyin":"Nǐ gǎnmào fāshāo le, yīnggāi duō hē shuǐ xiūxi.","meaningVi":"Bạn bị cảm sốt rồi, nên uống nhiều nước và nghỉ ngơi."}'::jsonb, '["你感冒发烧了应该多喝水休息"]'::jsonb, '[]'::jsonb, 7, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cảm ơn mẹ luôn chăm sóc con chu đáo như vậy.","tokens":["照顾我","这么","一直","谢谢妈妈"],"pinyin":"Xièxie māma yìzhí zhème zhàogù wǒ.","meaningVi":"Cảm ơn mẹ luôn chăm sóc con như vậy."}'::jsonb, '["谢谢妈妈一直这么照顾我"]'::jsonb, '[]'::jsonb, 7, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Uống xong thuốc thì cơ thể cảm thấy dễ chịu hơn nhiều.","tokens":["舒服多了","以后","身体","吃完药"],"pinyin":"Chīwán yào yǐhòu, shēntǐ shūfu duō le.","meaningVi":"Sau khi uống thuốc xong, cơ thể dễ chịu hơn nhiều rồi."}'::jsonb, '["吃完药以后身体舒服多了"]'::jsonb, '[]'::jsonb, 7, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"冬天天气变化很大，大家要____身体，别着凉了。","options":["注意","发烧","咳嗽","吃药"],"pinyin":"Tiānqì biànhuà hěn dà, dàjiā yào zhùyì shēntǐ.","meaningVi":"Thời tiết thay đổi nhiều, mọi người hãy chú ý sức khỏe, đừng để nhiễm lạnh."}'::jsonb, '["注意"]'::jsonb, '[]'::jsonb, 7, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"妹妹一直在____，还说有点儿头疼，快带她去看医生吧。","options":["咳嗽","舒服","照顾","担心"],"pinyin":"Mèimei yìzhí zài késou, hái shuō yǒudiǎnr tóuténg.","meaningVi":"Em gái cứ ho suốt, lại bảo hơi đau đầu, mau đưa em đi khám bác sĩ."}'::jsonb, '["咳嗽"]'::jsonb, '[]'::jsonb, 7, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'CLOZE', 1, '{"sentenceTemplate":"我只是小感冒，过两天就会好，妈妈不用____。","options":["担心","必须","发烧","头疼"],"pinyin":"Wǒ zhǐshì xiǎo gǎnmào, māma búyòng dānxīn.","meaningVi":"Con chỉ bị cảm nhẹ thôi, vài ngày sẽ khỏi, mẹ không cần lo lắng đâu."}'::jsonb, '["担心"]'::jsonb, '[]'::jsonb, 7, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'TRANSLATION', 1, '{"meaningVi":"Bác sĩ bảo sau bữa cơm nhất thiết phải uống thuốc đúng giờ.","pinyin":"Yīshēng shuō fànhòu bìxū ànshí chī yào."}'::jsonb, '["医生说饭后必须按时吃药","医生说吃饭以后必须按时吃药"]'::jsonb, '[]'::jsonb, 7, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'TRANSLATION', 2, '{"meaningVi":"Tối qua ngủ không ngon nên sáng nay tôi hơi đau đầu.","pinyin":"Zuówǎn méi shuì hǎo, jīntiān zǎoshang wǒ yǒudiǎnr tóuténg."}'::jsonb, '["昨晚没睡好今天早上我有点儿头疼","昨天晚上没睡好今天早上我有点儿头疼"]'::jsonb, '[]'::jsonb, 7, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"你发烧了，应该按时吃药休息。","pinyin":"Nǐ fāshāo le, yīnggāi ànshí chī yào xiūxi.","meaningVi":"Bạn bị sốt rồi, nên uống thuốc đúng giờ và nghỉ ngơi.","highlightVocab":["发烧","应该","吃药"]}'::jsonb, '["你发烧了应该按时吃药休息"]'::jsonb, '[]'::jsonb, 7, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"请大家注意天气，别感冒了。","pinyin":"Qǐng dàjiā zhùyì tiānqì, bié gǎnmào le.","meaningVi":"Mọi người hãy chú ý thời tiết, đừng để bị cảm nhé.","highlightVocab":["注意","感冒"]}'::jsonb, '["请大家注意天气别感冒了"]'::jsonb, '[]'::jsonb, 7, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 7),
     'ESSAY', 2, '{"topicVi":"Viết lời khuyên cho một người bạn vừa bị cảm sốt và ho (nên làm gì, nhất thiết phải làm gì, cách giữ gìn sức khỏe).","requiredWords":["感冒","发烧","咳嗽","吃药","照顾","担心","舒服","应该","必须","注意"],"grammarHints":["应该 + Động từ","必须 + Động từ"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 7, 40),

    -- =========================================================================
    -- HSK 2 LESSON 8 (家里与日常)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Trên ban công đặt rất nhiều hoa đẹp.","tokens":["很多花","放着","阳台上"],"pinyin":"Yángtái shàng fàngzhe hěn duō huā.","meaningVi":"Trên ban công đặt rất nhiều hoa."}'::jsonb, '["阳台上放着很多花"]'::jsonb, '[]'::jsonb, 8, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cuối tuần chúng tôi cùng nhau dọn dẹp phòng khách sạch sẽ.","tokens":["打扫干净","一起把客厅","周末我们"],"pinyin":"Zhōumò wǒmen yìqǐ bǎ kètīng dǎsǎo gānjìng.","meaningVi":"Cuối tuần chúng tôi cùng nhau dọn sạch phòng khách."}'::jsonb, '["周末我们一起把客厅打扫干净"]'::jsonb, '[]'::jsonb, 8, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Trong tủ lạnh có hai chai sữa bò và táo.","tokens":["牛奶和苹果","放着","冰箱里"],"pinyin":"Bīngxiāng lǐ fàngzhe niúnǎi hé píngguǒ.","meaningVi":"Trong tủ lạnh có để sữa bò và táo."}'::jsonb, '["冰箱里放着牛奶和苹果"]'::jsonb, '[]'::jsonb, 8, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"屋里有点儿热，把____打开吧，或者开空调。","options":["窗户","厨房","洗手间","冰箱"],"pinyin":"Wūlǐ yǒudiǎnr rè, bǎ chuānghu dǎkāi ba.","meaningVi":"Trong phòng hơi nóng, mở cửa sổ ra nhé hoặc bật điều hòa."}'::jsonb, '["窗户"]'::jsonb, '[]'::jsonb, 8, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"你的书桌上太____了，快收拾整理一下吧！","options":["乱","干净","门","空调"],"pinyin":"Nǐ de shūzhuō shàng tài luàn le.","meaningVi":"Bàn học của bạn bừa bộn quá rồi, mau thu dọn gọn lại đi!"}'::jsonb, '["乱"]'::jsonb, '[]'::jsonb, 8, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'CLOZE', 1, '{"sentenceTemplate":"妈妈正在____里做晚饭，真香啊！","options":["厨房","卧室","阳台","空调"],"pinyin":"Māma zhèngzài chúfáng lǐ zuò wǎnfàn.","meaningVi":"Mẹ đang nấu cơm tối trong nhà bếp, thơm quá đi mất!"}'::jsonb, '["厨房"]'::jsonb, '[]'::jsonb, 8, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'TRANSLATION', 1, '{"meaningVi":"Cửa phòng khách đang mở, cửa sổ cũng đang mở.","pinyin":"Kètīng de mén kāizhe, chuānghu yě kāizhe."}'::jsonb, '["客厅的门开着窗户也开着"]'::jsonb, '[]'::jsonb, 8, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'TRANSLATION', 2, '{"meaningVi":"Xin hỏi, nhà vệ sinh ở phía bên nào?","pinyin":"Qǐngwèn, xǐshǒujiān zài nǎbiān?"}'::jsonb, '["请问洗手间在哪边","请问洗手间在哪里"]'::jsonb, '[]'::jsonb, 8, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我的卧室打扫得非常干净。","pinyin":"Wǒ de wòshì dǎsǎo de fēicháng gānjìng.","meaningVi":"Phòng ngủ của tôi được dọn dẹp vô cùng sạch sẽ.","highlightVocab":["卧室","打扫","干净"]}'::jsonb, '["我的卧室打扫得非常干净"]'::jsonb, '[]'::jsonb, 8, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"客厅的窗户开着，里面很凉快。","pinyin":"Kètīng de chuānghu kāizhe, lǐmiàn hěn liángkuai.","meaningVi":"Cửa sổ phòng khách đang mở, bên trong rất mát mẻ.","highlightVocab":["客厅","窗户"]}'::jsonb, '["客厅的窗户开着里面很凉快"]'::jsonb, '[]'::jsonb, 8, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 8),
     'ESSAY', 2, '{"topicVi":"Miêu tả căn nhà hoặc căn phòng của bạn (có phòng khách, phòng ngủ, bếp, ban công...) và đồ đạc đang bày biện ở mỗi nơi dùng cấu trúc V+着.","requiredWords":["阳台","客厅","厨房","卧室","窗户","冰箱","打扫","干净"],"grammarHints":["Nơi chốn + V + 着 + Tân ngữ","打扫得很干净"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 8, 40),

    -- =========================================================================
    -- HSK 2 LESSON 9 (购物与颜色) + MILESTONE #3
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi có thể mặc thử chiếc áo sơ mi màu xanh dương này không?","tokens":["这件蓝色衬衫吗","试一下","我可以"],"pinyin":"Wǒ kěyǐ shì yíxià zhè jiàn lánsè chènshān ma?","meaningVi":"Tôi có thể mặc thử chiếc áo sơ mi màu xanh dương này một chút không?"}'::jsonb, '["我可以试一下这件蓝色衬衫吗"]'::jsonb, '[]'::jsonb, 9, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đôi giày màu trắng này rất vừa vặn.","tokens":["非常合适","鞋","这双白色的"],"pinyin":"Zhè shuāng báisè de xié fēicháng héshì.","meaningVi":"Đôi giày màu trắng này vô cùng vừa vặn."}'::jsonb, '["这双白色的鞋非常合适"]'::jsonb, '[]'::jsonb, 9, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bạn thích chiếc áo sơ mi màu đỏ hay màu đen?","tokens":["黑色的","白色的还是","衬衫","你喜欢"],"pinyin":"Nǐ xǐhuan báisè de chènshān háishi hēisè de?","meaningVi":"Bạn thích áo sơ mi màu trắng hay màu đen?"}'::jsonb, '["你喜欢白色的衬衫还是黑色的","你喜欢衬衫白色的还是黑色的"]'::jsonb, '[]'::jsonb, 9, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"春天到了，公园里的树叶和草都变成了____。","options":["绿色","黑色","红色","白色"],"pinyin":"Chūntiān dào le, gōngyuán lǐ de shùyè dōu biànchéng le lǜsè.","meaningVi":"Mùa xuân tới rồi, lá cây và cỏ trong công viên đều chuyển sang màu xanh lá."}'::jsonb, '["绿色"]'::jsonb, '[]'::jsonb, 9, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"你最喜欢哪种____的裤子？","options":["颜色","衬衫","合适","鞋"],"pinyin":"Nǐ zuì xǐhuan nǎ zhǒng yánsè de kùzi?","meaningVi":"Bạn thích nhất quần màu sắc nào?"}'::jsonb, '["颜色"]'::jsonb, '[]'::jsonb, 9, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'CLOZE', 1, '{"sentenceTemplate":"这条裤子不大也不小，穿起来特别____。","options":["合适","红色","蓝色","颜色"],"pinyin":"Zhè tiáo kùzi chuān qǐlái tèbié héshì.","meaningVi":"Chiếc quần này không rộng cũng không chật, mặc vào đặc biệt vừa vặn."}'::jsonb, '["合适"]'::jsonb, '[]'::jsonb, 9, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'TRANSLATION', 1, '{"meaningVi":"Bầu trời màu xanh dương, những đám mây màu trắng.","pinyin":"Tiānkōng shì lánsè de, yúnduǒ shì báisè de."}'::jsonb, '["天空是蓝色的云朵是白色的","天是蓝色的云是白色的"]'::jsonb, '[]'::jsonb, 9, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'TRANSLATION', 2, '{"meaningVi":"Chiếc quần màu đen kia 150 tệ, rất rẻ.","pinyin":"Nà tiáo hēisè de kùzi yìbǎi wǔshí yuán, hěn piányi."}'::jsonb, '["那条黑色的裤子一百五十元很便宜","那条黑色裤子一百五十元很便宜"]'::jsonb, '[]'::jsonb, 9, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"这件白色的衬衫非常合适。","pinyin":"Zhè jiàn báisè de chènshān fēicháng héshì.","meaningVi":"Chiếc áo sơ mi màu trắng này vô cùng vừa vặn.","highlightVocab":["白色","衬衫","合适"]}'::jsonb, '["这件白色的衬衫非常合适"]'::jsonb, '[]'::jsonb, 9, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"我最喜欢蓝色和黄色的鞋。","pinyin":"Wǒ zuì xǐhuan lánsè hé huángsè de xié.","meaningVi":"Tôi thích nhất giày màu xanh dương và màu vàng.","highlightVocab":["蓝色","黄色","鞋"]}'::jsonb, '["我最喜欢蓝色和黄色的鞋"]'::jsonb, '[]'::jsonb, 9, 26),

    -- HSK 2 Milestone #3 Reading Passages (Bài 7-9)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Bị cảm được người nhà chăm sóc & Dọn phòng cuối tuần",
       "milestoneLabel": "Cột mốc HSK 2 #3 · Tổng hợp Bài 7–9",
       "passageZh": "上个周末外边一直刮风，我没有注意多穿衣服，结果晚上就开始咳嗽、发烧，还有点儿头疼。妈妈非常担心，让我马上吃药，还在卧室照顾了我两天。今天我的身体舒服多了，不再发烧了！下午我帮妈妈把客厅、厨房和阳台都打扫得干干净净，门和窗户都开着，家里空气真舒服，妈妈开心地笑了。",
       "passagePinyin": "Shàng gè zhōumò wàibian yìzhí guā fēng, wǒ méiyǒu zhùyì duō chuān yīfu, jiéguǒ wǎnshang jiù kāishǐ késou, fāshāo, hái yǒudiǎnr tóuténg. Māma fēicháng dānxīn, ràng wǒ mǎshàng chī yào, hái zài wòshì zhàogù le wǒ liǎng tiān. Jīntiān wǒ de shēntǐ shūfu duō le, bú zài fāshāo le! Xiàwǔ wǒ bāng māma bǎ kètīng, chúfáng hé yángtái dōu dǎsǎo de gāngānjìngjìng, mén hé chuānghu dōu kāizhe.",
       "referenceVi": "Cuối tuần trước bên ngoài cứ thổi gió suốt, tôi không chú ý mặc thêm áo nên tối đến liền bắt đầu ho, sốt, lại hơi đau đầu. Mẹ vô cùng lo lắng, bảo tôi uống thuốc ngay và ở trong phòng ngủ chăm sóc tôi hai ngày. Hôm nay người tôi khỏe khoắn hơn nhiều rồi, không còn sốt nữa! Buổi chiều tôi giúp mẹ dọn dẹp sạch sẽ cả phòng khách, nhà bếp và ban công, cửa và cửa sổ đều mở thoáng, không khí trong nhà thật dễ chịu, mẹ vui vẻ mỉm cười.",
       "keyPointsVi": ["Không chú ý mặc ấm khi trời gió nên bị ho, sốt và đau đầu", "Mẹ lo lắng cho uống thuốc và chăm sóc 2 ngày trong phòng ngủ", "Khỏe lại liền phụ mẹ lau dọn phòng khách, bếp và ban công sạch sẽ, mở cửa đón gió"],
       "vocabFocus": ["注意", "咳嗽", "发烧", "头疼", "担心", "吃药", "卧室", "照顾", "舒服", "客厅", "厨房", "阳台", "打扫", "干净", "窗户"],
       "sentencePairs": [
         {"zh": "我没有注意多穿衣服，晚上就开始咳嗽、发烧和头疼。", "pinyin": "Wǒ méiyǒu zhùyì duō chuān yīfu, wǎnshang jiù kāishǐ késou, fāshāo hé tóuténg.", "vi": "Tôi không chú ý mặc thêm áo, tối đến liền bắt đầu ho, sốt và đau đầu."},
         {"zh": "妈妈很担心，让我在卧室吃药休息，照顾了我两天。", "pinyin": "Māma hěn dānxīn, ràng wǒ zài wòshì chī yào xiūxi, zhàogù le wǒ liǎng tiān.", "vi": "Mẹ rất lo lắng, bảo tôi uống thuốc nghỉ trong phòng ngủ, chăm sóc tôi hai ngày."},
         {"zh": "今天身体舒服多了，我把客厅和阳台都打扫干净了。", "pinyin": "Jīntiān shēntǐ shūfu duō le, wǒ bǎ kètīng hé yángtái dōu dǎsǎo gānjìng le.", "vi": "Hôm nay người dễ chịu hơn nhiều, tôi đã dọn sạch phòng khách và ban công."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 9, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Đi mua áo sơ mi, quần và giày thể thao mới",
       "milestoneLabel": "Cột mốc HSK 2 #3 · Tổng hợp Bài 7–9",
       "passageZh": "下个月我要参加学校的汉语比赛，今天下午哥哥陪我去商店买新衣服。我先试了一件白色的衬衫和一条黑色的裤子，颜色很大方，大小也非常合适。哥哥喜欢蓝色和绿色，所以买了一双蓝色的运动鞋。结账的时候我们发现店里的东西今天特别便宜，一共才花了三百元！",
       "passagePinyin": "Xià gè yuè wǒ yào cānjiā xuéxiào de Hànyǔ bǐsài, jīntiān xiàwǔ gēge péi wǒ qù shāngdiàn mǎi xīn yīfu. Wǒ xiān shì le yí jiàn báisè de chènshān hé yì tiáo hēisè de kùzi, yánsè hěn dàfang, dàxiǎo yě fēicháng héshì. Gēge xǐhuan lánsè hé lǜsè, suǒyǐ mǎi le yì shuāng lánsè de yùndòngxié.",
       "referenceVi": "Tháng sau tôi sắp tham gia cuộc thi tiếng Hán của trường, chiều nay anh trai đi cùng tôi tới cửa hàng mua quần áo mới. Tôi thử trước một chiếc áo sơ mi màu trắng và một chiếc quần màu đen, màu sắc rất trang nhã, kích cỡ cũng vô cùng vừa vặn. Anh trai thích màu xanh dương và xanh lá nên đã mua một đôi giày thể thao màu xanh dương. Lúc thanh toán chúng tôi phát hiện đồ ở tiệm hôm nay đặc biệt rẻ, tổng cộng chỉ hết 300 tệ!",
       "keyPointsVi": ["Chuẩn bị thi tiếng Hán tháng sau nên đi mua quần áo mới cùng anh trai", "Thử áo sơ mi trắng và quần đen rất vừa vặn và trang nhã", "Anh trai thích màu xanh nên mua giày thể thao xanh dương; tổng hóa đơn chỉ hết 300 tệ"],
       "vocabFocus": ["试", "白色", "衬衫", "黑色", "裤子", "颜色", "合适", "蓝色", "绿色", "鞋"],
       "sentencePairs": [
         {"zh": "我试了一件白色的衬衫和一条黑色的裤子。", "pinyin": "Wǒ shì le yí jiàn báisè de chènshān hé yì tiáo hēisè de kùzi.", "vi": "Tôi mặc thử một chiếc áo sơ mi trắng và một chiếc quần đen."},
         {"zh": "颜色很大方，大小也非常合适。", "pinyin": "Yánsè hěn dàfang, dàxiǎo yě fēicháng héshì.", "vi": "Màu sắc rất trang nhã, kích cỡ cũng vô cùng vừa vặn."},
         {"zh": "哥哥喜欢蓝色，所以买了一双蓝色的鞋。", "pinyin": "Gēge xǐhuan lánsè, suǒyǐ mǎi le yì shuāng lánsè de xié.", "vi": "Anh trai thích màu xanh lam nên đã mua một đôi giày màu xanh lam."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 9, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 9),
     'ESSAY', 2, '{"topicVi":"Kể về một lần bạn đi mua sắm quần áo hoặc giày dép (bạn thích màu sắc nào, thử đồ ra sao, kích cỡ có vừa vặn không).","requiredWords":["颜色","红色","白色","黑色","蓝色","衬衫","裤子","鞋","试","合适"],"grammarHints":["Màu sắc + 的 + Danh từ","试一下 / 非常合适"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 9, 40),

    -- =========================================================================
    -- HSK 2 LESSON 10 (请客与餐厅)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Hôm nay tôi mời khách, mọi người đừng khách sáo, cứ gọi món thoải mái.","tokens":["随便点菜吧","今天我请客，","大家"],"pinyin":"Jīntiān wǒ qǐngkè, dàjiā suíbiàn diǎncài ba!","meaningVi":"Hôm nay tôi mời khách, mọi người cứ gọi món thoải mái nhé!"}'::jsonb, '["今天我请客大家随便点菜吧"]'::jsonb, '[]'::jsonb, 10, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Phục vụ ơi, xin vui lòng đưa tôi xem thực đơn.","tokens":["给我菜单","请","服务员，"],"pinyin":"Fúwùyuán, qǐng gěi wǒ càidān.","meaningVi":"Phục vụ ơi, làm ơn đưa tôi xem thực đơn."}'::jsonb, '["服务员请给我菜单"]'::jsonb, '[]'::jsonb, 10, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Món ăn hôm nay không mặn chút nào, rất ngon.","tokens":["也","一点儿","不咸","今天的菜"],"pinyin":"Jīntiān de cài yìdiǎnr yě bù xián.","meaningVi":"Món ăn hôm nay không mặn một chút nào cả."}'::jsonb, '["今天的菜一点儿也不咸"]'::jsonb, '[]'::jsonb, 10, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"工作了一上午没吃早饭，现在我觉得好____啊！","options":["饿","饱","甜","酸"],"pinyin":"Máng le yí shàngwǔ, xiànzài wǒ hǎo è a!","meaningVi":"Làm việc cả buổi sáng chưa ăn sáng, giờ tôi thấy đói quá!"}'::jsonb, '["饿"]'::jsonb, '[]'::jsonb, 10, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"请问，您要喝热茶、____还是冰啤酒？","options":["咖啡","菜单","服务员","请客"],"pinyin":"Qǐngwèn, nín yào hē rè chá, kāfēi háishi bīng píjiǔ?","meaningVi":"Xin hỏi ngài muốn uống trà nóng, cà phê hay bia lạnh ạ?"}'::jsonb, '["咖啡"]'::jsonb, '[]'::jsonb, 10, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'CLOZE', 1, '{"sentenceTemplate":"我吃了一碗米饭和两个包子，现在已经很____了。","options":["饱","饿","辣","咸"],"pinyin":"Wǒ chī le yì wǎn mǐfàn, xiànzài yǐjīng hěn bǎo le.","meaningVi":"Tôi ăn một bát cơm và hai cái bánh bao rồi, bây giờ đã rất no rồi."}'::jsonb, '["饱"]'::jsonb, '[]'::jsonb, 10, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'TRANSLATION', 1, '{"meaningVi":"Bạn thích ăn món ngọt hay là món cay?","pinyin":"Nǐ xǐhuan chī tián de háishi là de?"}'::jsonb, '["你喜欢吃甜的还是辣的","你喜欢吃甜的还是吃辣的"]'::jsonb, '[]'::jsonb, 10, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'TRANSLATION', 2, '{"meaningVi":"Món cá chua ngọt này làm ngon tuyệt, tôi rất thích.","pinyin":"Zhège suāntián yú zuò de zhēn hǎochī, wǒ hěn xǐhuan."}'::jsonb, '["这个酸甜鱼做得真好吃我很喜欢"]'::jsonb, '[]'::jsonb, 10, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"服务员，请给我菜单点菜。","pinyin":"Fúwùyuán, qǐng gěi wǒ càidān diǎncài.","meaningVi":"Phục vụ ơi, làm ơn cho tôi thực đơn gọi món.","highlightVocab":["服务员","菜单","点菜"]}'::jsonb, '["服务员请给我菜单点菜"]'::jsonb, '[]'::jsonb, 10, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"今天我请客，你喝咖啡还是啤酒？","pinyin":"Jīntiān wǒ qǐngkè, nǐ hē kāfēi háishi píjiǔ?","meaningVi":"Hôm nay tôi mời, bạn uống cà phê hay bia?","highlightVocab":["请客","咖啡","啤酒"]}'::jsonb, '["今天我请客你喝咖啡还是啤酒"]'::jsonb, '[]'::jsonb, 10, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 10),
     'ESSAY', 2, '{"topicVi":"Viết đoạn hội thoại hoặc đoạn văn kể về một bữa tiệc bạn mời bạn bè đi ăn nhà hàng (xem menu, gọi món, hương vị chua/cay/mặn/ngọt, cảm giác no nê vui vẻ).","requiredWords":["请客","服务员","菜单","点菜","甜","辣","咸","酸","饱","饿"],"grammarHints":["一点儿也不…","今天我请客"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 10, 40),

    -- =========================================================================
    -- HSK 2 LESSON 11 (工作与职场)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Giám đốc đang họp trong phòng họp, bạn đợi một lát nhé.","tokens":["请等一下","开会呢，","在会议室","经理"],"pinyin":"Jīnglǐ zài huìyìshì kāihuì ne, qǐng děng yíxià.","meaningVi":"Giám đốc đang họp trong phòng họp, xin đợi một chút."}'::jsonb, '["经理在会议室开会呢请等一下"]'::jsonb, '[]'::jsonb, 11, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi đã in xong tài liệu cuộc họp rồi.","tokens":["会议资料了","打印好","我已经"],"pinyin":"Wǒ yǐjīng dǎyìn hǎo huìyì zīliào le.","meaningVi":"Tôi đã in xong tài liệu cuộc họp rồi."}'::jsonb, '["我已经打印好会议资料了"]'::jsonb, '[]'::jsonb, 11, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Cảm ơn các đồng nghiệp luôn giúp đỡ tôi trong công việc.","tokens":["我的帮助","非常感谢","对","同事们"],"pinyin":"Fēicháng gǎnxiè tóngshìmen duì wǒ de bāngzhù.","meaningVi":"Vô cùng cảm ơn sự giúp đỡ của đồng nghiệp dành cho tôi."}'::jsonb, '["非常感谢同事们对我的帮助"]'::jsonb, '[]'::jsonb, 11, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"今天加班很晚才回家，大家工作都____了！","options":["辛苦","容易","邮件","打印"],"pinyin":"Jīntiān jiābān hěn wǎn, dàjiā dōu xīnkǔ le!","meaningVi":"Hôm nay tăng ca muộn mới về nhà, mọi người vất vả rồi!"}'::jsonb, '["辛苦"]'::jsonb, '[]'::jsonb, 11, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"我昨天晚上发给您的____，您看完了吗？","options":["邮件","老板","会议","办公室"],"pinyin":"Wǒ zuótiān wǎnshang fā gěi nín de yóujiàn, nín kànwán le ma?","meaningVi":"Email tối qua tôi gửi ngài, ngài đã xem xong chưa ạ?"}'::jsonb, '["邮件"]'::jsonb, '[]'::jsonb, 11, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'CLOZE', 1, '{"sentenceTemplate":"这件事情不太____，你能过来帮我一下忙吗？","options":["容易","辛苦","老板","开会"],"pinyin":"Zhè jiàn shìqing bú tài róngyì, nǐ néng lái bāng wǒ yíxià máng ma?","meaningVi":"Việc này không dễ lắm, bạn qua giúp tôi một tay được không?"}'::jsonb, '["容易"]'::jsonb, '[]'::jsonb, 11, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'TRANSLATION', 1, '{"meaningVi":"Sáng mai lúc chín giờ có một cuộc họp ở văn phòng.","pinyin":"Míngtiān shàngwǔ jiǔ diǎn zài bàngōngshì yǒu yí gè huìyì."}'::jsonb, '["明天上午九点在办公室有一个会议","明天早上九点办公室有一个会议"]'::jsonb, '[]'::jsonb, 11, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'TRANSLATION', 2, '{"meaningVi":"Ông chủ cảm ơn đồng nghiệp vì đã nhiệt tình giúp đỡ.","pinyin":"Lǎobǎn gǎnxiè tóngshìmen rèqíng de bāngzhù."}'::jsonb, '["老板感谢同事们热情的帮助","老板感谢同事热情的帮助"]'::jsonb, '[]'::jsonb, 11, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"同事们在办公室里认真工作。","pinyin":"Tóngshìmen zài bàngōngshì lǐ rènzhēn gōngzuò.","meaningVi":"Các đồng nghiệp làm việc chăm chỉ trong văn phòng.","highlightVocab":["同事","办公室"]}'::jsonb, '["同事们在办公室里认真工作"]'::jsonb, '[]'::jsonb, 11, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"经理开会前请我打印邮件。","pinyin":"Jīnglǐ kāihuì qián qǐng wǒ dǎyìn yóujiàn.","meaningVi":"Trước khi họp giám đốc nhờ tôi in email.","highlightVocab":["经理","开会","打印","邮件"]}'::jsonb, '["经理开会前请我打印邮件"]'::jsonb, '[]'::jsonb, 11, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 11),
     'ESSAY', 2, '{"topicVi":"Kể về một ngày bận rộn ở văn phòng hoặc lớp học nhóm (họp hành, in tài liệu, gửi email, nhận sự giúp đỡ từ đồng nghiệp/sếp).","requiredWords":["同事","老板","经理","办公室","开会","邮件","打印","帮忙","辛苦"],"grammarHints":["V + 完 / V + 好","帮 + Ai + 忙 / 帮助 + Ai"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 11, 40),

    -- =========================================================================
    -- HSK 2 LESSON 12 (兴趣与爱好) + MILESTONE #4
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi rất hứng thú với thư pháp và âm nhạc Trung Quốc.","tokens":["都很感兴趣","音乐和书法","中国","我对"],"pinyin":"Wǒ duì Zhōngguó yīnyuè hé shūfǎ dōu hěn gǎn xìngqù.","meaningVi":"Tôi đều rất hứng thú với âm nhạc và thư pháp Trung Quốc."}'::jsonb, '["我对中国音乐和书法都很感兴趣","我对中国书法和音乐都很感兴趣"]'::jsonb, '[]'::jsonb, 12, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Em gái nhảy múa đẹp vô cùng!","tokens":["非常好","跳舞","妹妹","跳得"],"pinyin":"Mèimei tiàowǔ tiào de fēicháng hǎo.","meaningVi":"Em gái nhảy múa đẹp vô cùng."}'::jsonb, '["妹妹跳舞跳得非常好"]'::jsonb, '[]'::jsonb, 12, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Cuối tuần đi leo núi hoặc câu cá đều rất thú vị.","tokens":["很有意思","或者钓鱼","去爬山","周末"],"pinyin":"Zhōumò qù páshān huòzhě diàoyú hěn yǒu yìsi.","meaningVi":"Cuối tuần đi leo núi hoặc câu cá đều rất thú vị."}'::jsonb, '["周末去爬山或者钓鱼很有意思"]'::jsonb, '[]'::jsonb, 12, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"晚饭以后我和家人常常去公园____半个小时。","options":["散步","钓鱼","画画","书法"],"pinyin":"Wǎnfàn yǐhòu wǒ hé jiārén chángcháng qù gōngyuán sànbù.","meaningVi":"Sau bữa tối tôi và gia đình thường đi dạo công viên nửa tiếng."}'::jsonb, '["散步"]'::jsonb, '[]'::jsonb, 12, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"我的业余____是听音乐和跟朋友一起聊天。","options":["爱好","爬山","跳舞","有意思"],"pinyin":"Wǒ de yèyú àihào shì tīng yīnyuè hé liáotiān.","meaningVi":"Sở thích lúc rảnh của tôi là nghe nhạc và trò chuyện với bạn bè."}'::jsonb, '["爱好"]'::jsonb, '[]'::jsonb, 12, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'CLOZE', 1, '{"sentenceTemplate":"这本讲述中国茶文化的小书非常____！","options":["有意思","书法","画画","音乐"],"pinyin":"Zhè běn shū fēicháng yǒu yìsi!","meaningVi":"Quyển sách nhỏ viết về văn hóa trà Trung Quốc này vô cùng thú vị!"}'::jsonb, '["有意思"]'::jsonb, '[]'::jsonb, 12, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'TRANSLATION', 1, '{"meaningVi":"Ông nội viết chữ thư pháp đẹp cực kỳ.","pinyin":"Yéye shūfǎ xiě de fēicháng hǎokàn."}'::jsonb, '["爷爷书法写得非常好看","爷爷写书法写得非常好看"]'::jsonb, '[]'::jsonb, 12, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'TRANSLATION', 2, '{"meaningVi":"Bạn có hứng thú với việc đi leo núi vào thứ Bảy không?","pinyin":"Nǐ duì zhōuliù qù páshān gǎn xìngqù ma?"}'::jsonb, '["你对周六去爬山感兴趣吗","你对星期六去爬山感兴趣吗"]'::jsonb, '[]'::jsonb, 12, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"我对中国书法和画画很感兴趣。","pinyin":"Wǒ duì Zhōngguó shūfǎ hé huàhuà hěn gǎn xìngqù.","meaningVi":"Tôi rất hứng thú với thư pháp và hội họa Trung Quốc.","highlightVocab":["书法","画画","感兴趣"]}'::jsonb, '["我对中国书法和画画很感兴趣"]'::jsonb, '[]'::jsonb, 12, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"她不仅喜欢听音乐，跳舞也跳得很好。","pinyin":"Tā bùjǐn xǐhuan tīng yīnyuè, tiàowǔ yě tiào de hěn hǎo.","meaningVi":"Cô ấy không những thích nghe nhạc mà nhảy múa cũng rất đẹp.","highlightVocab":["音乐","跳舞"]}'::jsonb, '["她不仅喜欢听音乐跳舞也跳得很好"]'::jsonb, '[]'::jsonb, 12, 26),

    -- HSK 2 Milestone #4 Reading Passages (Bài 10-12)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Bữa tối gắn kết đồng nghiệp sau giờ họp căng thẳng",
       "milestoneLabel": "Cột mốc HSK 2 #4 · Tổng hợp Bài 10–12",
       "passageZh": "今天办公室很忙，早上我和同事们准备了很久的会议资料，我负责打印文件，经理看完我的邮件以后非常满意。晚上开完会，大家都又累又饿，老板决定请客去一家有名的中餐厅吃饭。服务员拿来菜单，我们点了微辣的鱼和酸甜菜，一点儿也不咸，大家都吃饱了！大家喝着热茶聊天，工作虽然辛苦，但是有同事们的帮助，我觉得轻松多了。",
       "passagePinyin": "Jīntiān bàngōngshì hěn máng, zǎoshang wǒ hé tóngshìmen zhǔnbèi le hěn jiǔ de huìyì zīliào, wǒ fùzé dǎyìn wénjiàn, jīnglǐ kànwán wǒ de yóujiàn yǐhòu fēicháng mǎnyì. Wǎnshang kāiwán huì, dàjiā dōu yòu lèi yòu è, lǎobǎn juédìng qǐngkè qù yì jiā yǒumíng de Zhōngcāntīng chīfàn. Fúwùyuán nálái càidān, wǒmen diǎn le wēilà de yú hé suāntián cài, yìdiǎnr yě bù xián, dàjiā dōu chībǎo le!",
       "referenceVi": "Hôm nay văn phòng rất bận, buổi sáng tôi và đồng nghiệp đã chuẩn bị tài liệu họp rất lâu, tôi phụ trách in tài liệu, sau khi giám đốc xem xong email của tôi thì vô cùng hài lòng. Tối họp xong mọi người đều vừa mệt vừa đói, sếp quyết định mời khách đi ăn tại một nhà hàng Trung Quốc nổi tiếng. Phục vụ mang thực đơn tới, chúng tôi gọi món cá hơi cay và món chua ngọt, không mặn chút nào, mọi người đều ăn no nê! Mọi người vừa uống trà nóng vừa trò chuyện, công việc tuy vất vả nhưng nhờ sự giúp đỡ của đồng nghiệp nên tôi thấy nhẹ nhàng hơn nhiều.",
       "keyPointsVi": ["Buổi sáng bận chuẩn bị tài liệu họp, in ấn và gửi email cho giám đốc hài lòng", "Họp xong tối mọi người vừa mệt vừa đói, sếp khao đi ăn nhà hàng Trung Hoa", "Gọi món cá cay nhẹ và món chua ngọt không bị mặn, mọi người ăn no và trò chuyện vui vẻ"],
       "vocabFocus": ["办公室", "同事", "会议", "打印", "经理", "邮件", "饿", "老板", "请客", "服务员", "菜单", "辣", "酸", "咸", "饱", "聊天", "辛苦", "帮助"],
       "sentencePairs": [
         {"zh": "我负责打印文件，经理看完我的邮件以后很满意。", "pinyin": "Wǒ fùzé dǎyìn wénjiàn, jīnglǐ kànwán wǒ de yóujiàn yǐhòu hěn mǎnyì.", "vi": "Tôi phụ trách in tài liệu, giám đốc xem xong email của tôi rất hài lòng."},
         {"zh": "开完会以后大家又累又饿，老板请客去中餐厅点菜。", "pinyin": "Kāiwán huì yǐhòu dàjiā yòu lèi yòu è, lǎobǎn qǐngkè qù Zhōngcāntīng diǎncài.", "vi": "Họp xong mọi người vừa mệt vừa đói, sếp khao tới nhà hàng Trung Quốc gọi món."},
         {"zh": "饭菜不咸也不太辣，大家吃饱以后喝茶聊天，非常开心。", "pinyin": "Fàncài bù xián yě bú tài là, dàjiā chībǎo yǐhòu hē chá liáotiān, fēicháng kāixīn.", "vi": "Cơm món không mặn cũng không quá cay, ăn no xong mọi người uống trà trò chuyện rất vui."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 12, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Cuối tuần đầy màu sắc với sở thích âm nhạc, thư pháp & leo núi",
       "milestoneLabel": "Cột mốc HSK 2 #4 · Tổng hợp Bài 10–12",
       "passageZh": "每个人都有自己的兴趣和爱好。我爷爷每天早上吃饱早饭以后喜欢去公园散步，有空的时候还练毛笔书法，他写的字特别好看！我妹妹对音乐和跳舞很感兴趣，每天都在家练习，跳得越来越好了。而我呢，我觉得星期六天气晴朗的时候去爬山、画画或者跟叔叔去河边钓鱼很有意思，在大自然里喝一杯咖啡，让人觉得生活真美好！",
       "passagePinyin": "Měi gè rén dōu yǒu zìjǐ de xìngqù hé àihào. Wǒ yéye měitiān zǎoshang chībǎo zǎofàn yǐhòu xǐhuan qù gōngyuán sànbù, yǒukòng de shíhou hái liàn máobǐ shūfǎ, tā xiě de zì tèbié hǎokàn! Wǒ mèimei duì yīnyuè hé tiàowǔ hěn gǎn xìngqù, tiào de yuèláiyuè hǎo le. Ér wǒ ne, wǒ juéde xīngqīliù qù páshān, huàhuà huòzhě qù hébiān diàoyú hěn yǒu yìsi.",
       "referenceVi": "Mỗi người đều có hứng thú và sở thích riêng. Ông nội tôi mỗi sáng ăn no bữa sáng xong thích đi dạo ở công viên, lúc rảnh còn luyện thư pháp bút lông, chữ ông viết đặc biệt đẹp! Em gái tôi rất hứng thú với âm nhạc và khiêu vũ, ngày nào cũng luyện ở nhà, nhảy càng ngày càng đẹp. Còn tôi thì thấy thứ Bảy khi trời nắng đẹp đi leo núi, vẽ tranh hoặc đi câu cá bên sông cùng chú rất thú vị, nhâm nhi một ly cà phê giữa thiên nhiên khiến ta cảm thấy cuộc sống thật tươi đẹp!",
       "keyPointsVi": ["Ông nội sau bữa sáng thích đi dạo công viên và viết thư pháp bút lông rất đẹp", "Em gái hứng thú với âm nhạc và khiêu vũ, nhảy ngày càng đẹp", "Người viết thích cuối tuần nắng đẹp đi leo núi, vẽ tranh hoặc câu cá và uống cà phê"],
       "vocabFocus": ["兴趣", "爱好", "散步", "书法", "音乐", "跳舞", "感兴趣", "爬山", "画画", "钓鱼", "有意思", "咖啡"],
       "sentencePairs": [
         {"zh": "每个人都有自己的兴趣和爱好，爷爷喜欢散步和练书法。", "pinyin": "Měi gè rén dōu yǒu zìjǐ de xìngqù hé àihào, yéye xǐhuan sànbù hé liàn shūfǎ.", "vi": "Mỗi người đều có hứng thú và sở thích riêng, ông nội thích đi dạo và luyện thư pháp."},
         {"zh": "妹妹对音乐和跳舞很感兴趣，跳舞跳得越来越好了。", "pinyin": "Mèimei duì yīnyuè hé tiàowǔ hěn gǎn xìngqù, tiàowǔ tiào de yuèláiyuè hǎo le.", "vi": "Em gái rất hứng thú với âm nhạc và khiêu vũ, nhảy càng lúc càng đẹp."},
         {"zh": "周末去爬山、画画或者去河边钓鱼非常有意思。", "pinyin": "Zhōumò qù páshān, huàhuà huòzhě qù hébiān diàoyú fēicháng yǒu yìsi.", "vi": "Cuối tuần đi leo núi, vẽ tranh hoặc đi câu cá bên sông vô cùng thú vị."}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 12, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 12),
     'ESSAY', 2, '{"topicVi":"Giới thiệu sở thích của bản thân và các thành viên trong nhà, sử dụng cấu trúc V + 得 + 很… và 对…感兴趣.","requiredWords":["兴趣","爱好","音乐","跳舞","画画","书法","散步","爬山","有意思","感兴趣"],"grammarHints":["V + O + V + 得 + 很好","对…很感兴趣"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 12, 40),

    -- =========================================================================
    -- HSK 2 LESSON 13 (表达与沟通)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin hãy cho tôi biết thời gian họp ngày mai.","tokens":["明天开会的时间","请","告诉我"],"pinyin":"Qǐng gàosu wǒ míngtiān kāihuì de shíjiān.","meaningVi":"Xin cho tôi biết thời gian họp ngày mai."}'::jsonb, '["请告诉我明天开会的时间"]'::jsonb, '[]'::jsonb, 13, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Thầy giáo giải thích điểm ngữ pháp này vô cùng rõ ràng.","tokens":["解释得非常清楚","把这个语法点","老师"],"pinyin":"Lǎoshī bǎ zhège yǔfǎdiǎn jiěshì de fēicháng qīngchu.","meaningVi":"Thầy giáo giải thích điểm ngữ pháp này vô cùng rõ ràng."}'::jsonb, '["老师把这个语法点解释得非常清楚"]'::jsonb, '[]'::jsonb, 13, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi muốn mời bạn cuối tuần tới nhà tôi làm khách.","tokens":["来我家做客","周末","你","我想邀请"],"pinyin":"Wǒ xiǎng yāoqǐng nǐ zhōumò lái wǒ jiā zuòkè.","meaningVi":"Tôi muốn mời bạn cuối tuần tới nhà tôi chơi."}'::jsonb, '["我想邀请你周末来我家做客"]'::jsonb, '[]'::jsonb, 13, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"刚才外边太吵，____太小了，我没听清楚。","options":["声音","意思","建议","介绍"],"pinyin":"Gāngcái shēngyīn tài xiǎo le, wǒ méi tīng qīngchu.","meaningVi":"Vừa nãy bên ngoài ồn quá, giọng nhỏ quá tôi nghe chưa rõ."}'::jsonb, '["声音"]'::jsonb, '[]'::jsonb, 13, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"你的____非常好，我完全同意！","options":["建议","拒绝","回答","声音"],"pinyin":"Nǐ de jiànyì fēicháng hǎo, wǒ wánquán tóngyì!","meaningVi":"Đề xuất của bạn rất hay, tôi hoàn toàn đồng ý!"}'::jsonb, '["建议"]'::jsonb, '[]'::jsonb, 13, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'CLOZE', 1, '{"sentenceTemplate":"老师问这个问题以后，很多同学都____得很对。","options":["回答","拒绝","介绍","明白"],"pinyin":"Hěn duō tóngxué dōu huídá de hěn duì.","meaningVi":"Sau khi thầy hỏi câu này, nhiều bạn học đều trả lời rất đúng."}'::jsonb, '["回答"]'::jsonb, '[]'::jsonb, 13, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'TRANSLATION', 1, '{"meaningVi":"Xin mời bạn giới thiệu ngắn gọn một chút về gia đình mình.","pinyin":"Qǐng nǐ jiǎndān jièshào yíxià nǐ de jiārén ba."}'::jsonb, '["请你简单介绍一下你的家人吧","请你介绍一下你的家人"]'::jsonb, '[]'::jsonb, 13, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'TRANSLATION', 2, '{"meaningVi":"Tôi hoàn toàn hiểu ý của bạn rồi, đừng ngại từ chối nhé.","pinyin":"Wǒ wánquán míngbai nǐ de yìsi le, búyòng bù hǎoyìsi jùjué."}'::jsonb, '["我完全明白你的意思了不用不好意思拒绝"]'::jsonb, '[]'::jsonb, 13, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"请再说一遍，我刚才没听清楚。","pinyin":"Qǐng zài shuō yí biàn, wǒ gāngcái méi tīng qīngchu.","meaningVi":"Xin nói lại một lượt, vừa nãy tôi nghe chưa rõ.","highlightVocab":["清楚"]}'::jsonb, '["请再说一遍我刚才没听清楚"]'::jsonb, '[]'::jsonb, 13, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"大家都同意她的好建议。","pinyin":"Dàjiā dōu tóngyì tā de hǎo jiànyì.","meaningVi":"Mọi người đều đồng ý với đề xuất hay của cô ấy.","highlightVocab":["同意","建议"]}'::jsonb, '["大家都同意她的好建议"]'::jsonb, '[]'::jsonb, 13, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 13),
     'ESSAY', 2, '{"topicVi":"Viết đoạn kể về một lần bạn mời bạn mới tới nhà hoặc thuyết trình trước lớp (giới thiệu, trả lời câu hỏi, giải thích ý nghĩa rõ ràng).","requiredWords":["告诉","回答","解释","介绍","邀请","同意","建议","意思","明白","清楚"],"grammarHints":["让/请/邀请 + B + V","V + 得 + 很清楚"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 13, 40),

    -- =========================================================================
    -- HSK 2 LESSON 14 (时间与顺序)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Bài hát này tôi đã nghe đi nghe lại rất nhiều lượt rồi.","tokens":["很多遍了","听过","我","这首歌"],"pinyin":"Zhè shǒu gē wǒ tīngguo hěn duō biàn le.","meaningVi":"Bài hát này tôi đã nghe rất nhiều lượt rồi."}'::jsonb, '["这首歌我听过很多遍了","我听过这首歌很多遍了"]'::jsonb, '[]'::jsonb, 14, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tìm nửa tiếng đồng hồ, cuối cùng chúng tôi cũng tìm thấy ga tàu điện ngầm.","tokens":["找到地铁站了","终于","我们","找了半个小时，"],"pinyin":"Zhǎo le bàn gè xiǎoshí, wǒmen zhōngyú zhǎodào dìtiězhàn le.","meaningVi":"Tìm nửa tiếng đồng hồ, cuối cùng chúng tôi cũng tìm thấy ga tàu điện ngầm."}'::jsonb, '["找了半个小时我们终于找到地铁站了"]'::jsonb, '[]'::jsonb, 14, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Anh ấy 6 giờ rưỡi sáng đã tới văn phòng làm việc rồi.","tokens":["就到办公室工作了","六点半","他早上"],"pinyin":"Tā zǎoshang liù diǎn bàn jiù dào bàngōngshì gōngzuò le.","meaningVi":"Anh ấy 6 giờ rưỡi sáng đã tới văn phòng làm việc rồi."}'::jsonb, '["他早上六点半就到办公室工作了"]'::jsonb, '[]'::jsonb, 14, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"今天晚上你想吃米饭____吃面条儿？","options":["还是","或者","突然","终于"],"pinyin":"Jīntiān wǎnshang nǐ xiǎng chī mǐfàn háishi chī miàntiáor?","meaningVi":"Tối nay bạn muốn ăn cơm hay ăn mì sợi?"}'::jsonb, '["还是"]'::jsonb, '[]'::jsonb, 14, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"早上本来是晴天，中午____刮风下雨了！","options":["突然","经常","总是","或者"],"pinyin":"Zǎoshang běnlái shì qíngtiān, zhōngwǔ tūrán guā fēng xià yǔ le!","meaningVi":"Sáng vốn đang nắng đẹp, trưa đột nhiên nổi gió đổ mưa!"}'::jsonb, '["突然"]'::jsonb, '[]'::jsonb, 14, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'CLOZE', 1, '{"sentenceTemplate":"你先坐一下，水____就烧好了！","options":["马上","或者","次","遍"],"pinyin":"Nǐ xiān zuò yíxià, shuǐ mǎshàng jiù shāo hǎo le!","meaningVi":"Bạn ngồi một lát đi, nước sắp đun sôi ngay bây giờ đấy!"}'::jsonb, '["马上"]'::jsonb, '[]'::jsonb, 14, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'TRANSLATION', 1, '{"meaningVi":"Tôi tổng cộng từng đi Bắc Kinh ba lần rồi.","pinyin":"Wǒ yígòng qùguo sān cì Běijīng le."}'::jsonb, '["我一共去过三次北京了","我一共去过北京三次了"]'::jsonb, '[]'::jsonb, 14, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'TRANSLATION', 2, '{"meaningVi":"Cuối tuần tôi thỉnh thoảng đi bơi, hoặc ở nhà luyện thư pháp.","pinyin":"Zhōumò wǒ yǒu shíhou qù yóuyǒng, huòzhě zài jiā liàn shūfǎ."}'::jsonb, '["周末我有时候去游泳或者在家练书法"]'::jsonb, '[]'::jsonb, 14, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"老师经常问我们问题，我们立刻回答。","pinyin":"Lǎoshī jīngcháng wèn wǒmen wèntí, wǒmen lìkè huídá.","meaningVi":"Thầy giáo thường xuyên hỏi chúng tôi câu hỏi, chúng tôi lập tức trả lời.","highlightVocab":["经常","立刻"]}'::jsonb, '["老师经常问我们问题我们立刻回答"]'::jsonb, '[]'::jsonb, 14, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"下课以后我总是先复习一遍课文。","pinyin":"Xiàkè yǐhòu wǒ zǒngshì xiān fùxí yí biàn kèwén.","meaningVi":"Sau khi tan học tôi luôn ôn lại một lượt bài khóa trước.","highlightVocab":["总是","遍"]}'::jsonb, '["下课以后我总是先复习一遍课文"]'::jsonb, '[]'::jsonb, 14, 26),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 14),
     'ESSAY', 2, '{"topicVi":"Kể lại thói quen sinh hoạt hằng tuần của bạn và một lần có chuyện bất ngờ xảy ra nhưng cuối cùng cũng giải quyết ổn thỏa.","requiredWords":["次","遍","马上","突然","经常","总是","有时候","终于","还是","或者"],"grammarHints":["A 还是 B？ / A 或者 B。","…就…"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 14, 40),

    -- =========================================================================
    -- HSK 2 LESSON 15 (梦想与未来) + MILESTONE #5 (TỔNG KẾT FULL HSK 2)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tuy chữ Hán hơi nhiều nhưng lại rất có ý nghĩa.","tokens":["很有意思","有点儿多，但是","虽然汉字"],"pinyin":"Suīrán Hànzì yǒudiǎnr duō, dànshì hěn yǒu yìsi.","meaningVi":"Tuy chữ Hán hơi nhiều nhưng rất thú vị."}'::jsonb, '["虽然汉字有点儿多但是很有意思"]'::jsonb, '[]'::jsonb, 15, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Chỉ cần mỗi ngày nỗ lực luyện tập, bạn nhất định sẽ thành công.","tokens":["一定会成功","每天努力练习，","你就","只要"],"pinyin":"Zhǐyào měitiān nǔlì liànxí, nǐ jiù yídìng huì chénggōng.","meaningVi":"Chỉ cần mỗi ngày nỗ lực luyện tập thì bạn nhất định sẽ thành công."}'::jsonb, '["只要每天努力练习你就一定会成功"]'::jsonb, '[]'::jsonb, 15, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Cô ấy không những nói tiếng Trung giỏi mà viết chữ Hán cũng rất đẹp.","tokens":["汉字也写得很好看","说得很好，而且","她不仅中文"],"pinyin":"Tā bùjǐn Zhōngwén shuō de hěn hǎo, érqiě Hànzì yě xiě de hěn hǎokàn.","meaningVi":"Cô ấy không những nói tiếng Trung giỏi mà chữ Hán cũng viết rất đẹp."}'::jsonb, '["她不仅中文说得很好而且汉字也写得很好看"]'::jsonb, '[]'::jsonb, 15, 3),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"____明天是晴天，我们就一起骑自行车去旅游！","options":["如果","虽然","不仅","而且"],"pinyin":"Rúguǒ míngtiān shì qíngtiān, wǒmen jiù qí zìxíngchē qù lǚyóu!","meaningVi":"Nếu ngày mai trời nắng đẹp, chúng ta sẽ cùng đạp xe đi du lịch!"}'::jsonb, '["如果"]'::jsonb, '[]'::jsonb, 15, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"天阴了，下午____会下大雨，最好带把伞。","options":["可能","一定","梦想","虽然"],"pinyin":"Tiān yīn le, xiàwǔ kěnéng huì xià dà yǔ.","meaningVi":"Trời âm u rồi, buổi chiều có lẽ sẽ mưa to, tốt nhất mang chiếc ô."}'::jsonb, '["可能"]'::jsonb, '[]'::jsonb, 15, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'CLOZE', 1, '{"sentenceTemplate":"为了实现自己的____，他每天早上六点就起床读书。","options":["梦想","而且","如果","可能"],"pinyin":"Wèile shíxiàn zìjǐ de mèngxiǎng, tā měitiān liù diǎn jiù qǐchuáng.","meaningVi":"Để thực hiện ước mơ của bản thân, sáng nào cậu ấy cũng 6 giờ đã dậy đọc sách."}'::jsonb, '["梦想"]'::jsonb, '[]'::jsonb, 15, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'TRANSLATION', 1, '{"meaningVi":"Nhà hàng này món ăn không những ngon mà giá cả cũng rẻ nữa.","pinyin":"Zhè jiā cāntīng de cài bùjǐn hǎochī, érqiě jiàgé yě piányi."}'::jsonb, '["这家餐厅的菜不仅好吃而且价格也便宜","这家餐厅的菜不仅好吃而且很便宜"]'::jsonb, '[]'::jsonb, 15, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'TRANSLATION', 2, '{"meaningVi":"Chỉ cần không bỏ cuộc và cố gắng mỗi ngày, tương lai nhất định sẽ tươi sáng.","pinyin":"Zhǐyào tiāntiān nǔlì, wèilái yídìng huì chénggōng."}'::jsonb, '["只要天天努力未来一定会成功","只要每天努力未来一定会成功"]'::jsonb, '[]'::jsonb, 15, 21),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'SENTENCE_WRITE', 1, '{"sentenceZh":"虽然很辛苦，但是我们一定会成功。","pinyin":"Suīrán hěn xīnkǔ, dànshì wǒmen yídìng huì chénggōng.","meaningVi":"Tuy rất vất vả nhưng chúng ta nhất định sẽ thành công.","highlightVocab":["虽然","但是","一定","成功"]}'::jsonb, '["虽然很辛苦但是我们一定会成功"]'::jsonb, '[]'::jsonb, 15, 25),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'SENTENCE_WRITE', 2, '{"sentenceZh":"如果努力学习，未来的梦想就能实现。","pinyin":"Rúguǒ nǔlì xuéxí, wèilái de mèngxiǎng jiù néng shíxiàn.","meaningVi":"Nếu nỗ lực học tập, ước mơ tương lai sẽ có thể thành hiện thực.","highlightVocab":["如果","努力","未来","梦想"]}'::jsonb, '["如果努力学习未来的梦想就能实现"]'::jsonb, '[]'::jsonb, 15, 26),

    -- HSK 2 Milestone #5 Reading Passages (Bài 13-15 · Tổng kết Full HSK 2)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 1: Buổi thuyết trình tiếng Trung & Lời mời bất ngờ",
       "milestoneLabel": "Tổng kết Full HSK 2 #5 · Bài 13–15",
       "passageZh": "昨天老师让我给新同学介绍学汉语的方法。一开始我有点儿紧张，声音太小，坐在后面的同学没听清楚。我立刻调整过来，把每个字和语法点的意思解释得清清楚楚，回答了大家很多问题，大家听完都完全明白了！下课以后，班长突然邀请我下个月代表学校去参加中文演讲比赛。虽然只有三周准备时间，但是大家都同意我能行，所以我也立刻答应了！",
       "passagePinyin": "Zuótiān lǎoshī ràng wǒ gěi xīn tóngxué jièshào xué Hànyǔ de fāngfǎ. Yì kāishǐ wǒ yǒudiǎnr jǐnzhāng, shēngyīn tài xiǎo, zuò zài hòumiàn de tóngxué méi tīng qīngchu. Wǒ lìkè tiáozhěng guòlái, bǎ měi gè zì de yìsi jiěshì de qīngqīngchǔchǔ, huídá le dàjiā hěn duō wèntí. Xiàkè yǐhòu, bānzhǎng tūrán yāoqǐng wǒ cānjiā bǐsài. Suīrán shíjiān duǎn, dànshì dàjiā dōu tóngyì wǒ néng xíng!",
       "referenceVi": "Hôm qua thầy giáo bảo tôi giới thiệu phương pháp học tiếng Hán cho các bạn mới. Ban đầu tôi hơi căng thẳng, giọng nói quá nhỏ nên các bạn ngồi phía sau nghe chưa rõ. Tôi lập tức điều chỉnh lại, giải thích cặn kẽ rõ ràng ý nghĩa từng chữ và điểm ngữ pháp, trả lời rất nhiều câu hỏi của mọi người, nghe xong ai cũng hoàn toàn hiểu! Sau khi tan học, lớp trưởng đột nhiên mời tôi tháng sau đại diện trường tham gia cuộc thi hùng biện tiếng Trung. Tuy thời gian chuẩn bị chỉ có ba tuần, nhưng mọi người đều đồng ý là tôi làm được nên tôi cũng lập tức nhận lời!",
       "keyPointsVi": ["Thầy bảo giới thiệu cách học tiếng Hán; ban đầu giọng nhỏ phía sau nghe chưa rõ", "Điều chỉnh ngay, giải thích cặn kẽ và trả lời câu hỏi giúp mọi người hiểu hết", "Tan học lớp trưởng mời đi thi hùng biện; tuy ít thời gian nhưng tự tin nhận lời"],
       "vocabFocus": ["介绍", "声音", "清楚", "立刻", "意思", "解释", "回答", "明白", "突然", "邀请", "虽然", "但是", "同意"],
       "sentencePairs": [
         {"zh": "一开始声音太小，后面的同学没听清楚，我立刻放大声音。", "pinyin": "Yì kāishǐ shēngyīn tài xiǎo, hòumiàn de tóngxué méi tīng qīngchu, wǒ lìkè fàngdà shēngyīn.", "vi": "Ban đầu giọng nhỏ quá, bạn ngồi sau nghe chưa rõ, tôi lập tức nói to hơn."},
         {"zh": "我把每个问题解释得很清楚，大家听完都明白了。", "pinyin": "Wǒ bǎ měi gè wèntí jiěshì de hěn qīngchu, dàjiā tīngwán dōu míngbai le.", "vi": "Tôi giải thích từng câu hỏi rất rõ ràng, mọi người nghe xong đều hiểu rồi."},
         {"zh": "虽然只有三周准备，但是我相信努力就一定会成功！", "pinyin": "Suīrán zhǐyǒu sān zhōu zhǔnbèi, dànshì wǒ xiāngxìn nǔlì jiù yídìng huì chénggōng!", "vi": "Tuy chỉ có ba tuần chuẩn bị nhưng tôi tin nỗ lực thì nhất định sẽ thành công!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 15, 30),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Hành trình chinh phục HSK 2 & Ước mơ tương lai",
       "milestoneLabel": "Tổng kết Full HSK 2 #5 · Bài 13–15",
       "passageZh": "今天我们终于学完了 HSK 2 的全部十五课！这几个月来，我每天经常写汉字、听录音，一篇文章甚至认真读过五六遍。学习中文不仅让我认识了很多中国朋友，而且让我对未来的工作充满了信心。虽然前方的路可能还有难关，但是我相信只要我们每天坚持努力，不忘记自己的梦想，就一定能够继续通过 HSK 3，一步步走向成功！",
       "passagePinyin": "Jīntiān wǒmen zhōngyú xuéwán le HSK 2 de quánbù shíwǔ kè! Zhè jǐ gè yuè lái, wǒ měitiān jīngcháng xiě Hànzì, tīng lùyīn, yì piān wénzhāng shènzhì rènzhēn dúguo wǔ liù biàn. Xuéxí Zhōngwén bùjǐn ràng wǒ rènshi le hěn duō Zhōngguó péngyou, érqiě ràng wǒ duì wèilái de gōngzuò chōngmǎn le xìnxīn. Suīrán qiánfāng de lù kěnéng hái yǒu nánguān, dànshì wǒmen zhǐyào měitiān jiānchí nǔlì, bú wàngjì zìjǐ de mèngxiǎng, jiù yídìng nénggòu chénggōng!",
       "referenceVi": "Hôm nay cuối cùng chúng ta cũng đã học xong toàn bộ 15 bài của HSK 2! Mấy tháng qua, ngày nào tôi cũng thường xuyên viết chữ Hán, nghe ghi âm, một bài văn thậm chí đọc nghiêm túc qua năm sáu lượt. Học tiếng Trung không những giúp tôi quen biết nhiều bạn Trung Quốc mà còn giúp tôi tràn đầy tự tin cho công việc tương lai. Tuy con đường phía trước có thể vẫn còn thử thách, nhưng tôi tin chỉ cần chúng ta mỗi ngày kiên trì nỗ lực, không quên ước mơ của mình thì nhất định sẽ tiếp tục vượt qua HSK 3, từng bước đi tới thành công!",
       "keyPointsVi": ["Cuối cùng đã hoàn thành toàn bộ 15 bài HSK 2, chăm chỉ đọc đi đọc lại 5-6 lượt", "Học tiếng Trung không những thêm bạn mà còn tăng tự tin cho tương lai", "Chỉ cần không quên ước mơ và nỗ lực mỗi ngày thì nhất định sẽ thành công ở HSK 3"],
       "vocabFocus": ["终于", "经常", "遍", "不仅", "而且", "未来", "虽然", "但是", "可能", "只要", "努力", "梦想", "一定", "成功"],
       "sentencePairs": [
         {"zh": "今天我们终于学完了 HSK 2 的十五课，我经常读很多遍！", "pinyin": "Jīntiān wǒmen zhōngyú xuéwán le HSK 2 de shíwǔ kè, wǒ jīngcháng dú hěn duō biàn!", "vi": "Hôm nay cuối cùng chúng ta cũng học xong 15 bài HSK 2, tôi thường xuyên đọc rất nhiều lượt!"},
         {"zh": "学中文不仅让我交到朋友，而且对未来很有帮助。", "pinyin": "Xué Zhōngwén bùjǐn ràng wǒ jiāodào péngyou, érqiě duì wèilái hěn yǒu bāngzhù.", "vi": "Học tiếng Trung không những giúp tôi kết bạn mà còn rất có ích cho tương lai."},
         {"zh": "只要坚持努力不放弃梦想，我们一定会成功！", "pinyin": "Zhǐyào jiānchí nǔlì bú fàngqì mèngxiǎng, wǒmen yídìng huì chénggōng!", "vi": "Chỉ cần kiên trì nỗ lực không từ bỏ ước mơ, chúng ta nhất định sẽ thành công!"}
       ]
     }'::jsonb, '[]'::jsonb, '[]'::jsonb, 15, 31),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HSK2_V3' AND l.lesson_number = 15),
     'ESSAY', 3, '{"topicVi":"Bài viết tổng kết HSK 2 (6–8 câu): Chia sẻ hành trình học tiếng Hán của bạn, những khó khăn đã vượt qua và ước mơ trong tương lai (dùng các cặp liên từ 虽然…但是…, 不仅…而且…, 如果…就…, 只要…就…).","requiredWords":["虽然","但是","如果","不仅","而且","只要","一定","努力","梦想","未来","成功"],"grammarHints":["虽然…但是…","不仅…而且…","只要…就一定…"]}'::jsonb, '[]'::jsonb, '[]'::jsonb, 15, 40);
