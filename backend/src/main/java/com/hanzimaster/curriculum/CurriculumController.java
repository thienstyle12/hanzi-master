package com.hanzimaster.curriculum;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.curriculum.dto.CurriculumDtos.CourseSummaryDto;
import com.hanzimaster.curriculum.dto.CurriculumDtos.LessonDetailDto;
import com.hanzimaster.curriculum.dto.CurriculumDtos.LessonSummaryDto;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/curriculum")
@RequiredArgsConstructor
public class CurriculumController {

    private final CurriculumService curriculumService;

    @GetMapping("/courses")
    public ApiResponse<List<CourseSummaryDto>> getCourses() {
        return ApiResponse.ok(curriculumService.getCourses());
    }

    @GetMapping("/courses/{courseId}/lessons")
    public ApiResponse<List<LessonSummaryDto>> getLessonsByCourse(@PathVariable Long courseId) {
        return ApiResponse.ok(curriculumService.getLessonsByCourse(courseId));
    }

    @GetMapping("/lessons/{lessonId}")
    public ApiResponse<LessonDetailDto> getLessonDetail(@PathVariable Long lessonId) {
        return ApiResponse.ok(curriculumService.getLessonDetail(lessonId));
    }
}
