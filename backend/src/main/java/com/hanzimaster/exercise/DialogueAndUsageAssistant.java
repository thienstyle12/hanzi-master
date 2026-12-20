package com.hanzimaster.exercise;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.GrammarPoint;
import com.hanzimaster.curriculum.Lesson;
import com.hanzimaster.curriculum.Vocabulary;
import com.hanzimaster.exercise.dto.ExerciseDtos.*;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Slf4j
@Component
@RequiredArgsConstructor
public class DialogueAndUsageAssistant {

    private static final int MAX_CACHE_ENTRIES = 500;
    private static final Pattern HAN_PATTERN = Pattern.compile("\\p{IsHan}+");
    private static final Pattern HAN_CHAR_PATTERN = Pattern.compile("\\p{IsHan}");

    private final ObjectMapper objectMapper;

    @Value("${app.ai.gemini.api-key:}")
    private String apiKey;

    @Value("${app.ai.gemini.model:gemini-3.5-flash-lite}")
    private String model;

    @Value("${app.ai.gemini.base-url:https://generativelanguage.googleapis.com/v1beta}")
    private String baseUrl;

    private final Map<Long, SentenceUsageExplanationDto> usageCache = new ConcurrentHashMap<>();
    private final Map<Long, DialoguePracticeDto> dialogueCache = new ConcurrentHashMap<>();

    private record GeminiUsagePayload(
            String structureVi,
            String contextVi,
            String notesVi
    ) {
    }

    private record GeminiDialogueLinePayload(
            Integer turnIndex,
            String speakerLabel,
            String sentenceZh,
            String pinyin,
            String meaningVi,
            String situationTipVi
    ) {
    }

    private record GeminiDialoguePayload(
            String scenarioTitleVi,
            String scenarioDescVi,
            List<GeminiDialogueLinePayload> lines
    ) {
    }

    private record GeminiAudioEvalPayload(
            Integer score,
            String verdict,
            String recognizedZh,
            String pronunciationNoteVi,
            String intonationNoteVi,
            String encouragementVi,
            List<DialogueCharResultDto> charResults
    ) {
    }

    public SentenceUsageExplanationDto explainSentenceUsage(
            Long exerciseId,
            ExerciseType type,
            String fullSentenceZh,
            String acceptedToken,
            String pinyin,
            String meaningVi,
            List<GrammarPoint> lessonGrammar,
            List<Vocabulary> scopedVocab
    ) {
        if (exerciseId != null && usageCache.containsKey(exerciseId)) {
            return usageCache.get(exerciseId);
        }

        String sentence = fullSentenceZh != null ? fullSentenceZh.trim() : "";
        List<Vocabulary> matchedVocab = matchSentenceVocab(sentence, scopedVocab);
        List<String> vocabHighlights = matchedVocab.stream()
                .limit(6)
                .map(v -> v.getSimplified() + " (" + v.getPinyin() + "): " + v.getMeaningVi())
                .toList();

        SentenceUsageExplanationDto result = null;
        if (hasGeminiKey() && !sentence.isBlank()) {
            try {
                result = callGeminiUsageExplanation(type, sentence, acceptedToken, pinyin, meaningVi, lessonGrammar, vocabHighlights);
            } catch (Exception ex) {
                log.warn("Gemini usage explanation failed, falling back locally: {}", ex.getMessage());
            }
        }

        if (result == null) {
            result = buildLocalUsageExplanation(
                    type,
                    sentence,
                    acceptedToken,
                    meaningVi,
                    lessonGrammar,
                    matchedVocab,
                    vocabHighlights
            );
        }

        String pronunciationNote = knownPronunciationNote(sentence);
        if (pronunciationNote != null) {
            result = new SentenceUsageExplanationDto(
                    result.fullSentenceZh(),
                    result.structureVi(),
                    result.contextVi(),
                    pronunciationNote,
                    result.vocabHighlights()
            );
        }

        if (exerciseId != null) {
            if (usageCache.size() > MAX_CACHE_ENTRIES) {
                usageCache.clear();
            }
            usageCache.put(exerciseId, result);
        }
        return result;
    }

    public DialoguePracticeDto buildLessonDialogue(
            Lesson lesson,
            List<Vocabulary> lessonVocab,
            List<GrammarPoint> lessonGrammar,
            List<Exercise> lessonExercises
    ) {
        Long lessonId = lesson.getId();
        if (lessonId != null && dialogueCache.containsKey(lessonId)) {
            return dialogueCache.get(lessonId);
        }

        DialoguePracticeDto result = null;
        if (hasGeminiKey() && (!lessonVocab.isEmpty() || !lessonGrammar.isEmpty())) {
            try {
                result = callGeminiDialogue(lesson, lessonVocab, lessonGrammar);
            } catch (Exception ex) {
                log.warn("Gemini dialogue generation failed, falling back locally: {}", ex.getMessage());
            }
        }

        if (result == null) {
            result = buildLocalDialogue(lesson, lessonVocab, lessonGrammar, lessonExercises);
        }

        if (lessonId != null) {
            if (dialogueCache.size() > MAX_CACHE_ENTRIES) {
                dialogueCache.clear();
            }
            dialogueCache.put(lessonId, result);
        }
        return result;
    }

