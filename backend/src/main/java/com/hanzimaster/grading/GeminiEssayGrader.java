package com.hanzimaster.grading;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.GrammarPoint;
import com.hanzimaster.curriculum.Lesson;
import com.hanzimaster.exercise.dto.ExerciseDtos.PassageTranslationGradeResponse;
import com.hanzimaster.grading.dto.GradingDtos.EssayFeedbackDto;
import com.hanzimaster.grading.dto.GradingDtos.GrammarErrorItem;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.text.Normalizer;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

@Slf4j
@Component
@RequiredArgsConstructor
public class GeminiEssayGrader {

    private static final Pattern LATIN_WORD_PATTERN = Pattern.compile("[A-Za-z]{2,}");

    private final ObjectMapper objectMapper;

    @Value("${app.ai.gemini.api-key:}")
    private String apiKey;

    @Value("${app.ai.gemini.model:gemini-3.5-flash-lite}")
    private String model;

    @Value("${app.ai.gemini.base-url:https://generativelanguage.googleapis.com/v1beta}")
    private String baseUrl;

    private record GeminiPayload(
            Integer score,
            List<String> outOfScopeWords,
            List<GrammarErrorItem> grammarErrors,
            String naturalVersionZh,
            String naturalVersionPinyin,
            String encouragementVi
    ) {
    }

    public EssayFeedbackDto grade(
            Lesson lesson,
            String essayText,
            List<String> requiredVocab,
            List<String> scopedVocabWords,
            List<GrammarPoint> grammarPoints
    ) {
        String trimmed = essayText.trim();
        List<String> used = new ArrayList<>();
        List<String> missing = new ArrayList<>();
        for (String word : requiredVocab) {
            if (word != null && !word.isBlank()) {
                if (trimmed.contains(word.trim())) {
                    used.add(word.trim());
                } else {
                    missing.add(word.trim());
                }
            }
        }

        if (apiKey != null && !apiKey.isBlank()) {
            try {
                return callGemini(lesson, trimmed, requiredVocab, scopedVocabWords, grammarPoints, used, missing);
            } catch (Exception ex) {
                log.warn("Gemini essay grading failed, falling back to local grader: {}", ex.getMessage());
            }
        }

        return gradeLocally(lesson, trimmed, requiredVocab, used, missing);
    }

