package com.hanzimaster.admin;

import com.hanzimaster.admin.dto.AdminDtos.*;
import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.curriculum.dto.CurriculumDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/v1/admin")
@PreAuthorize("hasRole('ADMIN')")
@RequiredArgsConstructor
public class AdminCurriculumController {

    private final AdminCurriculumService adminCurriculumService;
    private final CurriculumImportService curriculumImportService;

    @PostMapping("/courses")
    public ResponseEntity<ApiResponse<CourseSummaryDto>> createCourse(@Valid @RequestBody CourseUpsertRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(adminCurriculumService.createCourse(request), "Tạo khóa học thành công"));
    }

    @PutMapping("/courses/{courseId}")
    public ApiResponse<CourseSummaryDto> updateCourse(
            @PathVariable Long courseId,
            @Valid @RequestBody CourseUpsertRequest request
    ) {
        return ApiResponse.ok(adminCurriculumService.updateCourse(courseId, request), "Cập nhật khóa học thành công");
    }

    @PostMapping("/courses/{courseId}/lessons")
    public ResponseEntity<ApiResponse<LessonSummaryDto>> createLesson(
            @PathVariable Long courseId,
            @Valid @RequestBody LessonUpsertRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(adminCurriculumService.createLesson(courseId, request), "Tạo bài học thành công"));
    }

    @PutMapping("/lessons/{lessonId}")
    public ApiResponse<LessonSummaryDto> updateLesson(
            @PathVariable Long lessonId,
            @Valid @RequestBody LessonUpsertRequest request
    ) {
        return ApiResponse.ok(adminCurriculumService.updateLesson(lessonId, request), "Cập nhật bài học thành công");
    }

    @DeleteMapping("/lessons/{lessonId}")
    public ApiResponse<Void> deleteLesson(@PathVariable Long lessonId) {
        adminCurriculumService.deleteLesson(lessonId);
        return ApiResponse.ok(null, "Đã xóa bài học");
    }

    @PostMapping("/lessons/{lessonId}/vocabularies")
    public ResponseEntity<ApiResponse<VocabularyDto>> addVocabulary(
            @PathVariable Long lessonId,
            @Valid @RequestBody VocabCreateRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(adminCurriculumService.addVocabulary(lessonId, request), "Đã lưu từ vựng"));
    }

    @DeleteMapping("/vocabularies/{vocabId}")
    public ApiResponse<Void> deleteVocabulary(@PathVariable Long vocabId) {
        adminCurriculumService.deleteVocabulary(vocabId);
        return ApiResponse.ok(null, "Đã xóa từ vựng");
    }

    @PutMapping("/hanzi/{charValue}")
    public ApiResponse<HanziCharacterDto> updateHanzi(
            @PathVariable String charValue,
            @Valid @RequestBody HanziUpdateRequest request
    ) {
        return ApiResponse.ok(adminCurriculumService.updateHanzi(charValue, request), "Đã cập nhật chữ Hán");
    }

    @PostMapping("/lessons/{lessonId}/grammar")
    public ResponseEntity<ApiResponse<GrammarPointDto>> addGrammarPoint(
            @PathVariable Long lessonId,
            @Valid @RequestBody GrammarCreateRequest request
    ) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.ok(adminCurriculumService.addGrammarPoint(lessonId, request), "Đã thêm điểm ngữ pháp"));
    }

    @DeleteMapping("/grammar/{grammarId}")
    public ApiResponse<Void> deleteGrammarPoint(@PathVariable Long grammarId) {
        adminCurriculumService.deleteGrammarPoint(grammarId);
        return ApiResponse.ok(null, "Đã xóa điểm ngữ pháp");
    }

    @PostMapping(value = "/import/curriculum", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ApiResponse<ImportResultDto> importCurriculum(@RequestParam("file") MultipartFile file) {
        return ApiResponse.ok(curriculumImportService.importFile(file), "Import dữ liệu hoàn tất");
    }

    @GetMapping("/import/template")
    public ResponseEntity<byte[]> downloadCsvTemplate() {
        byte[] bytes = curriculumImportService.generateCsvTemplate();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"hanzi-master-template.csv\"")
                .contentType(MediaType.parseMediaType("text/csv; charset=UTF-8"))
                .body(bytes);
    }
}