    public DialogueEvaluateResponse evaluateSpokenLine(
            String expectedZh,
            String expectedPinyin,
            String meaningVi,
            byte[] audioBytes,
            String audioMimeType,
            String spokenTranscript
    ) {
        String cleanExpected = expectedZh != null ? expectedZh.trim() : "";
        if (hasGeminiKey() && audioBytes != null && audioBytes.length > 0) {
            try {
                return callGeminiAudioEvaluation(
                        cleanExpected,
                        expectedPinyin,
                        meaningVi,
                        audioBytes,
                        audioMimeType,
                        spokenTranscript
                );
            } catch (Exception ex) {
                log.warn("Gemini audio evaluation failed, falling back to transcript check: {}", ex.getMessage());
            }
        }
        return evaluateTranscriptLocally(cleanExpected, expectedPinyin, spokenTranscript);
    }

    private SentenceUsageExplanationDto callGeminiUsageExplanation(
            ExerciseType type,
            String sentence,
            String acceptedToken,
            String pinyin,
            String meaningVi,
            List<GrammarPoint> lessonGrammar,
            List<String> vocabHighlights
    ) throws Exception {
        String grammarSummary = lessonGrammar.isEmpty()
                ? "Không có điểm ngữ pháp riêng."
                : String.join("; ", lessonGrammar.stream().map(g -> g.getTitle() + " (" + g.getPattern() + ")").toList());

        String prompt = """
                Bạn là giáo viên tiếng Trung Holyy đang giải thích chi tiết cách dùng một câu cho người Việt mới học.
                Dạng bài: %s
                Câu hoàn chỉnh: %s
                Đáp án điền/chọn chính: %s
                Pinyin: %s
                Nghĩa tiếng Việt: %s
                Ngữ pháp liên quan trong bài: [%s]

                Quy tắc phát âm bắt buộc:
                - Dùng Pinyin được cung cấp làm căn cứ cho thanh điệu từ điển; không tự gán thanh điệu khác cho một chữ.
                - Chỉ giải thích biến điệu thanh 3 khi hai âm tiết thanh 3 đứng liền nhau. Pinyin chuẩn vẫn giữ cách viết từ điển; nếu cần, phân biệt riêng cách đọc thực tế.
                - 忙 đọc là máng, thanh 2. Với câu 你忙吗, đọc theo Pinyin chuẩn là Nǐ máng ma; không nói 忙 là thanh 3 và không giải thích 你 đổi thành ní.

                Hãy giải thích thật dễ hiểu, gần gũi bằng tiếng Việt, trả về DUY NHẤT 1 JSON object hợp lệ (không bọc markdown):
                {
                  "structureVi": "Phân tích rõ cấu trúc câu, trật tự từ và lý do dùng từ/mẫu câu đó (2-3 câu).",
                  "contextVi": "Câu này thường dùng trong tình huống giao tiếp thực tế nào, nói với ai, sắc thái lịch sự hay thân mật (2 câu).",
                  "notesVi": "Lưu ý phát âm (biến điệu thanh 3, 不/一 nếu có), lỗi người Việt hay mắc hoặc cách biến tấu câu tương tự (1-2 câu)."
                }
                """.formatted(
                type != null ? type.name() : "SENTENCE",
                sentence,
                acceptedToken != null ? acceptedToken : "",
                pinyin != null ? pinyin : "",
                meaningVi != null ? meaningVi : "",
                grammarSummary
        );

        String raw = callGeminiJson(List.of(Map.of("text", prompt)), 0.25);
        GeminiUsagePayload payload = objectMapper.readValue(stripCodeFence(raw), GeminiUsagePayload.class);
        return new SentenceUsageExplanationDto(
                sentence,
                nonBlankOrDefault(payload.structureVi(), "Cấu trúc câu đúng trật tự Chủ ngữ + Động từ/Vị ngữ tiếng Trung."),
                nonBlankOrDefault(payload.contextVi(), "Dùng trực tiếp trong giao tiếp hằng ngày đúng theo ngữ cảnh bài học."),
                nonBlankOrDefault(payload.notesVi(), "Đọc trọn câu với ngữ điệu tự nhiên và chú ý dấu thanh."),
                vocabHighlights
        );
    }

