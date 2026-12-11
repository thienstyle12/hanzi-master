package com.hanzimaster.exercise;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.exercise.dto.DrillDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/drills")
@RequiredArgsConstructor
public class DrillController {

    private final DrillService drillService;

    @GetMapping("/lessons/{lessonId}")
    public ApiResponse<List<DrillQuestionDto>> getLessonDrills(
            @PathVariable Long lessonId,
            @RequestParam(defaultValue = "MIXED") DrillMode mode,
            @RequestParam(defaultValue = "10") int count
    ) {
        return ApiResponse.ok(drillService.generateLessonDrills(lessonId, mode, count));
    }

    @PostMapping("/submit")
    public ApiResponse<DrillSubmitResponse> submitDrills(
            Authentication authentication,
            @Valid @RequestBody DrillSubmitRequest request
    ) {
        return ApiResponse.ok(drillService.submitDrillResults(authentication.getName(), request));
    }
}
