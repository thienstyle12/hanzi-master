package com.hanzimaster.exercise;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.exercise.dto.ExerciseDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;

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

    @GetMapping("/lessons/{lessonId}/dialogue-practice")
    public ApiResponse<DialoguePracticeDto> getDialoguePractice(@PathVariable Long lessonId) {
        return ApiResponse.ok(exerciseService.getDialoguePractice(lessonId));
    }

    @PostMapping(value = "/dialogue/evaluate", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<DialogueEvaluateResponse> evaluateDialogueLine(
            @RequestParam("expectedZh") String expectedZh,
            @RequestParam(value = "expectedPinyin", required = false) String expectedPinyin,
            @RequestParam(value = "meaningVi", required = false) String meaningVi,
            @RequestParam(value = "spokenTranscript", required = false) String spokenTranscript,
            @RequestParam(value = "lessonId", required = false) Long lessonId,
            @RequestParam(value = "audio", required = false) MultipartFile audio,
            Authentication authentication
    ) throws IOException {
        byte[] audioBytes = (audio != null && !audio.isEmpty()) ? audio.getBytes() : null;
        String mimeType = audio != null ? audio.getContentType() : null;
        String email = authentication != null ? authentication.getName() : null;
        return ApiResponse.ok(exerciseService.evaluateDialogueLine(
                lessonId,
                expectedZh,
                expectedPinyin,
                meaningVi,
                audioBytes,
                mimeType,
                spokenTranscript,
                email
        ));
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