    private SentenceUsageExplanationDto buildLocalUsageExplanation(
            ExerciseType type,
            String sentence,
            String acceptedToken,
            String meaningVi,
            List<GrammarPoint> lessonGrammar,
            List<Vocabulary> matchedVocab,
            List<String> vocabHighlights
    ) {
        StringBuilder structure = new StringBuilder();
        StringBuilder context = new StringBuilder();
        List<String> notes = new ArrayList<>();

        // Match grammar point from DB first
        GrammarPoint matchedGrammar = findMatchingGrammar(sentence, lessonGrammar);
        if (matchedGrammar != null) {
            structure.append("Áp dụng mẫu ngữ pháp “")
                    .append(matchedGrammar.getTitle())
                    .append("” (")
                    .append(matchedGrammar.getPattern())
                    .append("): ")
                    .append(matchedGrammar.getExplanationVi());
        }

        if (type == ExerciseType.CLOZE && acceptedToken != null && !acceptedToken.isBlank()) {
            Vocabulary tokenVocab = matchedVocab.stream()
                    .filter(v -> acceptedToken.equals(v.getSimplified()))
                    .findFirst()
                    .orElse(null);
            if (structure.length() > 0) structure.append(" ");
            if (tokenVocab != null) {
                String pos = tokenVocab.getPartOfSpeech() != null ? " (" + tokenVocab.getPartOfSpeech() + ")" : "";
                structure.append("Chỗ trống cần từ “")
                        .append(acceptedToken)
                        .append("”")
                        .append(pos)
                        .append(" mang nghĩa “")
                        .append(tokenVocab.getMeaningVi())
                        .append("” để nối ý cả câu tự nhiên.");
            } else {
                structure.append("Chỗ trống cần điền “")
                        .append(acceptedToken)
                        .append("” để hoàn chỉnh nghĩa của câu.");
            }
        }

        // Pattern-based structural & situational insights
        if (sentence.contains("吗")) {
            appendIfEmpty(structure, "Câu hỏi Đúng/Sai cơ bản: thêm trợ từ nghi vấn 吗 vào cuối câu trần thuật, không đổi trật tự từ.");
            context.append("Dùng khi muốn hỏi xác nhận một thông tin (có ... không?) trong trò chuyện trực tiếp, thái độ tự nhiên và thân thiện.");
            notes.add("Giữ nguyên câu khẳng định rồi đặt 吗 ở cuối; không dùng chung 吗 với các từ hỏi như 什么, 哪, 谁.");
        } else if (sentence.contains("呢")) {
            appendIfEmpty(structure, "Dùng trợ từ 呢 cuối câu để hỏi ngược lại dựa trên ngữ cảnh vừa nói hoặc hỏi vị trí “... đâu rồi?”.");
            context.append("Phù hợp khi đối đáp qua lại (“Còn bạn thì sao?”, “... ở đâu rồi?”) giúp cuộc hội thoại trôi chảy, không phải lặp lại cả câu dài.");
        } else if (sentence.contains("什么") || sentence.contains("哪") || sentence.contains("谁") || sentence.contains("怎么") || sentence.contains("为什么") || sentence.contains("几") || sentence.contains("多少")) {
            appendIfEmpty(structure, "Câu hỏi dùng đại từ nghi vấn: giữ nguyên trật tự câu như câu kể, đặt từ để hỏi đúng vào vị trí thông tin cần hỏi.");
            context.append("Dùng khi cần hỏi thông tin cụ thể (cái gì, ở đâu, ai, như thế nào, bao nhiêu) khi trao đổi, mua bán hoặc làm quen.");
            notes.add("Tuyệt đối không thêm 吗 ở cuối câu đã có từ để hỏi (什么/哪/谁/几...).");
        } else if (sentence.contains("因为") && sentence.contains("所以")) {
            appendIfEmpty(structure, "Cấu trúc nguyên nhân – kết quả: 因为 [nguyên nhân] + 所以 [kết quả].");
            context.append("Dùng khi giải thích lý do của một hành động hoặc quyết định trong công việc, học tập và đời sống hằng ngày.");
            notes.add("Khác với tiếng Việt, trong tiếng Trung thường dùng trọn cặp 因为...所以... (hoặc chỉ giữ một vế).");
        } else if (sentence.contains("虽然") && sentence.contains("但是")) {
            appendIfEmpty(structure, "Cấu trúc nhượng bộ – tương phản: 虽然 [dù] + ... + 但是 [nhưng] + ....");
            context.append("Dùng khi thừa nhận một thực tế nhưng muốn nhấn mạnh kết quả trái ngược hoặc nỗ lực khắc phục ở vế sau.");
        } else if (sentence.contains("因为")) {
            appendIfEmpty(structure, "Vế chỉ nguyên nhân với 因为 đặt trước hoặc sau mệnh đề chính để giải thích lý do.");
            context.append("Dùng khi đưa ra nguyên nhân cho sự việc đang trao đổi.");
        } else if (sentence.contains("正在") || sentence.contains("在")) {
            appendIfEmpty(structure, "Dùng phó từ/giới từ 在 chỉ hành động đang diễn ra tại thời điểm nói hoặc chỉ vị trí tại một địa điểm.");
            context.append("Dùng khi tường thuật việc bạn hoặc ai đó đang làm ngay lúc này, hoặc cho biết vị trí hiện tại.");
        } else if (sentence.contains("了")) {
            appendIfEmpty(structure, "Trợ từ 了 biểu thị hành động đã hoàn thành hoặc trạng thái mới đã thay đổi so với trước.");
            context.append("Dùng khi kể lại việc đã làm xong, hoặc nhận xét một tình huống vừa thay đổi (trời lạnh rồi, đến giờ rồi...).");
            notes.add("Không phải mọi câu quá khứ đều bắt buộc có 了; tránh nhầm với thời quá khứ đơn cứng nhắc.");
        } else if (sentence.contains("吧")) {
            appendIfEmpty(structure, "Trợ từ ngữ khí 吧 cuối câu biến câu thành lời rủ rê, đề nghị nhẹ nhàng hoặc phỏng đoán.");
            context.append("Rất hay dùng với bạn bè, người thân hoặc đồng nghiệp khi gợi ý cùng làm gì đó hoặc xác nhận nhẹ ý kiến.");
        } else if (sentence.contains("你好") || sentence.contains("您好") || sentence.contains("谢谢") || sentence.contains("对不起") || sentence.contains("没关系") || sentence.contains("再见") || sentence.contains("请问")) {
            appendIfEmpty(structure, "Mẫu câu giao tiếp lịch sự dùng trực tiếp để mở đầu, cảm ơn, xin lỗi hoặc chào tạm biệt.");
            context.append("Dùng hằng ngày trong hầu hết mọi ngữ cảnh: gặp gỡ lần đầu, vào cửa hàng, hỏi đường hoặc kết thúc cuộc trò chuyện.");
            if (sentence.contains("您")) {
                notes.add("Dùng 您 (nǐn) thể hiện sự kính trọng với thầy cô, người lớn tuổi, cấp trên hoặc khách hàng.");
            }
        } else if (sentence.contains("是")) {
            appendIfEmpty(structure, "Câu vị ngữ động từ 是 theo cấu trúc A + 是 + B (A là B), nối trực tiếp chủ ngữ với danh từ hoặc cụm danh từ.");
            context.append("Dùng khi giới thiệu bản thân, nghề nghiệp, quốc tịch, đồ vật hoặc xác nhận danh tính.");
            notes.add("Không dùng 是 trước tính từ đơn thuần kiểu “Tôi rất bận” (phải nói 我很忙, không nói *我是很忙).");
        } else if (sentence.contains("有") || sentence.contains("没有")) {
            appendIfEmpty(structure, "Câu với động từ 有 / 没有 diễn tả sở hữu (“có / không có”) hoặc sự tồn tại ở một nơi.");
            context.append("Dùng khi nói về đồ vật mang theo, thành viên gia đình, thời gian rảnh hoặc phủ định hành động chưa xảy ra.");
            notes.add("Phủ định của 有 luôn dùng 没 (没有), tuyệt đối không dùng *不有.");
        } else if (sentence.contains("很") || sentence.contains("太") || sentence.contains("真") || sentence.contains("非常")) {
            appendIfEmpty(structure, "Câu vị ngữ tính từ: Chủ ngữ + phó từ mức độ (很/太/真/非常) + Tính từ.");
            context.append("Dùng để miêu tả trạng thái, cảm xúc, thời tiết hoặc đánh giá sự vật/người trong giao tiếp thường ngày.");
            notes.add("Trong câu miêu tả khẳng định thường thêm 很 để cân bằng nhịp câu (mang nghĩa nhẹ hơn “rất”), tránh câu bị mang sắc thái so sánh ngầm.");
        } else {
            appendIfEmpty(structure, "Trật tự chuẩn tiếng Trung: [Thời gian/Địa điểm] + Chủ ngữ + Động từ/Vị ngữ + Tân ngữ.");
            context.append("Dùng trực tiếp để trao đổi thông tin rõ ràng về hành động, thói quen hoặc sự việc trong ngữ cảnh Bài học.");
        }

        if (meaningVi != null && !meaningVi.isBlank() && context.indexOf("Nghĩa") < 0) {
            context.append(" Phù hợp diễn đạt ý: “").append(meaningVi.trim()).append("”.");
        }

        // Tone sandhi & practical notes
        if (sentence.contains("你好") || sentence.contains("很好") || sentence.contains("我也")) {
            notes.add("Biến điệu thanh 3: khi hai âm tiết thanh 3 đứng liền nhau (như 你好), âm đầu trong lời nói chuyển sang đường nét gần thanh 2 (ní hǎo); cách viết Pinyin chuẩn vẫn là nǐ hǎo.");
        }
        if (sentence.contains("不")) {
            notes.add("Lưu ý chữ 不 (bù): khi đứng trước âm tiết thanh 4 (như 不是, 不去, 不客气) sẽ đọc đổi sang thanh 2 (bú).");
        }
        if (notes.isEmpty()) {
            notes.add("Đọc liền mạch theo cụm từ (Chủ ngữ · Động từ · Tân ngữ) để người nghe bắt đúng trọng âm.");
        }

        return new SentenceUsageExplanationDto(
                sentence,
                structure.toString().trim(),
                context.toString().trim(),
                String.join(" ", notes),
                vocabHighlights
        );
    }

