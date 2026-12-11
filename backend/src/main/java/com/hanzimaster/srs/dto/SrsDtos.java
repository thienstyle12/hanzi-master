package com.hanzimaster.srs.dto;

import com.hanzimaster.curriculum.LessonProgressStatus;
import com.hanzimaster.srs.SrsDirection;
import com.hanzimaster.srs.SrsState;
import com.hanzimaster.srs.SrsTargetType;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.List;
import java.util.Map;

public final class SrsDtos {

    private SrsDtos() {
    }

    public record EnrollLessonResponse(
            Long lessonId,
            int newlyCreatedCards,
            int totalLessonCards
    ) {
    }

    public record SrsCardDto(
            Long cardId,
            SrsTargetType targetType,
            String targetId,
            SrsDirection direction,
            SrsState state,
            int reps,
            int lapses,
            double stability,
            String hanzi,
            String pinyin,
            String meaningVi,
            String radical,
            Integer strokeCount,
            String decomposition,
            String mnemonicVi,
            List<String> confusableChars,
            String exampleSentenceZh,
            String exampleSentencePinyin,
            String exampleSentenceVi,
            boolean autoHard,
            Integer totalStrokes,
            String difficultyReason,
            Map<String, String> intervalPreviews
    ) {
    }

    public record ReviewRequest(
            @NotNull(message = "cardId không được để trống") Long cardId,
            @Min(value = 1, message = "Rating phải từ 1 đến 4")
            @Max(value = 4, message = "Rating phải từ 1 đến 4")
            int rating,
            Boolean dueImmediately
    ) {
    }

    public record StrokeResultRequest(
            @NotBlank(message = "Chữ Hán không được để trống") String charValue,
            @Min(value = 0, message = "totalMistakes phải >= 0") int totalMistakes,
            boolean blindMode
    ) {
    }

    public record ReviewResultDto(
            Long cardId,
            SrsState state,
            Instant nextReviewAt,
            String intervalLabel,
            int streakDays
    ) {
    }

    public record SrsSummaryDto(
            int streakDays,
            boolean studiedToday,
            long dueCount,
            long newCount,
            long learningCount,
            long masteredCount,
            long totalCards
    ) {
    }

    public record LessonProgressDto(
            Long lessonId,
            LessonProgressStatus status,
            int masteryPercent
    ) {
    }

    public record WeakCharDto(
            String charValue,
            String pinyin,
            String meaningVi,
            String radical,
            Integer strokeCount,
            String decomposition,
            String mnemonicVi,
            List<String> confusableChars,
            int lapses,
            int reps,
            double stability,
            double difficulty,
            SrsState state,
            boolean autoHard,
            String reasonLabel,
            boolean dueNow,
            Instant nextReviewAt
    ) {
    }

    public record ForecastDayDto(
            String dateIso,
            String labelVi,
            int dueCount
    ) {
    }

    public record LessonStatsDto(
            Long lessonId,
            String courseCode,
            int lessonNumber,
            String title,
            LessonProgressStatus status,
            int masteryPercent,
            int dueCards,
            int totalCards
    ) {
    }

    public record RecentSubmissionSummaryDto(
            Long id,
            Long lessonId,
            String lessonTitle,
            String mode,
            Integer score,
            Instant createdAt
    ) {
    }

    public record DashboardAnalyticsDto(
            int streakDays,
            long dueCount,
            long masteredCount,
            long learningCount,
            long relearningCount,
            long newCount,
            long totalCards,
            long totalHanziLearned,
            long totalHanziMastered,
            long totalHanziInCurriculum,
            int averageRetentionPercent,
            long totalSubmissions,
            Integer averageSubmissionScore,
            List<WeakCharDto> weakCharacters,
            List<ForecastDayDto> upcomingForecast,
            List<LessonStatsDto> lessonProgress,
            List<RecentSubmissionSummaryDto> recentSubmissions
    ) {
    }

    public record BoostWeakCharsRequest(
            @NotEmpty(message = "Danh sách chữ cần ôn không được để trống") List<String> charValues
    ) {
    }

    public record BoostWeakCharsResponse(
            int boostedCards,
            long totalDueCount
    ) {
    }
}
