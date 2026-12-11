package com.hanzimaster.grading;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.GrammarPoint;
import com.hanzimaster.curriculum.Lesson;
import com.hanzimaster.exercise.ExerciseService;
import com.hanzimaster.grading.dto.GradingDtos.EssayFeedbackDto;
import com.hanzimaster.grading.dto.GradingDtos.HandwritingFeedbackDto;
import com.hanzimaster.grading.dto.GradingDtos.HandwritingWordResult;
import com.hanzimaster.grading.dto.GradingDtos.SentenceCanvasCharResult;
import com.hanzimaster.grading.dto.GradingDtos.SentenceCanvasGradeResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.*;

@Slf4j
@Component
@RequiredArgsConstructor
public class GeminiVisionGrader {

    private final ObjectMapper objectMapper;

    @Value("${app.ai.gemini.api-key:}")
    private String apiKey;

    @Value("${app.ai.gemini.model:gemini-3.5-flash-lite}")
    private String model;

    @Value("${app.ai.gemini.base-url:https://generativelanguage.googleapis.com/v1beta}")
    private String baseUrl;

    private record VisionWordListPayload(
            Integer score,
            String transcribedText,
            List<HandwritingWordResult> wordResults,
            List<String> wrongChars,
            String summaryVi
    ) {
    }

    private record VisionEssayPayload(
            String transcribedText,
            List<String> wrongChars,
            EssayFeedbackDto essayFeedback
    ) {
    }

    public HandwritingFeedbackDto gradeWordListImage(
            Lesson lesson,
            byte[] imageBytes,
            String mimeType,
            List<String> expectedWords
    ) {
        if (apiKey != null && !apiKey.isBlank()) {
            try {
                String prompt = """
                        Bạn là giáo viên tiếng Trung đang chấm ảnh chụp bài tập viết chữ Hán trên giấy của học viên Việt Nam (Bài %d: %s).
                        Danh sách từ đích học viên cần viết: [%s].

                        Hãy quan sát kỹ từng chữ viết tay trong ảnh và trả về đúng JSON hợp lệ (không markdown):
                        {
                          "score": <số nguyên 0..100>,
                          "transcribedText": "toàn bộ chữ Hán bạn đọc được trong ảnh",
                          "wordResults": [
                            {
                              "expectedWord": "từ đích",
                              "recognizedWord": "chữ học viên viết được (hoặc chuỗi rỗng nếu bỏ sót)",
                              "status": "CORRECT | WRONG_CHAR | MISSING | UNCLEAR",
                              "noteVi": "nhận xét ngắn bằng tiếng Việt (vd: viết đúng, viết nhầm bộ thủ, thiếu nét rõ rệt...)"
                            }
                          ],
                          "wrongChars": ["từng chữ Hán đơn bị viết sai hoặc bỏ sót"],
                          "summaryVi": "nhận xét tổng quan ngắn gọn bằng tiếng Việt"
                        }
                        """.formatted(lesson.getLessonNumber(), lesson.getTitle(), String.join(", ", expectedWords));

                String rawJson = callGeminiVision(prompt, imageBytes, mimeType);
                VisionWordListPayload payload = objectMapper.readValue(rawJson, VisionWordListPayload.class);
                int score = payload.score() == null ? 0 : Math.max(0, Math.min(100, payload.score()));
                return new HandwritingFeedbackDto(
                        score,
                        Optional.ofNullable(payload.transcribedText()).orElse(""),
                        payload.wordResults() != null ? payload.wordResults() : List.of(),
                        payload.wrongChars() != null ? payload.wrongChars() : List.of(),
                        null,
                        Optional.ofNullable(payload.summaryVi()).orElse("Đã chấm ảnh tập viết từ vựng."),
                        "GEMINI_VISION",
                        false
                );
            } catch (Exception ex) {
                log.warn("Gemini Vision word-list grading failed, returning fallback: {}", ex.getMessage());
            }
        }

        List<HandwritingWordResult> placeholders = expectedWords.stream()
                .map(w -> new HandwritingWordResult(w, "", "UNCLEAR", "Chưa có GEMINI_API_KEY để OCR ảnh tự động"))
                .toList();
        return new HandwritingFeedbackDto(
                0,
                "",
                placeholders,
                List.of(),
                null,
                "Hệ thống đã lưu ảnh bài viết tay của bạn. Chưa cấu hình GEMINI_API_KEY nên chưa tự nhận diện ảnh — bạn có thể nhập/sửa chữ vừa viết ở ô \"Sửa chữ AI đọc nhầm\" bên dưới để chấm điểm ngay.",
                "VISION_DEMO_FALLBACK",
                false
        );
    }

