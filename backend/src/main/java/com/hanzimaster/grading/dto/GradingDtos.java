package com.hanzimaster.grading.dto;

import com.hanzimaster.grading.SubmissionMode;
import com.hanzimaster.grading.SubmissionStatus;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.Instant;
import java.util.List;

public final class GradingDtos {

    private GradingDtos() {
    }

    public record EssaySubmitRequest(
            @NotNull(message = "lessonId không được để trống") Long lessonId,
            Long exerciseId,
            @NotBlank(message = "Nội dung đoạn văn không được để trống")
            @Size(min = 2, max = 2000, message = "Đoạn văn phải từ 2 đến 2000 ký tự")
            String content,
            List<String> requiredVocab
    ) {
    }

    public record GrammarErrorItem(
            String originalSegment,
            String correctedSegment,
            String explanationVi,
            String errorType
    ) {
    }

    public record EssayFeedbackDto(
            int score,
            List<String> usedRequiredVocab,
            List<String> missingRequiredVocab,
            List<String> outOfScopeWords,
            List<GrammarErrorItem> grammarErrors,
            String naturalVersionZh,
            String naturalVersionPinyin,
            String encouragementVi,
            String gradingEngine
    ) {
    }

    public record SubmissionDto(
            Long id,
            Long lessonId,
            String lessonTitle,
            SubmissionMode mode,
            SubmissionStatus status,
            String rawText,
            Integer score,
            EssayFeedbackDto feedback,
            Instant createdAt,
            Instant gradedAt
    ) {
    }

    public record HandwritingWordResult(
            String expectedWord,
            String recognizedWord,
            String status,
            String noteVi
    ) {
    }

    public record HandwritingFeedbackDto(
            int score,
            String transcribedText,
            List<HandwritingWordResult> wordResults,
            List<String> wrongChars,
            EssayFeedbackDto essayFeedback,
            String summaryVi,
            String gradingEngine,
            boolean fromCache
    ) {
    }

    public record SelfCorrectionRequest(
            @NotBlank(message = "Nội dung sửa không được để trống")
            @Size(max = 2000, message = "Nội dung sửa tối đa 2000 ký tự")
            String correctedText,
            String noteVi
    ) {
    }

    public record QuotaDto(
            int usedToday,
            int dailyLimit,
            int remainingToday
    ) {
    }

    public record HandwritingSubmissionDto(
            Long id,
            Long lessonId,
            String lessonTitle,
            SubmissionMode mode,
            SubmissionStatus status,
            String imageUrl,
            String rawText,
            Integer score,
            HandwritingFeedbackDto feedback,
            String userCorrectedText,
            Instant createdAt,
            Instant gradedAt
    ) {
    }

    public record SentenceCanvasCharResult(
            String expectedChar,
            String status,
            String commentVi
    ) {
    }

    public record SentenceCanvasGradeResponse(
            int score,
            String recognizedSentence,
            List<SentenceCanvasCharResult> charResults,
            List<String> wrongChars,
            String overallCommentVi,
            String gradingSource,
            boolean blindMode,
            int masteryPercent,
            int streakDays
    ) {
    }
}
