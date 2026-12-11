package com.hanzimaster.translation.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.List;

public final class TranslationDtos {

    private TranslationDtos() {
    }

    public enum TranslationDirection {
        AUTO,
        ZH_TO_VI,
        VI_TO_ZH
    }

    public record TextTranslateRequest(
            @NotBlank(message = "Vui lòng nhập nội dung cần dịch")
            @Size(max = 3000, message = "Nội dung tối đa 3000 ký tự")
            String text,
            TranslationDirection direction
    ) {
    }

    public record VocabBreakdownItem(
            String hanzi,
            String pinyin,
            String meaningVi,
            String noteVi
    ) {
    }

    public record TranslationResultDto(
            String mode,
            String sourceText,
            String sourceLang,
            String targetLang,
            String translatedText,
            String pinyin,
            List<VocabBreakdownItem> vocabBreakdown,
            String grammarNoteVi,
            List<String> alternatives,
            String engine
    ) {
    }

    public record TranslationStatusDto(
            boolean aiEnabled,
            String model
    ) {
    }
}