    public HandwritingFeedbackDto gradeEssayImage(
            Lesson lesson,
            byte[] imageBytes,
            String mimeType,
            List<String> requiredVocab,
            List<String> scopedVocab,
            List<GrammarPoint> grammarPoints
    ) {
        if (apiKey != null && !apiKey.isBlank()) {
            try {
                String grammarSummary = grammarPoints.isEmpty()
                        ? "Ngữ pháp Bài " + lesson.getLessonNumber()
                        : String.join("; ", grammarPoints.stream().map(g -> g.getTitle() + ": " + g.getPattern()).toList());

                String prompt = """
                        Bạn là giáo viên tiếng Trung đang chấm ảnh chụp đoạn văn viết tay trên giấy của học viên Việt Nam.
                        Trình độ hiện tại: Bài %d (%s). Phạm vi từ vựng đã học: [%s].
                        Từ bắt buộc của bài: [%s]. Ngữ pháp trọng tâm: [%s].

                        Hãy đọc toàn bộ chữ viết tay (giữ nguyên lỗi sai chữ nếu học viên viết nhầm) và chấm ngữ pháp, trả về đúng JSON hợp lệ (không markdown):
                        {
                          "transcribedText": "văn bản tiếng Trung đọc được từ ảnh",
                          "wrongChars": ["chữ Hán đơn viết sai chính tả/nhầm chữ nếu có"],
                          "essayFeedback": {
                            "score": <số nguyên 0..100>,
                            "usedRequiredVocab": ["từ bắt buộc đã dùng"],
                            "missingRequiredVocab": ["từ bắt buộc còn thiếu"],
                            "outOfScopeWords": ["từ ngoài phạm vi bài nếu có"],
                            "grammarErrors": [
                              {
                                "originalSegment": "đoạn sai",
                                "correctedSegment": "đoạn sửa đúng",
                                "explanationVi": "giải thích tiếng Việt",
                                "errorType": "GRAMMAR | VOCAB | PUNCTUATION"
                              }
                            ],
                            "naturalVersionZh": "phiên bản tiếng Trung tự nhiên hơn",
                            "naturalVersionPinyin": "pinyin của naturalVersionZh",
                            "encouragementVi": "nhận xét và động viên bằng tiếng Việt",
                            "gradingEngine": "GEMINI_VISION"
                          }
                        }
                        """.formatted(
                        lesson.getLessonNumber(),
                        lesson.getTitle(),
                        String.join(", ", scopedVocab),
                        String.join(", ", requiredVocab),
                        grammarSummary
                );

                String rawJson = callGeminiVision(prompt, imageBytes, mimeType);
                VisionEssayPayload payload = objectMapper.readValue(rawJson, VisionEssayPayload.class);
                EssayFeedbackDto ef = payload.essayFeedback();
                int score = ef != null ? Math.max(0, Math.min(100, ef.score())) : 0;
                EssayFeedbackDto normalizedEf = ef != null
                        ? new EssayFeedbackDto(
                                score,
                                ef.usedRequiredVocab() != null ? ef.usedRequiredVocab() : List.of(),
                                ef.missingRequiredVocab() != null ? ef.missingRequiredVocab() : List.of(),
                                ef.outOfScopeWords() != null ? ef.outOfScopeWords() : List.of(),
                                ef.grammarErrors() != null ? ef.grammarErrors() : List.of(),
                                ef.naturalVersionZh(),
                                ef.naturalVersionPinyin(),
                                ef.encouragementVi(),
                                "GEMINI_VISION"
                        )
                        : null;

                return new HandwritingFeedbackDto(
                        score,
                        Optional.ofNullable(payload.transcribedText()).orElse(""),
                        List.of(),
                        payload.wrongChars() != null ? payload.wrongChars() : List.of(),
                        normalizedEf,
                        normalizedEf != null ? normalizedEf.encouragementVi() : "Đã chấm đoạn văn viết tay.",
                        "GEMINI_VISION",
                        false
                );
            } catch (Exception ex) {
                log.warn("Gemini Vision essay grading failed, returning fallback: {}", ex.getMessage());
            }
        }

        return new HandwritingFeedbackDto(
                0,
                "",
                List.of(),
                List.of(),
                null,
                "Hệ thống đã lưu ảnh đoạn văn viết tay. Chưa cấu hình GEMINI_API_KEY để đọc ảnh tự động — bạn có thể nhập lại đoạn văn vào ô \"Sửa chữ AI đọc nhầm\" bên dưới để chấm ngữ pháp ngay.",
                "VISION_DEMO_FALLBACK",
                false
        );
    }

