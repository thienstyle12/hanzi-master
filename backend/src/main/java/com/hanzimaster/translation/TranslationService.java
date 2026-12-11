package com.hanzimaster.translation;

import com.hanzimaster.curriculum.HanziCharacter;
import com.hanzimaster.curriculum.HanziCharacterRepository;
import com.hanzimaster.curriculum.Vocabulary;
import com.hanzimaster.curriculum.VocabularyRepository;
import com.hanzimaster.translation.dto.TranslationDtos.TextTranslateRequest;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationDirection;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationResultDto;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationStatusDto;
import com.hanzimaster.translation.dto.TranslationDtos.VocabBreakdownItem;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.util.*;

@Service
@RequiredArgsConstructor
public class TranslationService {

    private static final long MAX_IMAGE_BYTES = 8L * 1024 * 1024;
    private static final long MAX_AUDIO_BYTES = 10L * 1024 * 1024;

    private static final Set<String> ALLOWED_IMAGE_TYPES = Set.of(
            "image/jpeg", "image/jpg", "image/png", "image/webp", "image/gif"
    );

    private static final Set<String> ALLOWED_AUDIO_TYPES = Set.of(
            "audio/webm", "audio/mp4", "audio/m4a", "audio/x-m4a",
            "audio/mpeg", "audio/mp3", "audio/wav", "audio/x-wav",
            "audio/ogg", "video/webm"
    );

    private final TranslationEngine translationEngine;
    private final VocabularyRepository vocabularyRepository;
    private final HanziCharacterRepository hanziCharacterRepository;

    public TranslationStatusDto getStatus() {
        return new TranslationStatusDto(translationEngine.isAiEnabled(), translationEngine.getModel());
    }

    @Transactional(readOnly = true)
    public TranslationResultDto translateText(TextTranslateRequest request) {
        String text = request.text().trim();
        TranslationDirection direction = request.direction() != null ? request.direction() : TranslationDirection.AUTO;

        Optional<TranslationResultDto> aiResult = translationEngine.translateText(text, direction);
        if (aiResult.isPresent()) {
            return aiResult.get();
        }

        return translateWithLocalDictionary(text, direction);
    }

