package com.hanzimaster.exam;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.exam.dto.ExamDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/exams")
@RequiredArgsConstructor
public class MockExamController {

    private final MockExamService mockExamService;

    @GetMapping
    public ApiResponse<List<MockExamSummaryDto>> listExams(Authentication authentication) {
        String email = authentication != null ? authentication.getName() : null;
        return ApiResponse.ok(mockExamService.listExams(email));
    }

    @GetMapping("/{examId}")
    public ApiResponse<MockExamDetailDto> getExam(@PathVariable Long examId) {
        return ApiResponse.ok(mockExamService.getExamForTaking(examId));
    }

    @PostMapping("/{examId}/submit")
    public ApiResponse<ExamSubmitResponse> submitExam(
            @PathVariable Long examId,
            @Valid @RequestBody SubmitExamRequest request,
            Authentication authentication
    ) {
        String email = authentication != null ? authentication.getName() : null;
        return ApiResponse.ok(mockExamService.submitExam(examId, request, email));
    }

    @GetMapping("/attempts/me")
    public ApiResponse<List<ExamAttemptSummaryDto>> getMyAttempts(Authentication authentication) {
        return ApiResponse.ok(mockExamService.getMyAttempts(authentication.getName()));
    }
}
