package com.hanzimaster.exercise.dto;

import com.hanzimaster.srs.SrsTargetType;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

import java.util.List;

public final class DrillDtos {

    private DrillDtos() {
    }

    public enum DrillMode {
        MIXED,
        CONFUSABLE,
        MEANING,
        HANZI,
        LISTENING
    }

    public record DrillQuestionDto(
            String questionId,
            String drillType,
            SrsTargetType targetType,
            String targetId,
            String promptText,
            String promptSubtext,
            String audioText,
            List<String> options,
            String correctOption,
            String explanationPinyin,
            String explanationMeaning,
            String explanationMnemonic
    ) {
    }

    public record DrillAnswerItem(
            @NotNull SrsTargetType targetType,
            @NotBlank String targetId,
            @NotBlank String drillType,
            boolean correct
    ) {
    }

    public record DrillSubmitRequest(
            @NotNull Long lessonId,
            @NotEmpty @Valid List<DrillAnswerItem> answers
    ) {
    }

    public record DrillSubmitResponse(
            int correctCount,
            int totalCount,
            int scorePercent,
            int streakDays,
            int lessonMasteryPercent,
            List<String> weakTargets
    ) {
    }
}