    private DialoguePracticeDto callGeminiDialogue(
            Lesson lesson,
            List<Vocabulary> lessonVocab,
            List<GrammarPoint> lessonGrammar
    ) throws Exception {
        String vocabList = String.join(", ", lessonVocab.stream()
                .map(v -> v.getSimplified() + " (" + v.getPinyin() + ": " + v.getMeaningVi() + ")")
                .toList());
        String grammarList = lessonGrammar.isEmpty()
                ? "Câu trần thuật, câu hỏi cơ bản của bài"
                : String.join("; ", lessonGrammar.stream().map(g -> g.getTitle() + " (" + g.getPattern() + ")").toList());

        String prompt = """
                Bạn là giáo viên tiếng Trung Holyy đang thiết kế một đoạn hội thoại luyện nói theo mô hình: Holyy đọc mẫu từng câu -> học viên đọc theo.
                Bài %d: %s
                Từ vựng của bài (chỉ ưu tiên dùng từ trong danh sách này và từ cơ bản nhất): [%s]
                Ngữ pháp bài: [%s]

                Hãy tạo một đoạn hội thoại tự nhiên 4–5 lượt nói giữa hai người (mỗi lượt là một câu ngắn gọn khác nhau hoàn toàn, KHÔNG lặp lại cùng một câu như chào hỏi hai lần giống hệt nhau), trả về DUY NHẤT 1 JSON object hợp lệ (không markdown):
                {
                  "scenarioTitleVi": "Tiêu đề tình huống ngắn gọn bằng tiếng Việt",
                  "scenarioDescVi": "Mô tả 1 câu bối cảnh giao tiếp để học viên hình dung",
                  "lines": [
                    {
                      "turnIndex": 1,
                      "speakerLabel": "Holyy (Hỏi)",
                      "sentenceZh": "câu tiếng Trung Giản thể ngắn gọn, tự nhiên",
                      "pinyin": "pinyin đầy đủ có dấu thanh",
                      "meaningVi": "nghĩa tiếng Việt tự nhiên",
                      "situationTipVi": "gợi ý ngắn 1 câu về ngữ điệu hoặc tình huống nói câu này"
                    }
                  ]
                }
                """.formatted(
                lesson.getLessonNumber(),
                lesson.getTitle(),
                vocabList,
                grammarList
        );

        String raw = callGeminiJson(List.of(Map.of("text", prompt)), 0.4);
        GeminiDialoguePayload payload = objectMapper.readValue(stripCodeFence(raw), GeminiDialoguePayload.class);
        List<DialogueLineDto> lines = new ArrayList<>();
        Set<String> seenZh = new HashSet<>();
        if (payload.lines() != null) {
            int idx = 1;
            for (GeminiDialogueLinePayload item : payload.lines()) {
                if (item.sentenceZh() == null || item.sentenceZh().isBlank()) continue;
                String trimmedZh = item.sentenceZh().trim();
                String norm = extractHanChars(trimmedZh);
                if (!norm.isEmpty() && !seenZh.add(norm)) {
                    continue;
                }
                lines.add(new DialogueLineDto(
                        idx++,
                        nonBlankOrDefault(item.speakerLabel(), idx % 2 == 0 ? "Holyy · Mở lời" : "Bạn · Đáp lại"),
                        trimmedZh,
                        nonBlankOrDefault(item.pinyin(), ""),
                        nonBlankOrDefault(item.meaningVi(), ""),
                        nonBlankOrDefault(item.situationTipVi(), "Nghe kỹ thanh điệu rồi đọc theo nhịp tự nhiên.")
                ));
            }
        }
        if (lines.isEmpty()) {
            return null;
        }
        return new DialoguePracticeDto(
                lesson.getId(),
                lesson.getLessonNumber(),
                lesson.getTitle(),
                nonBlankOrDefault(payload.scenarioTitleVi(), "Hội thoại tình huống Bài " + lesson.getLessonNumber()),
                nonBlankOrDefault(payload.scenarioDescVi(), "Holyy sẽ đọc trước từng câu trong đoạn hội thoại; bạn hãy lặp lại theo để rèn phát âm."),
                lines
        );
    }

