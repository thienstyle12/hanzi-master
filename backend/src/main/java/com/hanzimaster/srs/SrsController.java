package com.hanzimaster.srs;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.srs.dto.SrsDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/srs")
@RequiredArgsConstructor
public class SrsController {

    private final SrsService srsService;
    private final StudyProgressService studyProgressService;
    private final DashboardAnalyticsService dashboardAnalyticsService;

    @PostMapping("/lessons/{lessonId}/enroll")
    public ApiResponse<EnrollLessonResponse> enrollLesson(
            Authentication authentication,
            @PathVariable Long lessonId
    ) {
        return ApiResponse.ok(srsService.enrollLesson(authentication.getName(), lessonId));
    }

    @GetMapping("/due")
    public ApiResponse<List<SrsCardDto>> getDueCards(
            Authentication authentication,
            @RequestParam(required = false) Long lessonId,
            @RequestParam(defaultValue = "20") int limit
    ) {
        return ApiResponse.ok(srsService.getDueCards(authentication.getName(), lessonId, limit));
    }

    @PostMapping("/review")
    public ApiResponse<ReviewResultDto> submitReview(
            Authentication authentication,
            @Valid @RequestBody ReviewRequest request
    ) {
        return ApiResponse.ok(srsService.submitReview(authentication.getName(), request));
    }

    @PostMapping("/stroke-result")
    public ApiResponse<ReviewResultDto> recordStrokePractice(
            Authentication authentication,
            @Valid @RequestBody StrokeResultRequest request
    ) {
        return ApiResponse.ok(srsService.recordStrokePractice(authentication.getName(), request));
    }

    @GetMapping("/summary")
    public ApiResponse<SrsSummaryDto> getSummary(Authentication authentication) {
        return ApiResponse.ok(srsService.getSummary(authentication.getName()));
    }

    @GetMapping("/progress/courses/{courseId}")
    public ApiResponse<List<LessonProgressDto>> getCourseProgress(
            Authentication authentication,
            @PathVariable Long courseId
    ) {
        return ApiResponse.ok(studyProgressService.getCourseProgress(authentication.getName(), courseId));
    }

    @GetMapping("/dashboard")
    public ApiResponse<DashboardAnalyticsDto> getDashboard(Authentication authentication) {
        return ApiResponse.ok(dashboardAnalyticsService.getDashboard(authentication.getName()));
    }

    @PostMapping("/weak-characters/boost-review")
    public ApiResponse<BoostWeakCharsResponse> boostWeakCharacters(
            Authentication authentication,
            @Valid @RequestBody BoostWeakCharsRequest request
    ) {
        return ApiResponse.ok(dashboardAnalyticsService.boostWeakCharacters(authentication.getName(), request.charValues()));
    }
}