    private EssayFeedbackDto callGemini(
            Lesson lesson,
            String essayText,
            List<String> requiredVocab,
            List<String> scopedVocabWords,
            List<GrammarPoint> grammarPoints,
            List<String> used,
            List<String> missing
    ) throws Exception {
        String grammarSummary = grammarPoints.isEmpty()
                ? "Ngữ pháp cơ bản Bài " + lesson.getLessonNumber()
                : String.join("; ", grammarPoints.stream().map(g -> g.getTitle() + ": " + g.getPattern()).toList());

        String prompt = """
                Bạn là giáo viên tiếng Trung đang chấm bài viết cho học viên Việt Nam học Giáo trình Hán ngữ 3.0.
                Trình độ hiện tại: Bài %d (%s). Chỉ được gợi ý sửa câu dùng từ vựng trong phạm vi Bài 1..%d: [%s].
                Từ vựng bắt buộc của bài: [%s].
                Ngữ pháp trọng tâm: [%s].

                Bài viết của học viên:
                \"\"\"
                %s
                \"\"\"

                Hãy trả về đúng JSON hợp lệ (không markdown) theo schema:
                {
                  "score": <số nguyên 0..100>,
                  "outOfScopeWords": ["từ nằm ngoài phạm vi bài nếu có"],
                  "grammarErrors": [
                    {
                      "originalSegment": "đoạn sai trong bài",
                      "correctedSegment": "đoạn sửa lại đúng",
                      "explanationVi": "giải thích ngắn gọn dễ hiểu bằng tiếng Việt",
                      "errorType": "GRAMMAR | VOCAB | PUNCTUATION"
                    }
                  ],
                  "naturalVersionZh": "phiên bản tiếng Trung tự nhiên hơn phù hợp trình độ Bài %d",
                  "naturalVersionPinyin": "pinyin đầy đủ của naturalVersionZh",
                  "encouragementVi": "lời nhận xét & động viên cụ thể bằng tiếng Việt"
                }
                """.formatted(
                lesson.getLessonNumber(),
                lesson.getTitle(),
                lesson.getLessonNumber(),
                String.join(", ", scopedVocabWords),
                String.join(", ", requiredVocab),
                grammarSummary,
                essayText,
                lesson.getLessonNumber()
        );

        Map<String, Object> body = Map.of(
                "contents", List.of(Map.of("parts", List.of(Map.of("text", prompt)))),
                "generationConfig", Map.of(
                        "responseMimeType", "application/json",
                        "temperature", 0.2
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
        String rawJson = extractCandidateText(root);

        String cleanedJson = stripCodeFence(rawJson);
        GeminiPayload payload = objectMapper.readValue(cleanedJson, GeminiPayload.class);

        int score = payload.score() == null ? 75 : Math.max(0, Math.min(100, payload.score()));
        return new EssayFeedbackDto(
                score,
                used,
                missing,
                payload.outOfScopeWords() != null ? payload.outOfScopeWords() : List.of(),
                payload.grammarErrors() != null ? payload.grammarErrors() : List.of(),
                payload.naturalVersionZh(),
                payload.naturalVersionPinyin(),
                payload.encouragementVi(),
                "GEMINI_AI"
        );
    }

    private EssayFeedbackDto gradeLocally(
            Lesson lesson,
            String essayText,
            List<String> requiredVocab,
            List<String> used,
            List<String> missing
    ) {
        long hanCharCount = essayText.codePoints()
                .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                .count();

        List<GrammarErrorItem> errors = new ArrayList<>();

        // Rule 1: Using 什么 or 哪 together with 吗 in the same clause
        for (String clause : essayText.split("[。？！?!\n]")) {
            String trimmedClause = clause.trim();
            if ((trimmedClause.contains("什么") || trimmedClause.contains("哪")) && trimmedClause.contains("吗")) {
                errors.add(new GrammarErrorItem(
                        trimmedClause,
                        trimmedClause.replace("吗", ""),
                        "Câu đã có đại từ nghi vấn (什么 / 哪) thì KHÔNG dùng thêm trợ từ 吗 ở cuối câu.",
                        "GRAMMAR"
                ));
            }
        }

        // Rule 2: Mixing Latin/Pinyin into Chinese essay
        Matcher latinMatcher = LATIN_WORD_PATTERN.matcher(essayText);
        if (latinMatcher.find()) {
            errors.add(new GrammarErrorItem(
                    latinMatcher.group(),
                    "(Viết bằng chữ Hán)",
                    "Bạn đang gõ lẫn chữ Latin/Pinyin (" + latinMatcher.group() + "). Hãy thử chuyển hoàn toàn sang chữ Hán để nhớ mặt chữ tốt hơn.",
                    "VOCAB"
            ));
        }

        // Rule 3: Ending punctuation
        if (hanCharCount > 0 && !essayText.matches(".*[。？！]$")) {
            errors.add(new GrammarErrorItem(
                    essayText.length() > 12 ? "..." + essayText.substring(essayText.length() - 12) : essayText,
                    essayText + "。",
                    "Nên kết thúc câu tiếng Trung bằng dấu chấm tròn (。) hoặc dấu hỏi/chấm than toàn giác (？/！).",
                    "PUNCTUATION"
            ));
        }

        double vocabCoverage = requiredVocab.isEmpty()
                ? 1.0
                : (double) used.size() / requiredVocab.size();
        int vocabScore = (int) Math.round(vocabCoverage * 55);
        int lengthScore = (int) Math.min(35, Math.round((hanCharCount / 20.0) * 35));
        int baseGrammar = 10;
        int deduction = errors.size() * 8;
        int score = (int) Math.max(15, Math.min(100, vocabScore + lengthScore + baseGrammar - deduction));

        String encouragement = String.format(
                "Bạn đã viết %d chữ Hán và dùng %d/%d từ bắt buộc của Bài %d. %s",
                hanCharCount,
                used.size(),
                requiredVocab.size(),
                lesson.getLessonNumber(),
                missing.isEmpty()
                        ? "Rất tốt! (Mẹo: cấu hình GEMINI_API_KEY để nhận thêm nhận xét ngữ pháp chuyên sâu từ Gemini AI.)"
                        : "Hãy thử bổ sung thêm các từ còn thiếu: " + String.join(", ", missing) + "."
        );

        return new EssayFeedbackDto(
                score,
                used,
                missing,
                List.of(),
                errors,
                null,
                null,
                encouragement,
                "RULE_BASED_LOCAL"
        );
    }

    private record GeminiPassagePayload(
            Integer score,
            String verdict,
            String feedbackVi,
            List<String> missingPointsVi,
            List<String> mistranslationsVi
    ) {
    }

    public PassageTranslationGradeResponse gradePassageTranslation(
            String passageZh,
            String referenceVi,
            List<String> keyPointsVi,
            String userTranslationVi
    ) {
        if (apiKey != null && !apiKey.isBlank()) {
            try {
                return callGeminiPassageTranslation(passageZh, referenceVi, keyPointsVi, userTranslationVi);
            } catch (Exception ex) {
                log.warn("Gemini passage translation grading failed, falling back to local keypoint check: {}", ex.getMessage());
            }
        }
        return gradePassageLocally(referenceVi, keyPointsVi, userTranslationVi);
    }

    private PassageTranslationGradeResponse callGeminiPassageTranslation(
            String passageZh,
            String referenceVi,
            List<String> keyPointsVi,
            String userTranslationVi
    ) throws Exception {
        String keyPointsText = (keyPointsVi == null || keyPointsVi.isEmpty())
                ? "(Đối chiếu trực tiếp theo bản dịch tham khảo)"
                : String.join("; ", keyPointsVi);

        String prompt = """
                Bạn là giáo viên tiếng Trung đang chấm bài tập đọc hiểu & dịch đoạn văn từ tiếng Trung sang tiếng Việt cho học viên Việt Nam.
                Đoạn văn tiếng Trung gốc:
                \"\"\"
                %s
                \"\"\"

                Bản dịch tiếng Việt tham khảo:
                \"\"\"
                %s
                \"\"\"

                Các ý chính cần dịch đủ: [%s].

                Bản dịch của học viên:
                \"\"\"
                %s
                \"\"\"

                Hãy đánh giá độ chính xác, đầy đủ ý và độ tự nhiên của bản dịch tiếng Việt. Chấp nhận các cách diễn đạt tự nhiên tương đương về nghĩa (ví dụ "mình/tôi", "bạn/cậu", "không bận lắm/không quá bận").
                Trả về DUY NHẤT JSON hợp lệ (không markdown) theo schema:
                {
                  "score": <số nguyên 0..100>,
                  "verdict": "EXCELLENT | GOOD | NEEDS_IMPROVEMENT",
                  "feedbackVi": "<1-2 câu nhận xét cụ thể, khích lệ bằng tiếng Việt>",
                  "missingPointsVi": ["ý bị dịch thiếu nếu có"],
                  "mistranslationsVi": ["chi tiết dịch sai nghĩa/ngược nghĩa nếu có, ghi ngắn gọn: 'câu gốc -> học viên dịch sai thành...'"]
                }
                """.formatted(
                passageZh,
                referenceVi != null ? referenceVi : "",
                keyPointsText,
                userTranslationVi
        );

        Map<String, Object> body = Map.of(
                "contents", List.of(Map.of("parts", List.of(Map.of("text", prompt)))),
                "generationConfig", Map.of(
                        "responseMimeType", "application/json",
                        "temperature", 0.2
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
        String cleanedJson = stripCodeFence(extractCandidateText(root));
        GeminiPassagePayload payload = objectMapper.readValue(cleanedJson, GeminiPassagePayload.class);

        int score = payload.score() == null ? 75 : Math.max(0, Math.min(100, payload.score()));
        String verdict = normalizeVerdict(payload.verdict(), score);
        String feedbackVi = (payload.feedbackVi() == null || payload.feedbackVi().isBlank())
                ? "Đã chấm xong bản dịch của bạn."
                : payload.feedbackVi().trim();

        return new PassageTranslationGradeResponse(
                score,
                verdict,
                feedbackVi,
                payload.missingPointsVi() != null ? payload.missingPointsVi() : List.of(),
                payload.mistranslationsVi() != null ? payload.mistranslationsVi() : List.of(),
                referenceVi,
                "GEMINI_AI",
                0
        );
    }

    private PassageTranslationGradeResponse gradePassageLocally(
            String referenceVi,
            List<String> keyPointsVi,
            String userTranslationVi
    ) {
        String normalizedUser = normalizeVietnamese(userTranslationVi);
        List<String> targets = (keyPointsVi != null && !keyPointsVi.isEmpty())
                ? keyPointsVi
                : splitReferenceClauses(referenceVi);

        if (targets.isEmpty()) {
            int score = normalizedUser.isBlank() ? 0 : 80;
            return new PassageTranslationGradeResponse(
                    score,
                    normalizeVerdict(null, score),
                    "Đã ghi nhận bản dịch của bạn. Hãy đối chiếu với bản dịch tham khảo bên dưới!",
                    List.of(),
                    List.of(),
                    referenceVi,
                    "LOCAL_KEYPOINT_CHECK",
                    0
            );
        }

        List<String> missing = new ArrayList<>();
        int matched = 0;
        for (String point : targets) {
            if (isKeyPointCovered(normalizedUser, point)) {
                matched++;
            } else {
                missing.add(point);
            }
        }

        int score = (int) Math.round((matched * 100.0) / targets.size());
        score = Math.max(0, Math.min(100, score));
        String verdict = normalizeVerdict(null, score);
        String feedback = String.format(
                "Bản dịch của bạn đã truyền đạt được %d/%d ý chính của đoạn văn. %s",
                matched,
                targets.size(),
                missing.isEmpty()
                        ? "Rất đầy đủ và sát nghĩa!"
                        : "Hãy kiểm tra thêm các ý còn thiếu hoặc so sánh với bản dịch mẫu bên dưới."
        );

        return new PassageTranslationGradeResponse(
                score,
                verdict,
                feedback,
                missing,
                List.of(),
                referenceVi,
                "LOCAL_KEYPOINT_CHECK",
                0
        );
    }

    private static boolean isKeyPointCovered(String normalizedUser, String keyPointVi) {
        if (normalizedUser.isBlank() || keyPointVi == null || keyPointVi.isBlank()) {
            return false;
        }
        String normPoint = normalizeVietnamese(keyPointVi);
        if (normPoint.isBlank()) return false;
        if (normalizedUser.contains(normPoint)) {
            return true;
        }
        // Check significant content words (>= 2 chars) inside the key point
        String[] words = normPoint.split("\\s+");
        List<String> tokens = new ArrayList<>();
        for (String w : words) {
            if (w.length() >= 2) {
                tokens.add(w);
            }
        }
        if (tokens.isEmpty()) return false;
        int hits = 0;
        for (String tok : tokens) {
            if (normalizedUser.contains(tok)) {
                hits++;
            }
        }
        return (double) hits / tokens.size() >= 0.6;
    }

    private static List<String> splitReferenceClauses(String referenceVi) {
        if (referenceVi == null || referenceVi.isBlank()) return List.of();
        List<String> list = new ArrayList<>();
        for (String part : referenceVi.split("[.!?;,]+")) {
            String trimmed = part.trim();
            if (trimmed.length() >= 4) {
                list.add(trimmed);
            }
        }
        return list;
    }

    private static String normalizeVietnamese(String text) {
        if (text == null) return "";
        String lower = text.toLowerCase(Locale.ROOT)
                .replace('đ', 'd');
        String decomposed = Normalizer.normalize(lower, Normalizer.Form.NFD);
        return decomposed
                .replaceAll("\\p{InCombiningDiacriticalMarks}+", "")
                .replaceAll("[^a-z0-9\\s]", " ")
                .replaceAll("\\s+", " ")
                .trim();
    }

    private static String normalizeVerdict(String raw, int score) {
        if (raw != null) {
            String upper = raw.trim().toUpperCase(Locale.ROOT);
            if ("EXCELLENT".equals(upper) || "GOOD".equals(upper) || "NEEDS_IMPROVEMENT".equals(upper)) {
                return upper;
            }
        }
        if (score >= 85) return "EXCELLENT";
        if (score >= 60) return "GOOD";
        return "NEEDS_IMPROVEMENT";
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
        return "";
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
