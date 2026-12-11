package com.hanzimaster.translation;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationDirection;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationResultDto;
import com.hanzimaster.translation.dto.TranslationDtos.VocabBreakdownItem;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.util.Base64;
import java.util.List;
import java.util.Map;
import java.util.Optional;

@Slf4j
@Component
@RequiredArgsConstructor
public class GeminiTranslationClient implements TranslationEngine {

    private final ObjectMapper objectMapper;

    @Value("${app.ai.gemini.api-key:}")
    private String apiKey;

    @Value("${app.ai.gemini.model:gemini-3.5-flash-lite}")
    private String model;

    @Value("${app.ai.gemini.base-url:https://generativelanguage.googleapis.com/v1beta}")
    private String baseUrl;

    private record GeminiTranslationPayload(
            String sourceText,
            String sourceLang,
            String targetLang,
            String translatedText,
            String pinyin,
            List<VocabBreakdownItem> vocabBreakdown,
            String grammarNoteVi,
            List<String> alternatives
    ) {
    }

    @Override
    public boolean isAiEnabled() {
        return apiKey != null && !apiKey.isBlank();
    }

    @Override
    public String getModel() {
        return model;
    }

    @Override
    public Optional<TranslationResultDto> translateText(String text, TranslationDirection direction) {
        if (!isAiEnabled()) {
            return Optional.empty();
        }
        try {
            String prompt = """
                    Bạn là trợ lý dịch thuật song ngữ Trung (Giản thể) ↔ Việt dành cho học viên Việt Nam.
                    Hướng dịch yêu cầu: %s
                    - AUTO: nếu đầu vào là tiếng Trung (hoặc chứa Hán tự) thì dịch sang tiếng Việt; nếu là tiếng Việt (hoặc Pinyin/ngôn ngữ khác) thì dịch sang tiếng Trung Giản thể tự nhiên.
                    - ZH_TO_VI: dịch sang tiếng Việt.
                    - VI_TO_ZH: dịch sang tiếng Trung Giản thể.

                    Nội dung cần dịch:
                    \"\"\"
                    %s
                    \"\"\"

                    Trả về đúng 1 JSON object hợp lệ (không bọc markdown):
                    {
                      "sourceText": "nguyên văn đầu vào",
                      "sourceLang": "zh | vi",
                      "targetLang": "vi | zh",
                      "translatedText": "bản dịch tự nhiên, chính xác ngữ cảnh",
                      "pinyin": "pinyin đầy đủ có dấu thanh cho phần tiếng Trung (của sourceText nếu là zh, hoặc của translatedText nếu đích là zh)",
                      "vocabBreakdown": [
                        {
                          "hanzi": "từ/cụm chữ Hán trọng tâm (3-8 từ)",
                          "pinyin": "pinyin",
                          "meaningVi": "nghĩa tiếng Việt",
                          "noteVi": "ghi chú ngắn cách dùng/bộ thủ nếu hữu ích"
                        }
                      ],
                      "grammarNoteVi": "giải thích ngắn cấu trúc ngữ pháp hoặc sắc thái câu bằng tiếng Việt",
                      "alternatives": ["1-2 cách diễn đạt tương đương tự nhiên khác"]
                    }
                    """.formatted(directionInstruction(direction), text);

            List<Map<String, Object>> parts = List.of(Map.of("text", prompt));
            GeminiTranslationPayload payload = callGemini(parts);
            return Optional.of(toDto("TEXT", "GEMINI_AI", text, payload));
        } catch (Exception ex) {
            log.warn("Gemini text translation failed, will fallback: {}", ex.getMessage());
            return Optional.empty();
        }
    }

    @Override
    public Optional<TranslationResultDto> translateImage(
            byte[] imageBytes,
            String mimeType,
            TranslationDirection direction
    ) {
        if (!isAiEnabled()) {
            return Optional.empty();
        }
        try {
            String prompt = """
                    Bạn là trợ lý OCR & dịch thuật song ngữ Trung (Giản thể) ↔ Việt qua hình ảnh cho học viên Việt Nam.
                    Hướng dịch yêu cầu: %s
                    1. Đọc chính xác toàn bộ chữ in hoặc chữ viết tay rõ ràng có trong ảnh (trích nguyên văn vào "sourceText"). Nếu ảnh không có chữ đọc được, ghi rõ ở "grammarNoteVi".
                    2. Nếu là tiếng Trung thì dịch sang tiếng Việt; nếu là tiếng Việt (hoặc ngôn ngữ khác theo hướng VI_TO_ZH) thì dịch sang tiếng Trung Giản thể.
                    3. Luôn cung cấp đầy đủ "pinyin" có dấu thanh cho phần tiếng Trung và trích xuất 3-8 từ khóa trọng tâm vào "vocabBreakdown".

                    Trả về đúng 1 JSON object hợp lệ (không markdown):
                    {
                      "sourceText": "toàn bộ văn bản đọc được từ ảnh",
                      "sourceLang": "zh | vi",
                      "targetLang": "vi | zh",
                      "translatedText": "bản dịch tự nhiên, chính xác",
                      "pinyin": "pinyin đầy đủ có dấu thanh cho phần tiếng Trung",
                      "vocabBreakdown": [
                        {
                          "hanzi": "từ tiếng Trung",
                          "pinyin": "pinyin",
                          "meaningVi": "nghĩa tiếng Việt",
                          "noteVi": "ghi chú ngắn"
                        }
                      ],
                      "grammarNoteVi": "tóm tắt ngữ cảnh trong ảnh hoặc ghi chú ngữ pháp bằng tiếng Việt",
                      "alternatives": ["1-2 cách diễn đạt khác nếu phù hợp"]
                    }
                    """.formatted(directionInstruction(direction));

            String base64 = Base64.getEncoder().encodeToString(imageBytes);
            List<Map<String, Object>> parts = List.of(
                    Map.of("text", prompt),
                    Map.of("inline_data", Map.of(
                            "mime_type", mimeType,
                            "data", base64
                    ))
            );
            GeminiTranslationPayload payload = callGemini(parts);
            return Optional.of(toDto("IMAGE", "GEMINI_VISION", "", payload));
        } catch (Exception ex) {
            log.warn("Gemini image translation failed: {}", ex.getMessage());
            return Optional.empty();
        }
    }

