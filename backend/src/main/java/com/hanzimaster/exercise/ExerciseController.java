package com.hanzimaster.exercise;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.exercise.dto.ExerciseDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/exercises")
@RequiredArgsConstructor
public class ExerciseController {

    private final ExerciseService exerciseService;

    @GetMapping("/lessons/{lessonId}")
    public ApiResponse<List<ExerciseDto>> getLessonExercises(@PathVariable Long lessonId) {
        return ApiResponse.ok(exerciseService.getLessonExercises(lessonId));
    }

    @GetMapping("/lessons/{lessonId}/sentence-write")
    public ApiResponse<List<SentenceWriteItemDto>> getSentenceWriteItems(@PathVariable Long lessonId) {
        return ApiResponse.ok(exerciseService.getSentenceWriteItems(lessonId));
    }

    @PostMapping("/{exerciseId}/check")
    public ApiResponse<CheckAnswerResponse> checkAnswer(
            @PathVariable Long exerciseId,
            @Valid @RequestBody CheckAnswerRequest request,
            Authentication authentication
    ) {
        String email = authentication != null ? authentication.getName() : null;
        return ApiResponse.ok(exerciseService.checkAnswer(exerciseId, request, email));
    }

    @PostMapping("/{exerciseId}/grade-passage")
    public ApiResponse<PassageTranslationGradeResponse> gradePassageTranslation(
            @PathVariable Long exerciseId,
            @Valid @RequestBody PassageTranslationRequest request,
            Authentication authentication
    ) {
        String email = authentication != null ? authentication.getName() : null;
        return ApiResponse.ok(exerciseService.gradePassageTranslation(exerciseId, request, email));
    }

    @PostMapping("/sentence-write/submit")
    public ApiResponse<SentenceWriteSubmitResponse> submitSentenceWrite(
            Authentication authentication,
            @Valid @RequestBody SentenceWriteSubmitRequest request
    ) {
        return ApiResponse.ok(exerciseService.submitSentenceWrite(authentication.getName(), request));
    }
}
