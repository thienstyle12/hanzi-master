package com.hanzimaster.grading;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.grading.dto.GradingDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/v1/grading")
@RequiredArgsConstructor
public class GradingController {

    private final EssayGradingService essayGradingService;
    private final HandwritingGradingService handwritingGradingService;

    @PostMapping("/essay")
    public ApiResponse<SubmissionDto> submitEssay(
            Authentication authentication,
            @Valid @RequestBody EssaySubmitRequest request
    ) {
        return ApiResponse.ok(essayGradingService.submitEssay(authentication.getName(), request));
    }

    @GetMapping("/submissions")
    public ApiResponse<List<SubmissionDto>> getSubmissions(
            Authentication authentication,
            @RequestParam(required = false) Long lessonId
    ) {
        return ApiResponse.ok(essayGradingService.getUserSubmissions(authentication.getName(), lessonId));
    }

    @GetMapping("/quota")
    public ApiResponse<QuotaDto> getQuota(Authentication authentication) {
        return ApiResponse.ok(handwritingGradingService.getQuota(authentication.getName()));
    }

    @PostMapping(value = "/handwriting", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<HandwritingSubmissionDto> submitHandwriting(
            Authentication authentication,
            @RequestParam("lessonId") Long lessonId,
            @RequestParam("mode") SubmissionMode mode,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "targetWords", required = false) List<String> targetWords
    ) {
        return ApiResponse.ok(
                handwritingGradingService.submitHandwriting(authentication.getName(), lessonId, mode, file, targetWords)
        );
    }

    @PostMapping(value = "/sentence-canvas", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<SentenceCanvasGradeResponse> gradeSentenceCanvas(
            Authentication authentication,
            @RequestParam("lessonId") Long lessonId,
            @RequestParam("expectedSentence") String expectedSentence,
            @RequestParam(value = "blindMode", defaultValue = "true") boolean blindMode,
            @RequestParam("file") MultipartFile file
    ) {
        return ApiResponse.ok(
                handwritingGradingService.gradeSentenceCanvas(
                        authentication.getName(), lessonId, expectedSentence, blindMode, file
                )
        );
    }

    @PostMapping("/submissions/{submissionId}/self-correct")
    public ApiResponse<HandwritingSubmissionDto> selfCorrect(
            Authentication authentication,
            @PathVariable Long submissionId,
            @Valid @RequestBody SelfCorrectionRequest request
    ) {
        return ApiResponse.ok(
                handwritingGradingService.applySelfCorrection(authentication.getName(), submissionId, request)
        );
    }

    @GetMapping("/handwriting/history")
    public ApiResponse<List<HandwritingSubmissionDto>> getHandwritingHistory(
            Authentication authentication,
            @RequestParam Long lessonId
    ) {
        return ApiResponse.ok(handwritingGradingService.getHandwritingHistory(authentication.getName(), lessonId));
    }
}