    public TranslationResultDto translateImage(MultipartFile file, TranslationDirection direction) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn hoặc chụp một bức ảnh để dịch");
        }
        if (file.getSize() > MAX_IMAGE_BYTES) {
            throw new IllegalArgumentException("Ảnh quá lớn (tối đa 8MB)");
        }
        String mimeType = normalizeImageMime(file.getContentType());
        if (!ALLOWED_IMAGE_TYPES.contains(mimeType)) {
            throw new IllegalArgumentException("Định dạng ảnh chưa được hỗ trợ (hỗ trợ JPG, PNG, WebP, GIF)");
        }
        String geminiMime = "image/jpg".equals(mimeType) ? "image/jpeg" : mimeType;
        TranslationDirection dir = direction != null ? direction : TranslationDirection.AUTO;

        Optional<TranslationResultDto> aiResult = translationEngine.translateImage(file.getBytes(), geminiMime, dir);
        return aiResult.orElseGet(() -> new TranslationResultDto(
                "IMAGE",
                "",
                "zh",
                "vi",
                "",
                "",
                List.of(),
                "AI Vision chưa khả dụng (chưa cấu hình GEMINI_API_KEY hoặc lỗi kết nối Gemini). Hãy đặt biến môi trường GEMINI_API_KEY rồi khởi động lại backend để quét & dịch ảnh tự động.",
                List.of(),
                "AI_UNAVAILABLE"
        ));
    }

    public TranslationResultDto translateVoice(MultipartFile file, TranslationDirection direction) throws IOException {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng ghi âm hoặc chọn file âm thanh để dịch");
        }
        if (file.getSize() > MAX_AUDIO_BYTES) {
            throw new IllegalArgumentException("File âm thanh quá lớn (tối đa 10MB)");
        }
        String mimeType = normalizeAudioMime(file.getContentType(), file.getOriginalFilename());
        if (!ALLOWED_AUDIO_TYPES.contains(mimeType)) {
            throw new IllegalArgumentException("Định dạng âm thanh chưa được hỗ trợ (hỗ trợ WebM, MP3, WAV, M4A, OGG)");
        }
        String geminiMime = toGeminiAudioMime(mimeType);
        TranslationDirection dir = direction != null ? direction : TranslationDirection.AUTO;

        Optional<TranslationResultDto> aiResult = translationEngine.translateAudio(file.getBytes(), geminiMime, dir);
        return aiResult.orElseGet(() -> new TranslationResultDto(
                "VOICE",
                "",
                "zh",
                "vi",
                "",
                "",
                List.of(),
                "AI Audio chưa khả dụng (chưa cấu hình GEMINI_API_KEY hoặc lỗi kết nối Gemini). Bạn vẫn có thể dùng nút micro nhập liệu bằng giọng nói trực tiếp ở tab Văn bản trên trình duyệt Chrome/Edge.",
                List.of(),
                "AI_UNAVAILABLE"
        ));
    }

    private TranslationResultDto translateWithLocalDictionary(String text, TranslationDirection direction) {
        boolean hasHanzi = containsHanzi(text);
        TranslationDirection effective = direction;
        if (effective == TranslationDirection.AUTO) {
            effective = hasHanzi ? TranslationDirection.ZH_TO_VI : TranslationDirection.VI_TO_ZH;
        }

        List<Vocabulary> allVocab = vocabularyRepository.findAll();
        if (effective == TranslationDirection.ZH_TO_VI) {
            Map<String, Vocabulary> vocabByZh = new HashMap<>();
            for (Vocabulary v : allVocab) {
                vocabByZh.putIfAbsent(v.getSimplified(), v);
            }
            Map<String, HanziCharacter> hanziMap = new HashMap<>();
            for (HanziCharacter h : hanziCharacterRepository.findAll()) {
                hanziMap.put(h.getCharValue(), h);
            }

            List<VocabBreakdownItem> breakdown = new ArrayList<>();
            List<String> pinyinTokens = new ArrayList<>();
            List<String> meaningTokens = new ArrayList<>();
            Set<String> seenTerms = new LinkedHashSet<>();

            int i = 0;
            while (i < text.length()) {
                int cp = text.codePointAt(i);
                int charLen = Character.charCount(cp);
                if (Character.UnicodeScript.of(cp) != Character.UnicodeScript.HAN) {
                    i += charLen;
                    continue;
                }
                Vocabulary matchedVocab = null;
                int matchedEnd = i + charLen;
                // Greedy longest match up to 4 characters
                int maxEnd = Math.min(text.length(), i + 4);
                for (int end = maxEnd; end > i; end--) {
                    String candidate = text.substring(i, end);
                    if (vocabByZh.containsKey(candidate)) {
                        matchedVocab = vocabByZh.get(candidate);
                        matchedEnd = end;
                        break;
                    }
                }

                if (matchedVocab != null) {
                    pinyinTokens.add(matchedVocab.getPinyin());
                    meaningTokens.add(firstMeaning(matchedVocab.getMeaningVi()));
                    if (seenTerms.add(matchedVocab.getSimplified())) {
                        breakdown.add(new VocabBreakdownItem(
                                matchedVocab.getSimplified(),
                                matchedVocab.getPinyin(),
                                matchedVocab.getMeaningVi(),
                                "Khớp từ vựng giáo trình HSK 1"
                        ));
                    }
                    i = matchedEnd;
                } else {
                    String ch = new String(Character.toChars(cp));
                    HanziCharacter hc = hanziMap.get(ch);
                    if (hc != null) {
                        pinyinTokens.add(hc.getPinyinDefault());
                        meaningTokens.add(firstMeaning(hc.getMeaningVi()));
                        if (seenTerms.add(ch)) {
                            breakdown.add(new VocabBreakdownItem(
                                    ch,
                                    hc.getPinyinDefault(),
                                    hc.getMeaningVi(),
                                    hc.getRadical() != null ? "Bộ " + hc.getRadical() : "Chữ Hán đơn HSK 1"
                            ));
                        }
                    }
                    i += charLen;
                }
            }

            String translated = meaningTokens.isEmpty()
                    ? "Chưa tìm thấy từ này trong từ điển HSK 1 cục bộ (hãy cấu hình GEMINI_API_KEY để dịch câu tự do)."
                    : String.join(" · ", meaningTokens);
            String note = meaningTokens.isEmpty()
                    ? "Đang chạy ở chế độ từ điển cục bộ (chưa bật GEMINI_API_KEY)."
                    : "Đang dùng từ điển HSK 1 cục bộ ghép nghĩa từng từ (bật GEMINI_API_KEY để AI dịch mượt theo ngữ cảnh).";

            return new TranslationResultDto(
                    "TEXT",
                    text,
                    "zh",
                    "vi",
                    translated,
                    String.join(" ", pinyinTokens),
                    breakdown,
                    note,
                    List.of(),
                    "LOCAL_DICTIONARY"
            );
        } else {
            String lower = text.toLowerCase(Locale.ROOT);
            List<VocabBreakdownItem> matches = new ArrayList<>();
            for (Vocabulary v : allVocab) {
                if (v.getMeaningVi() == null) continue;
                String meaningLower = v.getMeaningVi().toLowerCase(Locale.ROOT);
                if (meaningLower.contains(lower) || lower.contains(meaningLower) || anyMeaningPartMatches(lower, meaningLower)) {
                    matches.add(new VocabBreakdownItem(
                            v.getSimplified(),
                            v.getPinyin(),
                            v.getMeaningVi(),
                            "Từ gợi ý từ kho HSK 1"
                    ));
                    if (matches.size() >= 6) break;
                }
            }

            if (matches.isEmpty()) {
                return new TranslationResultDto(
                        "TEXT",
                        text,
                        "vi",
                        "zh",
                        "",
                        "",
                        List.of(),
                        "Chưa tìm thấy cụm tiếng Việt khớp chính xác trong từ điển cục bộ HSK 1. Hãy cấu hình GEMINI_API_KEY để AI dịch câu tiếng Việt tự nhiên sang tiếng Trung.",
                        List.of(),
                        "LOCAL_DICTIONARY"
                );
            }

            VocabBreakdownItem top = matches.get(0);
            List<String> alternatives = matches.stream()
                    .skip(1)
                    .map(m -> m.hanzi() + " (" + m.pinyin() + ") — " + m.meaningVi())
                    .toList();

            return new TranslationResultDto(
                    "TEXT",
                    text,
                    "vi",
                    "zh",
                    top.hanzi(),
                    top.pinyin(),
                    matches,
                    "Kết quả tra cứu nhanh từ kho từ vựng HSK 1 (bật GEMINI_API_KEY để dịch cả câu dài mượt mà).",
                    alternatives,
                    "LOCAL_DICTIONARY"
            );
        }
    }

    private static boolean anyMeaningPartMatches(String queryLower, String meaningLower) {
        String[] parts = meaningLower.split("[,;/]");
        for (String part : parts) {
            String clean = part.trim();
            if (clean.length() >= 2 && (queryLower.equals(clean) || queryLower.contains(clean))) {
                return true;
            }
        }
        return false;
    }

    private static String firstMeaning(String meaningVi) {
        if (meaningVi == null || meaningVi.isBlank()) return "";
        String[] parts = meaningVi.split("[,;/]");
        return parts[0].trim();
    }

    private static boolean containsHanzi(String text) {
        return text.codePoints().anyMatch(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN);
    }

    private static String normalizeImageMime(String contentType) {
        if (contentType == null) return "";
        int semi = contentType.indexOf(';');
        String base = semi > 0 ? contentType.substring(0, semi) : contentType;
        return base.trim().toLowerCase(Locale.ROOT);
    }

    private static String normalizeAudioMime(String contentType, String originalFilename) {
        if (contentType != null && !contentType.isBlank()) {
            int semi = contentType.indexOf(';');
            String base = semi > 0 ? contentType.substring(0, semi) : contentType;
            String clean = base.trim().toLowerCase(Locale.ROOT);
            if (!"application/octet-stream".equals(clean)) {
                return clean;
            }
        }
        if (originalFilename != null) {
            String lower = originalFilename.toLowerCase(Locale.ROOT);
            if (lower.endsWith(".webm")) return "audio/webm";
            if (lower.endsWith(".mp3")) return "audio/mpeg";
            if (lower.endsWith(".wav")) return "audio/wav";
            if (lower.endsWith(".m4a")) return "audio/mp4";
            if (lower.endsWith(".ogg")) return "audio/ogg";
        }
        return "";
    }

    private static String toGeminiAudioMime(String mimeType) {
        return switch (mimeType) {
            case "video/webm" -> "audio/webm";
            case "audio/mp3" -> "audio/mpeg";
            case "audio/m4a", "audio/x-m4a" -> "audio/mp4";
            case "audio/x-wav" -> "audio/wav";
            default -> mimeType;
        };
    }
}