    private DialoguePracticeDto buildLocalDialogue(
            Lesson lesson,
            List<Vocabulary> lessonVocab,
            List<GrammarPoint> lessonGrammar,
            List<Exercise> lessonExercises
    ) {
        List<DialogueLineDto> lines = new ArrayList<>();
        Set<String> seenZh = new HashSet<>();

        // 1. Pull natural pairs from GrammarPoint examples
        for (GrammarPoint gp : lessonGrammar) {
            if (gp.getExamples() == null) continue;
            for (Map<String, String> ex : gp.getExamples()) {
                if (lines.size() >= 5) break;
                addDialogueCandidate(
                        lines, seenZh,
                        ex.get("zh"),
                        ex.get("pinyin"),
                        ex.get("vi"),
                        "Chú ý mẫu câu " + gp.getPattern() + " và lên/xuống giọng ở cuối câu."
                );
            }
        }

        // 2. Pull lesson exercises (REORDER / TRANSLATION / SENTENCE_WRITE)
        for (Exercise ex : lessonExercises) {
            if (lines.size() >= 5) break;
            if (ex.getType() != ExerciseType.REORDER
                    && ex.getType() != ExerciseType.TRANSLATION
                    && ex.getType() != ExerciseType.SENTENCE_WRITE) {
                continue;
            }
            Map<String, Object> prompt = ex.getPrompt();
            String zh = null;
            if (ex.getType() == ExerciseType.SENTENCE_WRITE && prompt.get("sentenceZh") != null) {
                zh = String.valueOf(prompt.get("sentenceZh"));
            } else if (!ex.getAcceptedAnswers().isEmpty()) {
                zh = String.valueOf(ex.getAcceptedAnswers().get(0));
            }
            addDialogueCandidate(
                    lines, seenZh,
                    zh,
                    prompt.get("pinyin") != null ? String.valueOf(prompt.get("pinyin")) : "",
                    prompt.get("meaningVi") != null ? String.valueOf(prompt.get("meaningVi")) : "",
                    "Nghe kỹ nhịp ngắt nghỉ giữa chủ ngữ và vị ngữ rồi lặp lại."
            );
        }

        // 3. Top up from Vocabulary example sentences
        for (Vocabulary v : lessonVocab) {
            if (lines.size() >= 5) break;
            addDialogueCandidate(
                    lines, seenZh,
                    v.getExampleSentenceZh(),
                    v.getExampleSentencePinyin(),
                    v.getExampleSentenceVi(),
                    "Nhấn rõ từ khóa “" + v.getSimplified() + "” (" + v.getPinyin() + ") khi đọc."
            );
        }

        // 4. Ultimate fallback if lesson has only isolated vocab words
        if (lines.isEmpty() && !lessonVocab.isEmpty()) {
            for (Vocabulary v : lessonVocab) {
                if (lines.size() >= 4) break;
                addDialogueCandidate(
                        lines, seenZh,
                        v.getSimplified(),
                        v.getPinyin(),
                        v.getMeaningVi(),
                        "Phát âm rõ ràng thanh điệu của từ vựng trọng tâm."
                );
            }
        }

        return new DialoguePracticeDto(
                lesson.getId(),
                lesson.getLessonNumber(),
                lesson.getTitle(),
                "Hội thoại mẫu Bài " + lesson.getLessonNumber() + " — " + lesson.getTitle(),
                "Holyy sẽ đọc trước từng câu hội thoại theo chủ đề bài học; bạn nghe mẫu và đọc theo để Holyy chấm phát âm.",
                lines
        );
    }