    @Override
    public Optional<TranslationResultDto> translateAudio(
            byte[] audioBytes,
            String mimeType,
            TranslationDirection direction
    ) {
        if (!isAiEnabled()) {
            return Optional.empty();
        }
        try {
            String prompt = """
                    Bạn là trợ lý nhận diện giọng nói (Speech-to-Text) & dịch thuật song ngữ Trung ↔ Việt cho học viên Việt Nam.
                    Hướng dịch yêu cầu: %s
                    1. Chép lại chính xác lời nói trong file âm thanh vào "sourceText" (tiếng Trung Giản thể hoặc tiếng Việt đúng theo âm thanh).
                    2. Dịch tự nhiên, chuẩn xác sang ngôn ngữ đích vào "translatedText".
                    3. Luôn cung cấp đầy đủ "pinyin" có dấu thanh cho phần tiếng Trung và trích xuất các từ khóa quan trọng vào "vocabBreakdown".

                    Trả về đúng 1 JSON object hợp lệ (không markdown):
                    {
                      "sourceText": "nội dung nghe được từ giọng nói",
                      "sourceLang": "zh | vi",
                      "targetLang": "vi | zh",
                      "translatedText": "bản dịch tự nhiên",
                      "pinyin": "pinyin đầy đủ có dấu thanh cho phần tiếng Trung",
                      "vocabBreakdown": [
                        {
                          "hanzi": "từ tiếng Trung",
                          "pinyin": "pinyin",
                          "meaningVi": "nghĩa tiếng Việt",
                          "noteVi": "ghi chú phát âm hoặc cách dùng"
                        }
                      ],
                      "grammarNoteVi": "ghi chú ngữ pháp/ngữ điệu giao tiếp bằng tiếng Việt",
                      "alternatives": ["1-2 câu nói tự nhiên tương đương khác"]
                    }
                    """.formatted(directionInstruction(direction));

            String base64 = Base64.getEncoder().encodeToString(audioBytes);
            List<Map<String, Object>> parts = List.of(
                    Map.of("text", prompt),
                    Map.of("inline_data", Map.of(
                            "mime_type", mimeType,
                            "data", base64
                    ))
            );
            GeminiTranslationPayload payload = callGemini(parts);
            return Optional.of(toDto("VOICE", "GEMINI_AUDIO", "", payload));
        } catch (Exception ex) {
            log.warn("Gemini audio translation failed: {}", ex.getMessage());
            return Optional.empty();
        }
    }

    private GeminiTranslationPayload callGemini(List<Map<String, Object>> parts) throws Exception {
        Map<String, Object> body = Map.of(
                "contents", List.of(Map.of("parts", parts)),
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
        String rawJson = stripCodeFence(extractCandidateText(root));
        return objectMapper.readValue(rawJson, GeminiTranslationPayload.class);
    }

    private static TranslationResultDto toDto(
            String mode,
            String engine,
            String fallbackSource,
            GeminiTranslationPayload p
    ) {
        return new TranslationResultDto(
                mode,
                Optional.ofNullable(p.sourceText()).filter(s -> !s.isBlank()).orElse(fallbackSource),
                Optional.ofNullable(p.sourceLang()).filter(s -> !s.isBlank()).orElse("zh"),
                Optional.ofNullable(p.targetLang()).filter(s -> !s.isBlank()).orElse("vi"),
                Optional.ofNullable(p.translatedText()).orElse(""),
                Optional.ofNullable(p.pinyin()).orElse(""),
                p.vocabBreakdown() != null ? p.vocabBreakdown() : List.of(),
                Optional.ofNullable(p.grammarNoteVi()).orElse(""),
                p.alternatives() != null ? p.alternatives() : List.of(),
                engine
        );
    }

    private static String directionInstruction(TranslationDirection direction) {
        if (direction == null) return "AUTO";
        return switch (direction) {
            case ZH_TO_VI -> "ZH_TO_VI (ưu tiên dịch Trung -> Việt)";
            case VI_TO_ZH -> "VI_TO_ZH (ưu tiên dịch Việt -> Trung Giản thể)";
            case AUTO -> "AUTO (tự động nhận diện Trung <-> Việt)";
        };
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
