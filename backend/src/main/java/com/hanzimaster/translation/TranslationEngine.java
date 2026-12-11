package com.hanzimaster.translation;

import com.hanzimaster.translation.dto.TranslationDtos.TranslationDirection;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationResultDto;

import java.util.Optional;

public interface TranslationEngine {

    boolean isAiEnabled();

    String getModel();

    Optional<TranslationResultDto> translateText(String text, TranslationDirection direction);

    Optional<TranslationResultDto> translateImage(byte[] imageBytes, String mimeType, TranslationDirection direction);

    Optional<TranslationResultDto> translateAudio(byte[] audioBytes, String mimeType, TranslationDirection direction);
}