    private static void addDialogueCandidate(
            List<DialogueLineDto> lines,
            Set<String> seenZh,
            String zhRaw,
            String pinyinRaw,
            String viRaw,
            String tipVi
    ) {
        if (zhRaw == null || zhRaw.isBlank()) return;
        String zh = zhRaw.trim();
        String norm = extractHanChars(zh);
        if (norm.isEmpty() || !seenZh.add(norm)) return;
        int turnIndex = lines.size() + 1;
        String speakerLabel = (turnIndex % 2 == 1) ? "Holyy · Lượt " + turnIndex : "Bạn · Lượt " + turnIndex;
        lines.add(new DialogueLineDto(
                turnIndex,
                speakerLabel,
                zh,
                pinyinRaw != null ? pinyinRaw.trim() : "",
                viRaw != null ? viRaw.trim() : "",
                tipVi
        ));
    }

    private DialogueEvaluateResponse callGeminiAudioEvaluation(
            String expectedZh,
            String expectedPinyin,
            String meaningVi,
            byte[] audioBytes,
            String audioMimeType,
            String spokenTranscript
    ) throws Exception {
        String safeMime = (audioMimeType == null || audioMimeType.isBlank()) ? "audio/webm" : audioMimeType;
        String hintTranscript = (spokenTranscript == null || spokenTranscript.isBlank())
                ? "(không có)"
                : spokenTranscript.trim();

        String prompt = """
                Bạn là cô giáo/trợ lý Holyy đang lắng nghe học viên Việt Nam đọc lại một câu hội thoại tiếng Trung và nhận xét trực tiếp.
                Câu mẫu cần đọc: %s
                Pinyin chuẩn: %s
                Nghĩa tiếng Việt: %s
                Gợi ý transcript trình duyệt (có thể sai nhẹ): %s

                Hãy nghe kỹ file ghi âm của học viên:
                1. Chép lại phần tiếng Trung bạn nghe được từ học viên vào "recognizedZh" (nếu học viên im lặng/nhiễu không nghe rõ chữ nào thì để "").
                2. Chấm điểm độ chính xác + thanh điệu + độ trôi chảy (0..100).
                3. Đánh giá từng chữ Hán trong câu mẫu ("charResults"): CORRECT (rõ đúng), NEAR (hơi lệch thanh điệu/phụ âm), MISSED (thiếu hoặc sai hẳn).
                4. Đưa nhận xét ấm áp, cụ thể bằng tiếng Việt để người học cải thiện ngay.

                Trả về DUY NHẤT 1 JSON object hợp lệ (không markdown):
                {
                  "score": <0..100>,
                  "verdict": "EXCELLENT | GOOD | NEEDS_PRACTICE",
                  "recognizedZh": "<tiếng Trung nghe được>",
                  "pronunciationNoteVi": "<nhận xét cụ thể về thanh mẫu, vận mẫu, thanh điệu nào đọc tốt hoặc cần chỉnh>",
                  "intonationNoteVi": "<nhận xét về tốc độ, ngắt nghỉ, sự tự nhiên của cả câu>",
                  "encouragementVi": "<lời động viên & hướng dẫn thực hành tiếp của Holyy>",
                  "charResults": [
                    { "charValue": "<1 chữ Hán trong câu mẫu>", "status": "CORRECT | NEAR | MISSED", "tipVi": "<gợi ý ngắn nếu NEAR/MISSED, hoặc 'Rõ nét'>" }
                  ]
                }
                """.formatted(
                expectedZh,
                expectedPinyin != null ? expectedPinyin : "",
                meaningVi != null ? meaningVi : "",
                hintTranscript
        );

        String base64 = Base64.getEncoder().encodeToString(audioBytes);
        List<Map<String, Object>> parts = List.of(
                Map.of("text", prompt),
                Map.of("inline_data", Map.of(
                        "mime_type", safeMime,
                        "data", base64
                ))
        );

        String raw = callGeminiJson(parts, 0.2);
        GeminiAudioEvalPayload payload = objectMapper.readValue(stripCodeFence(raw), GeminiAudioEvalPayload.class);
        int score = payload.score() == null ? 70 : Math.max(0, Math.min(100, payload.score()));
        String verdict = normalizeDialogueVerdict(payload.verdict(), score);

        List<DialogueCharResultDto> charResults = payload.charResults();
        if (charResults == null || charResults.isEmpty()) {
            charResults = alignHanCharacters(expectedZh, nonBlankOrDefault(payload.recognizedZh(), hintTranscript));
        }

        return new DialogueEvaluateResponse(
                score,
                verdict,
                nonBlankOrDefault(payload.recognizedZh(), ""),
                nonBlankOrDefault(payload.pronunciationNoteVi(), "Hãy chú ý giữ đúng thanh điệu từng âm tiết khi đọc."),
                nonBlankOrDefault(payload.intonationNoteVi(), "Nhịp đọc khá đều, hãy ngắt nhẹ theo cụm nghĩa cho tự nhiên hơn."),
                nonBlankOrDefault(payload.encouragementVi(), "Holyy ghi nhận nỗ lực của bạn! Cứ lặp lại 1–2 lần nữa là rất mượt."),
                charResults,
                "GEMINI_AUDIO",
                0
        );
    }

