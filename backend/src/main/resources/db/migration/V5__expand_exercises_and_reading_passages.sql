-- V5: Expand sentence exercises (5 REORDER, 3 CLOZE, 3 TRANSLATION per lesson)
-- and add cumulative Chinese -> Vietnamese PASSAGE_TRANSLATION milestones every 3 lessons (Lessons 3 & 6).
-- Every single Hanzi character in Lesson N strictly belongs to Lessons 1..N of HANYU_1A.

ALTER TABLE exercises DROP CONSTRAINT IF EXISTS exercises_type_check;
ALTER TABLE exercises ADD CONSTRAINT exercises_type_check
    CHECK (type IN (
        'REORDER',
        'CLOZE',
        'CONFUSABLE_PICK',
        'RADICAL_BUILD',
        'DICTATION',
        'TRANSLATION',
        'SENTENCE_WRITE',
        'PASSAGE_TRANSLATION',
        'ESSAY'
    ));

-- Replace sentence drill items for HANYU_1A Lessons 1-6 while keeping SENTENCE_WRITE and ESSAY intact
DELETE FROM exercises
WHERE lesson_id IN (
    SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id
    WHERE c.code = 'HANYU_1A' AND l.lesson_number BETWEEN 1 AND 6
)
AND type IN ('REORDER', 'CLOZE', 'TRANSLATION', 'PASSAGE_TRANSLATION');

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
VALUES
    -- =========================================================================
    -- LESSON 1 (Allowed: 我 你 好 吗 很 不 忙 谢) -> 5 REORDER, 3 CLOZE, 3 TRANSLATION
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi thăm sức khỏe","tokens":["吗","好","你"],"pinyin":"Nǐ hǎo ma?","meaningVi":"Bạn khỏe không?"}'::jsonb, '["你好吗"]'::jsonb, '[]'::jsonb, 1, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Tôi rất khỏe, không bận.","tokens":["不","很","我","忙","好"],"pinyin":"Wǒ hěn hǎo, bù máng.","meaningVi":"Tôi rất khỏe, không bận."}'::jsonb, '["我很好不忙","我不忙很好"]'::jsonb, '[]'::jsonb, 1, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Cảm ơn bạn, tôi rất khỏe.","tokens":["谢谢","很","你","好","我"],"pinyin":"Xièxie nǐ, wǒ hěn hǎo.","meaningVi":"Cảm ơn bạn, tôi rất khỏe."}'::jsonb, '["谢谢你我很好","我很好谢谢你"]'::jsonb, '[]'::jsonb, 1, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi thăm công việc","tokens":["忙","吗","你"],"pinyin":"Nǐ máng ma?","meaningVi":"Bạn bận không?"}'::jsonb, '["你忙吗"]'::jsonb, '[]'::jsonb, 1, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi phủ định: Bạn không bận sao?","tokens":["忙","不","吗","你"],"pinyin":"Nǐ bù máng ma?","meaningVi":"Bạn không bận à?"}'::jsonb, '["你不忙吗"]'::jsonb, '[]'::jsonb, 1, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"我____忙，谢谢你！","options":["不","吗","你","好"],"pinyin":"Wǒ bù máng, xièxie nǐ!","meaningVi":"Tôi không bận, cảm ơn bạn!"}'::jsonb, '["不","很"]'::jsonb, '[]'::jsonb, 1, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"你好____？我很好！","options":["吗","忙","不","谢"],"pinyin":"Nǐ hǎo ma? Wǒ hěn hǎo!","meaningVi":"Bạn khỏe không? Tôi rất khỏe!"}'::jsonb, '["吗"]'::jsonb, '[]'::jsonb, 1, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'CLOZE', 1, '{"sentenceTemplate":"我____好，谢谢你！","options":["很","吗","不","你"],"pinyin":"Wǒ hěn hǎo, xièxie nǐ!","meaningVi":"Tôi rất khỏe, cảm ơn bạn!"}'::jsonb, '["很"]'::jsonb, '[]'::jsonb, 1, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'TRANSLATION', 1, '{"meaningVi":"Bạn bận không? Tôi không bận.","pinyin":"Nǐ máng ma? Wǒ bù máng."}'::jsonb, '["你忙吗我不忙"]'::jsonb, '[]'::jsonb, 1, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'TRANSLATION', 1, '{"meaningVi":"Xin chào! Tôi rất khỏe, cảm ơn bạn.","pinyin":"Nǐ hǎo! Wǒ hěn hǎo, xièxie nǐ."}'::jsonb, '["你好我很好谢谢你","我很好谢谢你"]'::jsonb, '[]'::jsonb, 1, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1),
     'TRANSLATION', 1, '{"meaningVi":"Bạn rất bận phải không?","pinyin":"Nǐ hěn máng ma?"}'::jsonb, '["你很忙吗","你忙吗"]'::jsonb, '[]'::jsonb, 1, 22),

    -- =========================================================================
    -- LESSON 2 (+ 请 问 贵 姓 叫 什 么 名 字 他 再 见)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi họ lịch sự","tokens":["贵姓","你","请问"],"pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi quý danh của bạn là gì?"}'::jsonb, '["请问你贵姓"]'::jsonb, '[]'::jsonb, 2, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi tên người thứ ba","tokens":["名字","叫","什么","他"],"pinyin":"Tā jiào shénme míngzi?","meaningVi":"Anh ấy tên là gì?"}'::jsonb, '["他叫什么名字"]'::jsonb, '[]'::jsonb, 2, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi họ của anh ấy","tokens":["什么","请问","姓","他"],"pinyin":"Qǐngwèn, tā xìng shénme?","meaningVi":"Xin hỏi anh ấy họ gì?"}'::jsonb, '["请问他姓什么"]'::jsonb, '[]'::jsonb, 2, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu cảm ơn và tạm biệt","tokens":["再见","谢谢","你"],"pinyin":"Xièxie nǐ, zàijiàn!","meaningVi":"Cảm ơn bạn, tạm biệt!"}'::jsonb, '["谢谢你再见"]'::jsonb, '[]'::jsonb, 2, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Xin hỏi anh ấy rất bận phải không?","tokens":["吗","他","请问","很忙"],"pinyin":"Qǐngwèn, tā hěn máng ma?","meaningVi":"Xin hỏi anh ấy có rất bận không?"}'::jsonb, '["请问他很忙吗"]'::jsonb, '[]'::jsonb, 2, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"请问，你____什么名字？","options":["叫","贵姓","吗","再见"],"pinyin":"Qǐngwèn, nǐ jiào shénme míngzi?","meaningVi":"Xin hỏi bạn tên là gì?"}'::jsonb, '["叫"]'::jsonb, '[]'::jsonb, 2, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"请问，你____？","options":["贵姓","什么","再见","名字"],"pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi quý danh của bạn là gì?"}'::jsonb, '["贵姓"]'::jsonb, '[]'::jsonb, 2, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'CLOZE', 1, '{"sentenceTemplate":"他叫____名字？","options":["什么","贵姓","吗","好"],"pinyin":"Tā jiào shénme míngzi?","meaningVi":"Anh ấy tên là gì?"}'::jsonb, '["什么"]'::jsonb, '[]'::jsonb, 2, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'TRANSLATION', 1, '{"meaningVi":"Xin hỏi bạn họ gì?","pinyin":"Qǐngwèn, nǐ xìng shénme?"}'::jsonb, '["请问你姓什么","请问你贵姓"]'::jsonb, '[]'::jsonb, 2, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'TRANSLATION', 1, '{"meaningVi":"Anh ấy tên là gì?","pinyin":"Tā jiào shénme míngzi?"}'::jsonb, '["他叫什么名字","他叫什么"]'::jsonb, '[]'::jsonb, 2, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2),
     'TRANSLATION', 1, '{"meaningVi":"Anh ấy rất khỏe, cảm ơn bạn, tạm biệt!","pinyin":"Tā hěn hǎo, xièxie nǐ, zàijiàn!"}'::jsonb, '["他很好谢谢你再见","他很好谢谢再见"]'::jsonb, '[]'::jsonb, 2, 22),

    -- =========================================================================
    -- LESSON 3 (+ 是 哪 国 人 中 越 南 老 师 学 生 也) + PASSAGE_TRANSLATION MILESTONE 1
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi quốc tịch","tokens":["人","哪","是","国","你"],"pinyin":"Nǐ shì nǎ guó rén?","meaningVi":"Bạn là người nước nào?"}'::jsonb, '["你是哪国人"]'::jsonb, '[]'::jsonb, 3, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi cũng là học sinh Việt Nam.","tokens":["学生","越南","也","是","我"],"pinyin":"Wǒ yě shì Yuènán xuésheng.","meaningVi":"Tôi cũng là học sinh Việt Nam."}'::jsonb, '["我也是越南学生"]'::jsonb, '[]'::jsonb, 3, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Anh ấy không phải học sinh, anh ấy là giáo viên.","tokens":["不是","老师","他","是","学生","他"],"pinyin":"Tā bú shì xuésheng, tā shì lǎoshī.","meaningVi":"Anh ấy không phải học sinh, anh ấy là giáo viên."}'::jsonb, '["他不是学生他是老师"]'::jsonb, '[]'::jsonb, 3, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu hỏi: Xin hỏi thầy giáo là người Trung Quốc phải không?","tokens":["吗","老师","中国人","请问","是"],"pinyin":"Qǐngwèn, lǎoshī shì Zhōngguó rén ma?","meaningVi":"Xin hỏi thầy giáo là người Trung Quốc phải không?"}'::jsonb, '["请问老师是中国人吗"]'::jsonb, '[]'::jsonb, 3, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi là người Việt Nam, anh ấy cũng vậy.","tokens":["他","越南人","我是","也是"],"pinyin":"Wǒ shì Yuènán rén, tā yě shì.","meaningVi":"Tôi là người Việt Nam, anh ấy cũng vậy."}'::jsonb, '["我是越南人他也是","他也是我是越南人"]'::jsonb, '[]'::jsonb, 3, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"他是中国人，我____是中国人。","options":["也","哪","吗","什么"],"pinyin":"Tā shì Zhōngguó rén, wǒ yě shì Zhōngguó rén.","meaningVi":"Anh ấy là người Trung Quốc, tôi cũng là người Trung Quốc."}'::jsonb, '["也"]'::jsonb, '[]'::jsonb, 3, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"他____老师，不是学生。","options":["是","也","叫","姓"],"pinyin":"Tā shì lǎoshī, bú shì xuésheng.","meaningVi":"Anh ấy là giáo viên, không phải học sinh."}'::jsonb, '["是"]'::jsonb, '[]'::jsonb, 3, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'CLOZE', 1, '{"sentenceTemplate":"请问，他是____国人？","options":["哪","什么","吗","不"],"pinyin":"Qǐngwèn, tā shì nǎ guó rén?","meaningVi":"Xin hỏi, anh ấy là người nước nào?"}'::jsonb, '["哪"]'::jsonb, '[]'::jsonb, 3, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'TRANSLATION', 1, '{"meaningVi":"Tôi là người Việt Nam, tôi là học sinh.","pinyin":"Wǒ shì Yuènán rén, wǒ shì xuésheng."}'::jsonb, '["我是越南人我是学生"]'::jsonb, '[]'::jsonb, 3, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'TRANSLATION', 2, '{"meaningVi":"Anh ấy không phải học sinh, anh ấy là giáo viên Trung Quốc.","pinyin":"Tā bú shì xuésheng, tā shì Zhōngguó lǎoshī."}'::jsonb, '["他不是学生他是中国老师"]'::jsonb, '[]'::jsonb, 3, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'TRANSLATION', 1, '{"meaningVi":"Bạn là người nước nào? Tôi cũng là người Việt Nam.","pinyin":"Nǐ shì nǎ guó rén? Wǒ yě shì Yuènán rén."}'::jsonb, '["你是哪国人我也是越南人"]'::jsonb, '[]'::jsonb, 3, 22),

    -- Lesson 3 Cumulative Reading Passage 1 (Bài 1-3)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Làm quen & Hỏi thăm quốc tịch",
       "milestoneLabel": "Tổng hợp sau Bài 3 (Phạm vi Bài 1–3)",
       "passageZh": "你好！请问，你忙吗？我不忙，谢谢你！请问，你是哪国人？我是越南人，我是学生。你也是学生吗？我不是学生，我是中国老师。谢谢你，再见！",
       "passagePinyin": "Nǐ hǎo! Qǐngwèn, nǐ máng ma? Wǒ bù máng, xièxie nǐ! Qǐngwèn, nǐ shì nǎ guó rén? Wǒ shì Yuènán rén, wǒ shì xuésheng. Nǐ yě shì xuésheng ma? Wǒ bú shì xuésheng, wǒ shì Zhōngguó lǎoshī. Xièxie nǐ, zàijiàn!",
       "referenceVi": "Xin chào! Xin hỏi bạn có bận không? Tôi không bận, cảm ơn bạn! Xin hỏi bạn là người nước nào? Tôi là người Việt Nam, tôi là học sinh. Bạn cũng là học sinh phải không? Tôi không phải học sinh, tôi là giáo viên Trung Quốc. Cảm ơn bạn, tạm biệt!",
       "keyPointsVi": ["Xin chào, hỏi có bận không", "Tôi không bận, cảm ơn", "Hỏi người nước nào", "Tôi là người Việt Nam và là học sinh", "Bạn cũng là học sinh à", "Tôi không phải học sinh mà là giáo viên Trung Quốc", "Cảm ơn và tạm biệt"],
       "vocabFocus": ["请问", "哪国人", "越南", "中国", "老师", "学生", "也", "再见"],
       "sentencePairs": [
         {"zh": "你好！请问，你忙吗？", "pinyin": "Nǐ hǎo! Qǐngwèn, nǐ máng ma?", "vi": "Xin chào! Xin hỏi bạn có bận không?"},
         {"zh": "我不忙，谢谢你！", "pinyin": "Wǒ bù máng, xièxie nǐ!", "vi": "Tôi không bận, cảm ơn bạn!"},
         {"zh": "请问，你是哪国人？", "pinyin": "Qǐngwèn, nǐ shì nǎ guó rén?", "vi": "Xin hỏi bạn là người nước nào?"},
         {"zh": "我是越南人，我是学生。", "pinyin": "Wǒ shì Yuènán rén, wǒ shì xuésheng.", "vi": "Tôi là người Việt Nam, tôi là học sinh."},
         {"zh": "你也是学生吗？", "pinyin": "Nǐ yě shì xuésheng ma?", "vi": "Bạn cũng là học sinh phải không?"},
         {"zh": "我不是学生，我是中国老师。谢谢你，再见！", "pinyin": "Wǒ bú shì xuésheng, wǒ shì Zhōngguó lǎoshī. Xièxie nǐ, zàijiàn!", "vi": "Tôi không phải học sinh, tôi là giáo viên Trung Quốc. Cảm ơn bạn, tạm biệt!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 3, 30),

    -- Lesson 3 Cumulative Reading Passage 2 (Bài 1-3)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 3),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 2: Hỏi tên & Giới thiệu bạn học",
       "milestoneLabel": "Tổng hợp sau Bài 3 (Phạm vi Bài 1–3)",
       "passageZh": "你好！我很好，不忙。我是越南学生，他也是学生。请问，他姓什么？他叫什么名字？他是中国人吗？他不是中国人，他也是越南人。他不是老师，他是好学生。再见！",
       "passagePinyin": "Nǐ hǎo! Wǒ hěn hǎo, bù máng. Wǒ shì Yuènán xuésheng, tā yě shì xuésheng. Qǐngwèn, tā xìng shénme? Tā jiào shénme míngzi? Tā shì Zhōngguó rén ma? Tā bú shì Zhōngguó rén, tā yě shì Yuènán rén. Tā bú shì lǎoshī, tā shì hǎo xuésheng. Zàijiàn!",
       "referenceVi": "Xin chào! Tôi rất khỏe, không bận. Tôi là học sinh Việt Nam, anh ấy cũng là học sinh. Xin hỏi anh ấy họ gì? Anh ấy tên là gì? Anh ấy là người Trung Quốc phải không? Anh ấy không phải người Trung Quốc, anh ấy cũng là người Việt Nam. Anh ấy không phải giáo viên, anh ấy là học sinh ngoan/tốt. Tạm biệt!",
       "keyPointsVi": ["Tôi rất khỏe, không bận", "Tôi là học sinh Việt Nam, anh ấy cũng là học sinh", "Hỏi anh ấy họ gì, tên là gì", "Hỏi có phải người Trung Quốc không", "Không phải người Trung Quốc mà cũng là người Việt Nam", "Không phải giáo viên, là học sinh giỏi/tốt", "Tạm biệt"],
       "vocabFocus": ["姓", "什么", "名字", "他", "是", "不是", "好", "学生"],
       "sentencePairs": [
         {"zh": "你好！我很好，不忙。", "pinyin": "Nǐ hǎo! Wǒ hěn hǎo, bù máng.", "vi": "Xin chào! Tôi rất khỏe, không bận."},
         {"zh": "我是越南学生，他也是学生。", "pinyin": "Wǒ shì Yuènán xuésheng, tā yě shì xuésheng.", "vi": "Tôi là học sinh Việt Nam, anh ấy cũng là học sinh."},
         {"zh": "请问，他姓什么？他叫什么名字？", "pinyin": "Qǐngwèn, tā xìng shénme? Tā jiào shénme míngzi?", "vi": "Xin hỏi anh ấy họ gì? Anh ấy tên là gì?"},
         {"zh": "他是中国人吗？", "pinyin": "Tā shì Zhōngguó rén ma?", "vi": "Anh ấy là người Trung Quốc phải không?"},
         {"zh": "他不是中国人，他也是越南人。", "pinyin": "Tā bú shì Zhōngguó rén, tā yě shì Yuènán rén.", "vi": "Anh ấy không phải người Trung Quốc, anh ấy cũng là người Việt Nam."},
         {"zh": "他不是老师，他是好学生。再见！", "pinyin": "Tā bú shì lǎoshī, tā shì hǎo xuésheng. Zàijiàn!", "vi": "Anh ấy không phải giáo viên, anh ấy là học sinh tốt. Tạm biệt!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 3, 31),

    -- =========================================================================
    -- LESSON 4 (+ 的 习 汉 语 难 太 写 读 朋 友)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Thầy giáo tiếng Hán của tôi rất tốt.","tokens":["老师","好","我","汉语","很","的"],"pinyin":"Wǒ de Hànyǔ lǎoshī hěn hǎo.","meaningVi":"Thầy giáo tiếng Hán của tôi rất tốt."}'::jsonb, '["我的汉语老师很好","我汉语老师很好"]'::jsonb, '[]'::jsonb, 4, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Viết chữ Hán không khó lắm.","tokens":["难","太","写","汉字","不"],"pinyin":"Xiě Hànzì bú tài nán.","meaningVi":"Viết chữ Hán không khó lắm."}'::jsonb, '["写汉字不太难"]'::jsonb, '[]'::jsonb, 4, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Anh ấy là bạn tốt của tôi.","tokens":["朋友","是","好","他","的","我"],"pinyin":"Tā shì wǒ de hǎo péngyou.","meaningVi":"Anh ấy là bạn tốt của tôi."}'::jsonb, '["他是我的好朋友"]'::jsonb, '[]'::jsonb, 4, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi học tiếng Hán, cũng viết chữ Hán.","tokens":["汉字","我","学习汉语","也","写"],"pinyin":"Wǒ xuéxí Hànyǔ, yě xiě Hànzì.","meaningVi":"Tôi học tiếng Hán, cũng viết chữ Hán."}'::jsonb, '["我学习汉语也写汉字"]'::jsonb, '[]'::jsonb, 4, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Đọc tiếng Hán không khó, viết chữ Hán rất khó.","tokens":["不难","很难","写汉字","读汉语"],"pinyin":"Dú Hànyǔ bù nán, xiě Hànzì hěn nán.","meaningVi":"Đọc tiếng Hán không khó, viết chữ Hán rất khó."}'::jsonb, '["读汉语不难写汉字很难","写汉字很难读汉语不难"]'::jsonb, '[]'::jsonb, 4, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"他是我____好朋友。","options":["的","也","吗","不"],"pinyin":"Tā shì wǒ de hǎo péngyou.","meaningVi":"Anh ấy là bạn tốt của tôi."}'::jsonb, '["的"]'::jsonb, '[]'::jsonb, 4, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"写汉字不____难。","options":["太","哪","什么","也"],"pinyin":"Xiě Hànzì bú tài nán.","meaningVi":"Viết chữ Hán không khó lắm."}'::jsonb, '["太"]'::jsonb, '[]'::jsonb, 4, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'CLOZE', 1, '{"sentenceTemplate":"我____汉语，也读汉字。","options":["学习","贵姓","再见","请问"],"pinyin":"Wǒ xuéxí Hànyǔ, yě dú Hànzì.","meaningVi":"Tôi học tiếng Hán, cũng đọc chữ Hán."}'::jsonb, '["学习"]'::jsonb, '[]'::jsonb, 4, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'TRANSLATION', 1, '{"meaningVi":"Tôi học tiếng Hán, tôi viết chữ Hán.","pinyin":"Wǒ xuéxí Hànyǔ, wǒ xiě Hànzì."}'::jsonb, '["我学习汉语我写汉字","我学习汉语写汉字"]'::jsonb, '[]'::jsonb, 4, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'TRANSLATION', 2, '{"meaningVi":"Tiếng Hán không khó lắm, viết chữ Hán rất khó.","pinyin":"Hànyǔ bú tài nán, xiě Hànzì hěn nán."}'::jsonb, '["汉语不太难写汉字很难","汉语不难写汉字很难"]'::jsonb, '[]'::jsonb, 4, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 4),
     'TRANSLATION', 2, '{"meaningVi":"Anh ấy là bạn tốt của tôi, anh ấy cũng học tiếng Hán.","pinyin":"Tā shì wǒ de hǎo péngyou, tā yě xuéxí Hànyǔ."}'::jsonb, '["他是我的好朋友他也学习汉语","他是我好朋友他也学习汉语"]'::jsonb, '[]'::jsonb, 4, 22),

    -- =========================================================================
    -- LESSON 5 (+ 有 和 都 爸 妈 哥 妹 家 爱 这)
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Bố và mẹ đều rất bận.","tokens":["忙","都","妈妈","和","很","爸爸"],"pinyin":"Bàba hé māma dōu hěn máng.","meaningVi":"Bố và mẹ đều rất bận."}'::jsonb, '["爸爸和妈妈都很忙","妈妈和爸爸都很忙"]'::jsonb, '[]'::jsonb, 5, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 1, '{"instructionVi":"Sắp xếp thành câu: Đây là anh trai và em gái của tôi.","tokens":["妹妹","哥哥","的","是","这","和","我"],"pinyin":"Zhè shì wǒ de gēge hé mèimei.","meaningVi":"Đây là anh trai và em gái của tôi."}'::jsonb, '["这是我的哥哥和妹妹","这是我哥哥和妹妹","这是我的妹妹和哥哥"]'::jsonb, '[]'::jsonb, 5, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Anh trai và em gái đều học tiếng Hán.","tokens":["汉语","都","学习","哥哥","妹妹","和"],"pinyin":"Gēge hé mèimei dōu xuéxí Hànyǔ.","meaningVi":"Anh trai và em gái đều học tiếng Hán."}'::jsonb, '["哥哥和妹妹都学习汉语","妹妹和哥哥都学习汉语"]'::jsonb, '[]'::jsonb, 5, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi yêu bố và mẹ của tôi.","tokens":["和","我的","爱","妈妈","爸爸","我"],"pinyin":"Wǒ ài wǒ de bàba hé māma.","meaningVi":"Tôi yêu bố và mẹ của tôi."}'::jsonb, '["我爱我的爸爸和妈妈","我爱爸爸和妈妈","我爱我的妈妈和爸爸"]'::jsonb, '[]'::jsonb, 5, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi có bạn tốt, cũng có thầy giáo tốt.","tokens":["也有","我有","好老师","好朋友"],"pinyin":"Wǒ yǒu hǎo péngyou, yě yǒu hǎo lǎoshī.","meaningVi":"Tôi có bạn tốt, cũng có thầy giáo tốt."}'::jsonb, '["我有好朋友也有好老师","我有好老师也有好朋友"]'::jsonb, '[]'::jsonb, 5, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"哥哥和妹妹____学习汉语。","options":["都","和","有","这"],"pinyin":"Gēge hé mèimei dōu xuéxí Hànyǔ.","meaningVi":"Anh trai và em gái đều học tiếng Hán."}'::jsonb, '["都"]'::jsonb, '[]'::jsonb, 5, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"____是我的汉语老师。","options":["这","都","和","有"],"pinyin":"Zhè shì wǒ de Hànyǔ lǎoshī.","meaningVi":"Đây là thầy giáo tiếng Hán của tôi."}'::jsonb, '["这","他"]'::jsonb, '[]'::jsonb, 5, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'CLOZE', 1, '{"sentenceTemplate":"我____爸爸、妈妈和妹妹。","options":["有","都","很","是"],"pinyin":"Wǒ yǒu bàba, māma hé mèimei.","meaningVi":"Tôi có bố, mẹ và em gái."}'::jsonb, '["有","爱"]'::jsonb, '[]'::jsonb, 5, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'TRANSLATION', 1, '{"meaningVi":"Tôi yêu gia đình của tôi.","pinyin":"Wǒ ài wǒ de jiā."}'::jsonb, '["我爱我的家","我爱我家"]'::jsonb, '[]'::jsonb, 5, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'TRANSLATION', 2, '{"meaningVi":"Bố và mẹ tôi đều rất khỏe, cảm ơn!","pinyin":"Wǒ bàba hé māma dōu hěn hǎo, xièxie!"}'::jsonb, '["我爸爸和妈妈都很好谢谢","我的爸爸和妈妈都很好谢谢","爸爸和妈妈都很好谢谢"]'::jsonb, '[]'::jsonb, 5, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 5),
     'TRANSLATION', 2, '{"meaningVi":"Tôi có anh trai và em gái, anh trai và em gái đều là học sinh.","pinyin":"Wǒ yǒu gēge hé mèimei, gēge hé mèimei dōu shì xuésheng."}'::jsonb, '["我有哥哥和妹妹哥哥和妹妹都是学生","哥哥和妹妹都是学生"]'::jsonb, '[]'::jsonb, 5, 22),

    -- =========================================================================
    -- LESSON 6 (+ 去 在 呢 吃 喝 茶 米 饭 书 图 馆 们) + PASSAGE_TRANSLATION MILESTONE 2
    -- =========================================================================
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi học tiếng Hán ở thư viện.","tokens":["汉语","在","图书馆","我","学习"],"pinyin":"Wǒ zài túshūguǎn xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán ở thư viện."}'::jsonb, '["我在图书馆学习汉语"]'::jsonb, '[]'::jsonb, 6, 1),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi đều thích uống trà.","tokens":["喝","都","我们","茶","爱"],"pinyin":"Wǒmen dōu ài hē chá.","meaningVi":"Chúng tôi đều thích uống trà."}'::jsonb, '["我们都爱喝茶"]'::jsonb, '[]'::jsonb, 6, 2),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Anh trai và em gái đều ăn cơm ở nhà.","tokens":["米饭","在家","都","吃","哥哥和妹妹"],"pinyin":"Gēge hé mèimei dōu zài jiā chī mǐfàn.","meaningVi":"Anh trai và em gái đều ăn cơm ở nhà."}'::jsonb, '["哥哥和妹妹都在家吃米饭"]'::jsonb, '[]'::jsonb, 6, 3),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Chúng tôi đều đi thư viện đọc sách.","tokens":["读书","图书馆","都","我们","去"],"pinyin":"Wǒmen dōu qù túshūguǎn dúshū.","meaningVi":"Chúng tôi đều đi thư viện đọc sách."}'::jsonb, '["我们都去图书馆读书"]'::jsonb, '[]'::jsonb, 6, 4),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'REORDER', 2, '{"instructionVi":"Sắp xếp thành câu: Tôi học ở thư viện, còn bạn thì sao?","tokens":["你呢","在图书馆","我","学习"],"pinyin":"Wǒ zài túshūguǎn xuéxí, nǐ ne?","meaningVi":"Tôi học ở thư viện, còn bạn thì sao?"}'::jsonb, '["我在图书馆学习你呢"]'::jsonb, '[]'::jsonb, 6, 5),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"我____家吃米饭，你呢？","options":["在","去","呢","们"],"pinyin":"Wǒ zài jiā chī mǐfàn, nǐ ne?","meaningVi":"Tôi ăn cơm ở nhà, còn bạn thì sao?"}'::jsonb, '["在"]'::jsonb, '[]'::jsonb, 6, 10),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"我去图书馆读书，你____？","options":["呢","吗","都","的"],"pinyin":"Wǒ qù túshūguǎn dúshū, nǐ ne?","meaningVi":"Tôi đi thư viện đọc sách, còn bạn thì sao?"}'::jsonb, '["呢"]'::jsonb, '[]'::jsonb, 6, 11),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'CLOZE', 1, '{"sentenceTemplate":"爸爸爱____茶，妈妈爱吃米饭。","options":["喝","吃","去","读"],"pinyin":"Bàba ài hē chá, māma ài chī mǐfàn.","meaningVi":"Bố thích uống trà, mẹ thích ăn cơm."}'::jsonb, '["喝"]'::jsonb, '[]'::jsonb, 6, 12),

    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'TRANSLATION', 2, '{"meaningVi":"Chúng tôi đều đi thư viện đọc sách.","pinyin":"Wǒmen dōu qù túshūguǎn dúshū."}'::jsonb, '["我们都去图书馆读书"]'::jsonb, '[]'::jsonb, 6, 20),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'TRANSLATION', 2, '{"meaningVi":"Tôi ăn cơm ở nhà, còn bạn thì sao?","pinyin":"Wǒ zài jiā chī mǐfàn, nǐ ne?"}'::jsonb, '["我在家吃米饭你呢"]'::jsonb, '[]'::jsonb, 6, 21),
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'TRANSLATION', 2, '{"meaningVi":"Thầy giáo và bạn tốt của tôi đều thích uống trà.","pinyin":"Wǒ de lǎoshī hé hǎo péngyou dōu ài hē chá."}'::jsonb, '["我的老师和好朋友都爱喝茶","老师和我的好朋友都爱喝茶","老师和好朋友都爱喝茶"]'::jsonb, '[]'::jsonb, 6, 22),

    -- Lesson 6 Cumulative Reading Passage 1 (Bài 1-6)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'PASSAGE_TRANSLATION', 2,
     '{
       "titleVi": "Đoạn 1: Gia đình tôi & Việc học tiếng Hán",
       "milestoneLabel": "Tổng hợp sau Bài 6 (Phạm vi Bài 1–6)",
       "passageZh": "你好！我是越南学生，我学习汉语。我有爸爸、妈妈、哥哥和妹妹。爸爸和妈妈都很忙，哥哥和妹妹也都是学生。这是我的汉语书，读汉语不太难，写汉字很难。我爱我的家，爸爸妈妈也都爱我们！",
       "passagePinyin": "Nǐ hǎo! Wǒ shì Yuènán xuésheng, wǒ xuéxí Hànyǔ. Wǒ yǒu bàba, māma, gēge hé mèimei. Bàba hé māma dōu hěn máng, gēge hé mèimei yě dōu shì xuésheng. Zhè shì wǒ de Hànyǔ shū, dú Hànyǔ bú tài nán, xiě Hànzì hěn nán. Wǒ ài wǒ de jiā, bàba māma yě dōu ài wǒmen!",
       "referenceVi": "Xin chào! Tôi là học sinh Việt Nam, tôi học tiếng Hán. Tôi có bố, mẹ, anh trai và em gái. Bố và mẹ đều rất bận, anh trai và em gái cũng đều là học sinh. Đây là sách tiếng Hán của tôi, đọc tiếng Hán không khó lắm, viết chữ Hán rất khó. Tôi yêu gia đình của tôi, bố mẹ cũng đều yêu chúng tôi!",
       "keyPointsVi": ["Tôi là học sinh Việt Nam học tiếng Hán", "Có bố, mẹ, anh trai và em gái", "Bố mẹ đều rất bận", "Anh trai và em gái đều là học sinh", "Sách tiếng Hán của tôi", "Đọc tiếng Hán không khó lắm, viết chữ Hán rất khó", "Tôi yêu gia đình và bố mẹ đều yêu chúng tôi"],
       "vocabFocus": ["有", "和", "都", "的", "汉语", "汉字", "不太", "家", "爱", "我们"],
       "sentencePairs": [
         {"zh": "你好！我是越南学生，我学习汉语。", "pinyin": "Nǐ hǎo! Wǒ shì Yuènán xuésheng, wǒ xuéxí Hànyǔ.", "vi": "Xin chào! Tôi là học sinh Việt Nam, tôi học tiếng Hán."},
         {"zh": "我有爸爸、妈妈、哥哥和妹妹。", "pinyin": "Wǒ yǒu bàba, māma, gēge hé mèimei.", "vi": "Tôi có bố, mẹ, anh trai và em gái."},
         {"zh": "爸爸和妈妈都很忙，哥哥和妹妹也都是学生。", "pinyin": "Bàba hé māma dōu hěn máng, gēge hé mèimei yě dōu shì xuésheng.", "vi": "Bố và mẹ đều rất bận, anh trai và em gái cũng đều là học sinh."},
         {"zh": "这是我的汉语书，读汉语不太难，写汉字很难。", "pinyin": "Zhè shì wǒ de Hànyǔ shū, dú Hànyǔ bú tài nán, xiě Hànzì hěn nán.", "vi": "Đây là sách tiếng Hán của tôi, đọc tiếng Hán không khó lắm, viết chữ Hán rất khó."},
         {"zh": "我爱我的家，爸爸妈妈也都爱我们！", "pinyin": "Wǒ ài wǒ de jiā, bàba māma yě dōu ài wǒmen!", "vi": "Tôi yêu gia đình của tôi, bố mẹ cũng đều yêu chúng tôi!"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 6, 30),

    -- Lesson 6 Cumulative Reading Passage 2 (Bài 1-6)
    ((SELECT l.id FROM lessons l JOIN courses c ON c.id = l.course_id WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6),
     'PASSAGE_TRANSLATION', 3,
     '{
       "titleVi": "Đoạn 2: Học ở thư viện & Sinh hoạt ở nhà",
       "milestoneLabel": "Tổng hợp sau Bài 6 (Phạm vi Bài 1–6)",
       "passageZh": "这是我的好朋友，他是中国人，也是我的汉语老师。我们都去图书馆学习汉语。他在图书馆读书、写汉字，我也在图书馆读汉语书。爸爸在家喝茶，妈妈和妹妹在家吃米饭。我们在图书馆学习，你呢？你在家学习吗？",
       "passagePinyin": "Zhè shì wǒ de hǎo péngyou, tā shì Zhōngguó rén, yě shì wǒ de Hànyǔ lǎoshī. Wǒmen dōu qù túshūguǎn xuéxí Hànyǔ. Tā zài túshūguǎn dúshū, xiě Hànzì, wǒ yě zài túshūguǎn dú Hànyǔ shū. Bàba zài jiā hē chá, māma hé mèimei zài jiā chī mǐfàn. Wǒmen zài túshūguǎn xuéxí, nǐ ne? Nǐ zài jiā xuéxí ma?",
       "referenceVi": "Đây là bạn tốt của tôi, anh ấy là người Trung Quốc, cũng là thầy giáo tiếng Hán của tôi. Chúng tôi đều đi thư viện học tiếng Hán. Anh ấy đọc sách, viết chữ Hán ở thư viện, tôi cũng đọc sách tiếng Hán ở thư viện. Bố uống trà ở nhà, mẹ và em gái ăn cơm ở nhà. Chúng tôi học ở thư viện, còn bạn thì sao? Bạn có học ở nhà không?",
       "keyPointsVi": ["Bạn tốt là người Trung Quốc và là thầy giáo tiếng Hán", "Chúng tôi đều đi thư viện học tiếng Hán", "Anh ấy đọc sách, viết chữ Hán ở thư viện, tôi cũng đọc sách tiếng Hán", "Bố uống trà ở nhà", "Mẹ và em gái ăn cơm ở nhà", "Chúng tôi học ở thư viện, hỏi bạn có học ở nhà không"],
       "vocabFocus": ["朋友", "去", "在", "图书馆", "读书", "喝茶", "吃米饭", "呢"],
       "sentencePairs": [
         {"zh": "这是我的好朋友，他是中国人，也是我的汉语老师。", "pinyin": "Zhè shì wǒ de hǎo péngyou, tā shì Zhōngguó rén, yě shì wǒ de Hànyǔ lǎoshī.", "vi": "Đây là bạn tốt của tôi, anh ấy là người Trung Quốc, cũng là thầy giáo tiếng Hán của tôi."},
         {"zh": "我们都去图书馆学习汉语。", "pinyin": "Wǒmen dōu qù túshūguǎn xuéxí Hànyǔ.", "vi": "Chúng tôi đều đi thư viện học tiếng Hán."},
         {"zh": "他在图书馆读书、写汉字，我也在图书馆读汉语书。", "pinyin": "Tā zài túshūguǎn dúshū, xiě Hànzì, wǒ yě zài túshūguǎn dú Hànyǔ shū.", "vi": "Anh ấy đọc sách, viết chữ Hán ở thư viện, tôi cũng đọc sách tiếng Hán ở thư viện."},
         {"zh": "爸爸在家喝茶，妈妈和妹妹在家吃米饭。", "pinyin": "Bàba zài jiā hē chá, māma hé mèimei zài jiā chī mǐfàn.", "vi": "Bố uống trà ở nhà, mẹ và em gái ăn cơm ở nhà."},
         {"zh": "我们在图书馆学习，你呢？你在家学习吗？", "pinyin": "Wǒmen zài túshūguǎn xuéxí, nǐ ne? Nǐ zài jiā xuéxí ma?", "vi": "Chúng tôi học ở thư viện, còn bạn thì sao? Bạn có học ở nhà không?"}
       ]
     }'::jsonb,
     '[]'::jsonb, '[]'::jsonb, 6, 31);
