package com.hanzimaster.exam.dto;

import com.hanzimaster.exam.ExamSection;
import jakarta.validation.constraints.NotNull;

import java.time.Instant;
import java.util.List;
import java.util.Map;

public final class ExamDtos {

    private ExamDtos() {
    }

    public record MockExamSummaryDto(
            Long id,
            String code,
            String title,
            String hskLevel,
            String description,
            int listeningDurationSec,
            int readingDurationSec,
            int totalQuestions,
            int passScore,
            Integer bestScore,
            Boolean everPassed,
            long attemptCount
    ) {
    }

    public record ExamQuestionDto(
            Long id,
            int questionNumber,
            ExamSection section,
            int partNumber,
            String partTitle,
            String questionType,
            String audioScriptZh,
            String audioScriptPinyin,
            String promptZh,
            String promptPinyin,
            Map<String, Object> visualScene,
            List<Map<String, Object>> options,
            int points
    ) {
    }

    public record MockExamDetailDto(
            Long id,
            String code,
            String title,
            String hskLevel,
            String description,
            int listeningDurationSec,
            int readingDurationSec,
            int totalQuestions,
            int passScore,
            List<ExamQuestionDto> questions
    ) {
    }

    public record SubmitExamRequest(
            @NotNull(message = "Danh sách đáp án không được để trống")
            Map<Integer, String> answers,
            int durationSeconds
    ) {
    }

    public record PartBreakdownDto(
            ExamSection section,
            int partNumber,
            String partTitle,
            int correctCount,
            int totalCount,
            int score,
            int maxScore
    ) {
    }

    public record QuestionReviewDto(
            int questionNumber,
            ExamSection section,
            int partNumber,
            String partTitle,
            String questionType,
            String userAnswer,
            String correctAnswer,
            boolean correct,
            String audioScriptZh,
            String audioScriptPinyin,
            String promptZh,
            String promptPinyin,
            Map<String, Object> visualScene,
            List<Map<String, Object>> options,
            String explanationVi,
            int points
    ) {
    }

    public record ExamSubmitResponse(
            Long attemptId,
            Long examId,
            String examTitle,
            int listeningScore,
            int readingScore,
            int totalScore,
            int maxScore,
            int passScore,
            boolean passed,
            int correctCount,
            int totalQuestions,
            int durationSeconds,
            int streakDays,
            List<PartBreakdownDto> partBreakdowns,
            List<QuestionReviewDto> reviews
    ) {
    }

    public record ExamAttemptSummaryDto(
            Long id,
            Long examId,
            String examTitle,
            int listeningScore,
            int readingScore,
            int totalScore,
            boolean passed,
            int correctCount,
            int totalQuestions,
            int durationSeconds,
            Instant submittedAt
    ) {
    }
}
