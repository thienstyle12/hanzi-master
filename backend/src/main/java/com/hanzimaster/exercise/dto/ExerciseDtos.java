package com.hanzimaster.exercise.dto;

import com.hanzimaster.exercise.ExerciseType;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

import java.util.List;
import java.util.Map;

public final class ExerciseDtos {

    private ExerciseDtos() {
    }

    public record ExerciseDto(
            Long id,
            Long lessonId,
            ExerciseType type,
            int difficulty,
            Map<String, Object> prompt,
            List<String> requiredVocabWords,
            int maxLessonOrderIndex,
            int orderIndex
    ) {
    }

    public record CheckAnswerRequest(
            @NotBlank(message = "Đáp án không được để trống") String answer
    ) {
    }

    public record SentenceUsageExplanationDto(
            String fullSentenceZh,
            String structureVi,
            String contextVi,
            String notesVi,
            List<String> vocabHighlights
    ) {
    }

    public record CheckAnswerResponse(
            boolean correct,
            String normalizedUserAnswer,
            List<String> acceptedAnswers,
            String explanationPinyin,
            String explanationVi,
            int streakDays,
            SentenceUsageExplanationDto usageExplanation
    ) {
    }

    public record DialogueLineDto(
            int turnIndex,
            String speakerLabel,
            String sentenceZh,
            String pinyin,
            String meaningVi,
            String situationTipVi
    ) {
    }

    public record DialoguePracticeDto(
            Long lessonId,
            int lessonNumber,
            String lessonTitle,
            String scenarioTitleVi,
            String scenarioDescVi,
            List<DialogueLineDto> lines
    ) {
    }

    public record DialogueCharResultDto(
            String charValue,
            String status,
            String tipVi
    ) {
    }

    public record DialogueEvaluateResponse(
            int score,
            String verdict,
            String recognizedZh,
            String pronunciationNoteVi,
            String intonationNoteVi,
            String encouragementVi,
            List<DialogueCharResultDto> charResults,
            String evaluationEngine,
            int streakDays
    ) {
    }

    public record SentenceWriteItemDto(
            String id,
            String sentenceZh,
            String pinyin,
            String meaningVi,
            List<String> highlightVocab
    ) {
    }

    public record CharacterStrokeStat(
            @NotBlank(message = "Chữ Hán không được để trống") String charValue,
            @Min(0) int mistakes,
            boolean blindMode
    ) {
    }

    public record SentenceWriteSubmitRequest(
            @NotNull(message = "lessonId không được để trống") Long lessonId,
            @NotBlank(message = "sentenceZh không được để trống") String sentenceZh,
            @NotEmpty @Valid List<CharacterStrokeStat> charStats
    ) {
    }

    public record SentenceWriteSubmitResponse(
            int totalChars,
            int perfectChars,
            int totalMistakes,
            int accuracyPercent,
            int streakDays,
            int lessonMasteryPercent,
            List<String> weakChars
    ) {
    }

    public record PassageTranslationRequest(
            @NotBlank(message = "Bản dịch tiếng Việt không được để trống") String userTranslationVi
    ) {
    }

    public record PassageTranslationGradeResponse(
            int score,
            String verdict,
            String feedbackVi,
            List<String> missingPointsVi,
            List<String> mistranslationsVi,
            String referenceVi,
            String gradingEngine,
            int streakDays
    ) {
    }
}
