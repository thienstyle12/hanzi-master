-- Phase 3: Sentence exercises (REORDER, CLOZE, TRANSLATION, SENTENCE_WRITE, ESSAY) for HANYU_1A Lessons 1, 2, 6

ALTER TABLE exercises DROP CONSTRAINT IF EXISTS exercises_type_check;
ALTER TABLE exercises ADD CONSTRAINT exercises_type_check
    CHECK (type IN ('REORDER', 'CLOZE', 'CONFUSABLE_PICK', 'RADICAL_BUILD', 'DICTATION', 'TRANSLATION', 'SENTENCE_WRITE', 'ESSAY'));

-- Lesson 1
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu chào hỏi đúng","tokens":["好","你"],"pinyin":"Nǐ hǎo!","meaningVi":"Xin chào!"}'::jsonb,
       '["你好"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 1
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"你好！","pinyin":"Nǐ hǎo!","meaningVi":"Xin chào!","highlightVocab":["你","好"]}'::jsonb,
       '["你好"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 2
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 1;

-- Lesson 2
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu nhận xét tiếng Hán","tokens":["难","汉语","不太"],"pinyin":"Hànyǔ bú tài nán.","meaningVi":"Tiếng Hán không khó lắm."}'::jsonb,
       '["汉语不太难"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 1
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu hỏi thăm bạn có bận không","tokens":["吗","忙","你"],"pinyin":"Nǐ máng ma?","meaningVi":"Bạn bận không?"}'::jsonb,
       '["你忙吗"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 2
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'CLOZE', 1,
       '{"sentenceTemplate":"汉语____难。","options":["不太","吗","你","好"],"pinyin":"Hànyǔ bú tài nán.","meaningVi":"Tiếng Hán không khó lắm."}'::jsonb,
       '["不太","很"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 3
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'TRANSLATION', 1,
       '{"meaningVi":"Tiếng Hán không khó lắm.","hintTokens":["汉语","不太","难"],"pinyin":"Hànyǔ bú tài nán."}'::jsonb,
       '["汉语不太难"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 4
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"你好吗？","pinyin":"Nǐ hǎo ma?","meaningVi":"Bạn khỏe không?","highlightVocab":["你","好","吗"]}'::jsonb,
       '["你好吗"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 5
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"汉语不太难。","pinyin":"Hànyǔ bú tài nán.","meaningVi":"Tiếng Hán không khó lắm.","highlightVocab":["汉语","难"]}'::jsonb,
       '["汉语不太难"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 6
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 2;

-- Lesson 6 (STANDARD)
INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu: Tôi học tiếng Hán.","tokens":["汉语","我","学习"],"pinyin":"Wǒ xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán."}'::jsonb,
       '["我学习汉语"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 1
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu hỏi họ lịch sự","tokens":["贵姓","你","请问"],"pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi quý danh của bạn là gì?"}'::jsonb,
       '["请问你贵姓"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 2
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 1,
       '{"instructionVi":"Sắp xếp thành câu hỏi tên","tokens":["名字","叫","什么","你"],"pinyin":"Nǐ jiào shénme míngzi?","meaningVi":"Bạn tên là gì?"}'::jsonb,
       '["你叫什么名字"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 3
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 2,
       '{"instructionVi":"Sắp xếp thành câu hỏi quốc tịch","tokens":["人","哪","是","国","你"],"pinyin":"Nǐ shì nǎ guó rén?","meaningVi":"Bạn là người nước nào?"}'::jsonb,
       '["你是哪国人"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 4
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'REORDER', 2,
       '{"instructionVi":"Sắp xếp câu có trợ từ sở hữu 的 (chấp nhận cả dạng lược bỏ 的)","tokens":["老师","好","我","汉语","很","的"],"pinyin":"Wǒ de Hànyǔ lǎoshī hěn hǎo.","meaningVi":"Thầy/cô giáo tiếng Hán của tôi rất tốt."}'::jsonb,
       '["我的汉语老师很好","我汉语老师很好"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 5
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'CLOZE', 1,
       '{"sentenceTemplate":"你叫____名字？","options":["什么","哪","吗","很"],"pinyin":"Nǐ jiào shénme míngzi?","meaningVi":"Bạn tên là gì?"}'::jsonb,
       '["什么"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 6
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'CLOZE', 1,
       '{"sentenceTemplate":"你是____国人？","options":["哪","什么","不","太"],"pinyin":"Nǐ shì nǎ guó rén?","meaningVi":"Bạn là người nước nào?"}'::jsonb,
       '["哪"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 7
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'TRANSLATION', 1,
       '{"meaningVi":"Bạn tên là gì?","hintTokens":["你","叫","什么","名字"],"pinyin":"Nǐ jiào shénme míngzi?"}'::jsonb,
       '["你叫什么名字","请问你叫什么名字"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 8
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'TRANSLATION', 1,
       '{"meaningVi":"Tôi học tiếng Hán.","hintTokens":["我","学习","汉语"],"pinyin":"Wǒ xuéxí Hànyǔ."}'::jsonb,
       '["我学习汉语","我学汉语"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 9
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"请问，你贵姓？","pinyin":"Qǐngwèn, nǐ guìxìng?","meaningVi":"Xin hỏi, quý danh của bạn là gì?","highlightVocab":["请问","贵姓"]}'::jsonb,
       '["请问你贵姓"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 10
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"你叫什么名字？","pinyin":"Nǐ jiào shénme míngzi?","meaningVi":"Bạn tên là gì?","highlightVocab":["叫","什么","名字"]}'::jsonb,
       '["你叫什么名字"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 11
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 1,
       '{"sentenceZh":"我学习汉语。","pinyin":"Wǒ xuéxí Hànyǔ.","meaningVi":"Tôi học tiếng Hán.","highlightVocab":["学习","汉语"]}'::jsonb,
       '["我学习汉语"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 12
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'SENTENCE_WRITE', 2,
       '{"sentenceZh":"我的汉语老师很好。","pinyin":"Wǒ de Hànyǔ lǎoshī hěn hǎo.","meaningVi":"Thầy/cô giáo tiếng Hán của tôi rất tốt.","highlightVocab":["的","汉语"]}'::jsonb,
       '["我的汉语老师很好"]'::jsonb,
       '[]'::jsonb,
       l.order_index, 13
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;

INSERT INTO exercises (lesson_id, type, difficulty, prompt_json, accepted_answers_json, required_vocab_ids, max_lesson_order_index, order_index)
SELECT l.id, 'ESSAY', 2,
       '{"topicVi":"Viết đoạn văn ngắn (3–5 câu) tự giới thiệu họ tên, quốc tịch và việc học tiếng Hán của bạn.","requiredWords":["姓","叫","名字","哪","学习","汉语","的"],"grammarHints":["Câu hỏi với 什么 / 哪 (không dùng kèm 吗)","Định ngữ + 的 + Danh từ trung tâm"]}'::jsonb,
       '[]'::jsonb,
       '[]'::jsonb,
       l.order_index, 14
FROM lessons l
JOIN courses c ON c.id = l.course_id
WHERE c.code = 'HANYU_1A' AND l.lesson_number = 6;