    public HandwritingFeedbackDto evaluateWordListFromText(String text, List<String> expectedWords) {
        String normalizedText = ExerciseService.normalizeZh(text);
        List<HandwritingWordResult> wordResults = new ArrayList<>();
        Set<String> wrongChars = new LinkedHashSet<>();
        int matched = 0;

        for (String expected : expectedWords) {
            String cleanExpected = ExerciseService.normalizeZh(expected);
            if (!cleanExpected.isEmpty() && normalizedText.contains(cleanExpected)) {
                matched++;
                wordResults.add(new HandwritingWordResult(
                        expected,
                        expected,
                        "CORRECT",
                        "Đã nhận diện khớp với từ đích."
                ));
            } else {
                wordResults.add(new HandwritingWordResult(
                        expected,
                        "",
                        "MISSING",
                        "Chưa thấy từ này trong nội dung đã xác nhận."
                ));
                expected.codePoints()
                        .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                        .mapToObj(cp -> new String(Character.toChars(cp)))
                        .forEach(wrongChars::add);
            }
        }

        int score = expectedWords.isEmpty()
                ? 100
                : (int) Math.round((matched * 100.0) / expectedWords.size());
        String summary = String.format(
                "Đã đối chiếu %d/%d từ vựng đích (%d điểm). %s",
                matched,
                expectedWords.size(),
                score,
                wrongChars.isEmpty()
                        ? "Bạn đã viết đủ toàn bộ từ mục tiêu!"
                        : "Các chữ cần ôn lại: " + String.join(", ", wrongChars) + "."
        );

        return new HandwritingFeedbackDto(
                score,
                text.trim(),
                wordResults,
                new ArrayList<>(wrongChars),
                null,
                summary,
                "SELF_REVIEW_TEXT",
                false
        );
    }

    public SentenceCanvasGradeResponse gradeSentenceCanvas(
            String expectedSentence,
            byte[] imageBytes,
            String mimeType,
            boolean blindMode
    ) {
        List<String> expectedChars = extractHanziChars(expectedSentence);
        if (expectedChars.isEmpty()) {
            return new SentenceCanvasGradeResponse(
                    0,
                    "",
                    List.of(),
                    List.of(),
                    "Câu mẫu không có chữ Hán nào để chấm.",
                    "CANVAS_SELF_CHECK",
                    blindMode,
                    0,
                    0
            );
        }

        boolean hasKey = apiKey != null && !apiKey.isBlank();
        String fallbackReason;
        if (hasKey) {
            try {
                String prompt = buildSentenceCanvasPrompt(expectedSentence, expectedChars, blindMode);
                String rawJson = callGeminiVision(prompt, imageBytes, mimeType);
                return parseSentenceCanvasResponse(rawJson, expectedChars, blindMode);
            } catch (Exception e) {
                log.warn("Gemini Vision sentence canvas failed, falling back to self-check: {}", e.getMessage());
                fallbackReason = "Không gọi được Gemini Vision lúc này (" + model + ") — Bạn hãy tự đối chiếu bài viết với đáp án và đánh dấu chữ nào bị quên nhé!";
            }
        } else {
            fallbackReason = "Chưa phát hiện GEMINI_API_KEY trong tiến trình backend — Bạn hãy mở terminal mới (hoặc đặt $env:GEMINI_API_KEY) rồi chạy lại backend. Hiện tại bạn có thể tự đối chiếu và đánh dấu chữ quên bên dưới!";
        }

        List<SentenceCanvasCharResult> fallbackResults = expectedChars.stream()
                .map(ch -> new SentenceCanvasCharResult(
                        ch,
                        "SELF_CHECK",
                        "Chưa chấm tự động — hãy đối chiếu nét viết của bạn với chữ \"" + ch + "\""
                ))
                .toList();

        return new SentenceCanvasGradeResponse(
                0,
                "",
                fallbackResults,
                List.of(),
                fallbackReason,
                "CANVAS_SELF_CHECK",
                blindMode,
                0,
                0
        );
    }