    private DialogueEvaluateResponse evaluateTranscriptLocally(
            String expectedZh,
            String expectedPinyin,
            String spokenTranscript
    ) {
        String cleanSpoken = spokenTranscript != null ? spokenTranscript.trim() : "";
        List<String> expectedChars = splitHanChars(expectedZh);

        if (cleanSpoken.isBlank()) {
            List<DialogueCharResultDto> missedAll = expectedChars.stream()
                    .map(ch -> new DialogueCharResultDto(ch, "MISSED", "Chưa nhận diện được âm này"))
                    .toList();
            return new DialogueEvaluateResponse(
                    0,
                    "NEEDS_PRACTICE",
                    "",
                    "Holyy chưa nghe rõ giọng nói của bạn (có thể micro quá nhỏ hoặc chưa có tiếng Trung được nhận diện).",
                    "Hãy bấm “Holyy đọc mẫu” để nghe lại trước, sau đó đưa micro gần miệng và đọc to rõ hơn nhé.",
                    "Đừng ngại nhé, bạn thử bấm “Đọc lại câu này” và đọc chậm theo từng chữ thử xem!",
                    missedAll,
                    "SPEECH_TRANSCRIPT_CHECK",
                    0
            );
        }

        List<DialogueCharResultDto> charResults = alignHanCharacters(expectedZh, cleanSpoken);
        long correctCount = charResults.stream().filter(c -> "CORRECT".equals(c.status())).count();
        long nearCount = charResults.stream().filter(c -> "NEAR".equals(c.status())).count();

        int score;
        if (expectedChars.isEmpty()) {
            score = cleanSpoken.equalsIgnoreCase(expectedZh) ? 100 : 70;
        } else {
            double points = correctCount + (nearCount * 0.5);
            score = (int) Math.round((points * 100.0) / expectedChars.size());
            score = Math.max(0, Math.min(100, score));
        }

        String verdict = normalizeDialogueVerdict(null, score);
        List<String> missedChars = charResults.stream()
                .filter(c -> !"CORRECT".equals(c.status()))
                .map(DialogueCharResultDto::charValue)
                .distinct()
                .toList();

        String pronNote;
        String intonationNote;
        String encouragement;
        if (score >= 85) {
            pronNote = "Bạn phát âm rất rõ ràng"
                    + (expectedPinyin != null && !expectedPinyin.isBlank() ? " theo chuẩn " + expectedPinyin : "")
                    + ", các chữ trọng tâm khớp chính xác với câu mẫu.";
            intonationNote = "Nhịp đọc tự nhiên và liền mạch. Bạn có thể giữ tốc độ này để phản xạ giao tiếp.";
            encouragement = "Tuyệt vời! Holyy chấm bạn đọc rất chuẩn câu này, mình chuyển sang lượt hội thoại tiếp theo nhé.";
        } else if (score >= 60) {
            pronNote = "Bạn đã đọc đúng phần lớn câu"
                    + (missedChars.isEmpty() ? "" : ", nhưng cần đọc rõ hơn các chữ: " + String.join("、", missedChars))
                    + ".";
            intonationNote = "Nên ngắt nhẹ giữa các cụm và chú ý giữ đúng độ cao thanh 1, thanh 4 để câu rõ ý hơn.";
            encouragement = "Khá tốt rồi! Nghe lại mẫu của Holyy 1 lần ở chữ chưa rõ rồi đọc lại để đạt trên 85 điểm nhé.";
        } else {
            pronNote = "Một số âm bị mất hoặc lệch so với câu mẫu"
                    + (missedChars.isEmpty() ? "" : " (nhất là: " + String.join("、", missedChars) + ")")
                    + ".";
            intonationNote = "Bạn thử chuyển tốc độ đọc của Holyy sang 0.75x, đọc chậm từng cụm 2–3 chữ rồi ghép cả câu.";
            encouragement = "Cố lên nhé! Chỉ cần nghe chậm lại một chút và đọc dứt khoát từng thanh điệu là tiến bộ ngay.";
        }

        return new DialogueEvaluateResponse(
                score,
                verdict,
                cleanSpoken,
                pronNote,
                intonationNote,
                encouragement,
                charResults,
                "SPEECH_TRANSCRIPT_CHECK",
                0
        );
    }

    private List<DialogueCharResultDto> alignHanCharacters(String expectedZh, String spokenZh) {
        List<String> exp = splitHanChars(expectedZh);
        List<String> spk = splitHanChars(spokenZh);
        if (exp.isEmpty()) {
            return List.of();
        }

        int m = exp.size();
        int n = spk.size();
        int[][] dp = new int[m + 1][n + 1];
        for (int i = m - 1; i >= 0; i--) {
            for (int j = n - 1; j >= 0; j--) {
                if (exp.get(i).equals(spk.get(j))) {
                    dp[i][j] = 1 + dp[i + 1][j + 1];
                } else {
                    dp[i][j] = Math.max(dp[i + 1][j], dp[i][j + 1]);
                }
            }
        }

        boolean[] matchedInOrder = new boolean[m];
        int i = 0;
        int j = 0;
        while (i < m && j < n) {
            if (exp.get(i).equals(spk.get(j))) {
                matchedInOrder[i] = true;
                i++;
                j++;
            } else if (dp[i + 1][j] >= dp[i][j + 1]) {
                i++;
            } else {
                j++;
            }
        }

        Set<String> spokenSet = new HashSet<>(spk);
        List<DialogueCharResultDto> results = new ArrayList<>(m);
        for (int idx = 0; idx < m; idx++) {
            String ch = exp.get(idx);
            if (matchedInOrder[idx]) {
                results.add(new DialogueCharResultDto(ch, "CORRECT", "Đọc đúng & rõ"));
            } else if (spokenSet.contains(ch)) {
                results.add(new DialogueCharResultDto(ch, "NEAR", "Có âm gần giống nhưng lệch nhịp/vị trí"));
            } else {
                results.add(new DialogueCharResultDto(ch, "MISSED", "Chưa nghe rõ âm này"));
            }
        }
        return results;
    }