    private String buildSentenceCanvasPrompt(String expectedSentence, List<String> expectedChars, boolean blindMode) {
        return """
                You are a patient, accurate Chinese calligraphy and Mandarin teacher grading a student's digital handwriting canvas.
                The student wrote the ENTIRE Chinese sentence by hand (mouse/trackpad/stylus) on a grid board, from left to right (wrapping top to bottom if multiple rows).
                Expected sentence: "%s"
                Expected Hanzi characters in exact order (%d chars): %s
                Practice mode: %s

                Carefully inspect every handwritten character in the image and respond ONLY with a valid JSON object (no markdown fences) using this schema:
                {
                  "score": <integer 0-100>,
                  "recognizedSentence": "<Chinese characters actually written by the student, left-to-right>",
                  "charResults": [
                    {
                      "expectedChar": "<single expected Hanzi from expected list>",
                      "status": "<CORRECT | WRONG | MISSING>",
                      "commentVi": "<short Vietnamese comment>"
                    }
                  ],
                  "overallCommentVi": "<1-2 sentences of warm, constructive feedback in Vietnamese>"
                }

                Grading rules:
                - Produce exactly %d items in "charResults", matching the expected Hanzi characters in order.
                - Be reasonably forgiving of slight mouse/touch shakiness if the strokes, radicals, and structure clearly form the target character -> mark "CORRECT".
                - Mark "WRONG" if a different character was written, a radical is missing/wrong, or strokes are illegible/severely malformed; explain briefly in Vietnamese in "commentVi".
                - Mark "MISSING" if the slot/character was skipped or left blank; set "commentVi" to "Chưa viết chữ này".
                - Score fairly: roughly (correctCount / totalExpected) * 100, adjusted slightly for stroke clarity.
                """.formatted(
                expectedSentence,
                expectedChars.size(),
                String.join(" ", expectedChars),
                blindMode ? "Blind memory recall (no watermark guide)" : "Faint guide trace mode",
                expectedChars.size()
        );
    }

    private SentenceCanvasGradeResponse parseSentenceCanvasResponse(
            String rawJson,
            List<String> expectedChars,
            boolean blindMode
    ) throws Exception {
        JsonNode node = objectMapper.readTree(rawJson);
        String recognizedSentence = node.path("recognizedSentence").asText("");
        String overallCommentVi = node.path("overallCommentVi").asText("Đã chấm xong bài viết câu của bạn.");

        JsonNode resultsArray = node.path("charResults");
        List<SentenceCanvasCharResult> normalizedResults = new ArrayList<>();
        Set<String> wrongSet = new LinkedHashSet<>();
        int correctCount = 0;

        for (int i = 0; i < expectedChars.size(); i++) {
            String expected = expectedChars.get(i);
            String status = "MISSING";
            String commentVi = "Chưa nhận diện được chữ này.";

            if (resultsArray.isArray() && i < resultsArray.size()) {
                JsonNode item = resultsArray.get(i);
                String rawStatus = item.path("status").asText("WRONG").trim().toUpperCase(Locale.ROOT);
                if ("CORRECT".equals(rawStatus) || "WRONG".equals(rawStatus) || "MISSING".equals(rawStatus)) {
                    status = rawStatus;
                } else {
                    status = "WRONG";
                }
                String parsedComment = item.path("commentVi").asText("").trim();
                if (!parsedComment.isEmpty()) {
                    commentVi = parsedComment;
                } else if ("CORRECT".equals(status)) {
                    commentVi = "Viết đúng cấu trúc chữ.";
                }
            }

            if ("CORRECT".equals(status)) {
                correctCount++;
            } else {
                wrongSet.add(expected);
            }
            normalizedResults.add(new SentenceCanvasCharResult(expected, status, commentVi));
        }

        int fallbackScore = expectedChars.isEmpty() ? 0 : Math.round((correctCount * 100.0f) / expectedChars.size());
        int score = node.hasNonNull("score") ? Math.max(0, Math.min(100, node.get("score").asInt(fallbackScore))) : fallbackScore;

        return new SentenceCanvasGradeResponse(
                score,
                recognizedSentence.trim(),
                normalizedResults,
                new ArrayList<>(wrongSet),
                overallCommentVi.trim(),
                "GEMINI_VISION",
                blindMode,
                0,
                0
        );
    }

    private List<String> extractHanziChars(String sentence) {
        if (sentence == null || sentence.isBlank()) {
            return List.of();
        }
        List<String> chars = new ArrayList<>();
        sentence.codePoints()
                .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                .mapToObj(cp -> new String(Character.toChars(cp)))
                .forEach(chars::add);
        return chars;
    }

    private String callGeminiVision(String prompt, byte[] imageBytes, String mimeType) throws Exception {
        String base64 = Base64.getEncoder().encodeToString(imageBytes);
        Map<String, Object> body = Map.of(
                "contents", List.of(Map.of(
                        "parts", List.of(
                                Map.of("text", prompt),
                                Map.of("inline_data", Map.of(
                                        "mime_type", mimeType,
                                        "data", base64
                                ))
                        )
                )),
                "generationConfig", Map.of(
                        "responseMimeType", "application/json",
                        "temperature", 0.1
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
        return stripCodeFence(rawJson);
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