    private String callGeminiJson(List<Map<String, Object>> parts, double temperature) throws Exception {
        Map<String, Object> body = Map.of(
                "contents", List.of(Map.of("parts", parts)),
                "generationConfig", Map.of(
                        "responseMimeType", "application/json",
                        "temperature", temperature
                )
        );
        RestClient client = RestClient.create();
        String responseStr = client.post()
                .uri(baseUrl + "/models/" + model + ":generateContent")
                .header("x-goog-api-key", apiKey.trim())
                .contentType(MediaType.APPLICATION_JSON)
                .body(body)
                .retrieve()
                .body(String.class);

        JsonNode root = objectMapper.readTree(responseStr);
        return extractCandidateText(root);
    }

    private boolean hasGeminiKey() {
        return apiKey != null && !apiKey.isBlank();
    }

    private static List<Vocabulary> matchSentenceVocab(String sentence, List<Vocabulary> scopedVocab) {
        if (sentence == null || sentence.isBlank() || scopedVocab == null || scopedVocab.isEmpty()) {
            return List.of();
        }
        List<Vocabulary> sorted = new ArrayList<>(scopedVocab);
        sorted.sort((a, b) -> Integer.compare(
                b.getSimplified() != null ? b.getSimplified().length() : 0,
                a.getSimplified() != null ? a.getSimplified().length() : 0
        ));
        List<Vocabulary> hits = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        for (Vocabulary v : sorted) {
            String word = v.getSimplified();
            if (word != null && !word.isBlank() && sentence.contains(word) && seen.add(word)) {
                hits.add(v);
            }
        }
        return hits;
    }

    private static GrammarPoint findMatchingGrammar(String sentence, List<GrammarPoint> lessonGrammar) {
        if (sentence == null || sentence.isBlank() || lessonGrammar == null || lessonGrammar.isEmpty()) {
            return null;
        }
        for (GrammarPoint gp : lessonGrammar) {
            if (gp.getPattern() == null) continue;
            Matcher m = HAN_PATTERN.matcher(gp.getPattern());
            while (m.find()) {
                String token = m.group();
                if (!token.isBlank() && sentence.contains(token)) {
                    return gp;
                }
            }
        }
        return null;
    }

    private static String extractHanChars(String text) {
        if (text == null) return "";
        StringBuilder sb = new StringBuilder();
        Matcher m = HAN_CHAR_PATTERN.matcher(text);
        while (m.find()) {
            sb.append(m.group());
        }
        return sb.toString();
    }

    private static List<String> splitHanChars(String text) {
        if (text == null || text.isBlank()) return List.of();
        List<String> list = new ArrayList<>();
        Matcher m = HAN_CHAR_PATTERN.matcher(text);
        while (m.find()) {
            list.add(m.group());
        }
        return list;
    }

    private static String normalizeDialogueVerdict(String raw, int score) {
        if (raw != null) {
            String upper = raw.trim().toUpperCase(Locale.ROOT);
            if ("EXCELLENT".equals(upper) || "GOOD".equals(upper) || "NEEDS_PRACTICE".equals(upper)) {
                return upper;
            }
        }
        if (score >= 85) return "EXCELLENT";
        if (score >= 60) return "GOOD";
        return "NEEDS_PRACTICE";
    }

    private static void appendIfEmpty(StringBuilder sb, String fallback) {
        if (sb.length() == 0) {
            sb.append(fallback);
        }
    }

    private static String knownPronunciationNote(String sentence) {
        if (sentence == null) {
            return null;
        }

        String normalized = sentence.replaceAll("[\\p{P}\\s]", "");
        if ("你忙吗".equals(normalized)) {
            return "你 đọc là nǐ (thanh 3), còn 忙 đọc là máng (thanh 2). Vì 忙 không phải thanh 3 nên không có biến điệu thanh 3 trong câu này; Pinyin chuẩn là Nǐ máng ma, không đổi thành Ní máng ma.";
        }
        return null;
    }

    private static String nonBlankOrDefault(String value, String fallback) {
        return (value == null || value.isBlank()) ? fallback : value.trim();
    }

    private static String extractCandidateText(JsonNode root) {
        JsonNode parts = root.path("candidates").path(0).path("content").path("parts");
        if (parts.isArray()) {
            for (JsonNode part : parts) {
                if (part.path("thought").asBoolean(false)) {
                    continue;
                }
                String text = part.path("text").asText("");
                if (!text.isBlank()) {
                    return text;
                }
            }
            return parts.path(0).path("text").asText("");
        }
        return "{}";
    }

    private static String stripCodeFence(String text) {
        if (text == null) return "{}";
        String s = text.trim();
        if (s.startsWith("```")) {
            int firstNewline = s.indexOf('\n');
            if (firstNewline > 0) {
                s = s.substring(firstNewline + 1);
            }
            if (s.endsWith("```")) {
                s = s.substring(0, s.length() - 3);
            }
        }
        return s.trim();
    }
}
