package com.hanzimaster.admin.dto;

import com.hanzimaster.curriculum.LessonType;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

import java.util.List;
import java.util.Map;

public final class AdminDtos {

    private AdminDtos() {
    }

    public record CourseUpsertRequest(
            @NotBlank(message = "Mã khóa học không được để trống") String code,
            @NotBlank(message = "Tên khóa học không được để trống") String title,
            String description,
            @Min(value = 1, message = "Thứ tự phải >= 1") int orderIndex
    ) {
    }

    public record LessonUpsertRequest(
            @Min(value = 1, message = "Số bài phải >= 1") int lessonNumber,
            @Min(value = 1, message = "Thứ tự phải >= 1") int orderIndex,
            @NotBlank(message = "Tiêu đề bài học không được để trống") String title,
            @NotNull(message = "Loại bài học không được để trống") LessonType lessonType,
            String summary
    ) {
    }

    public record VocabCreateRequest(
            @NotBlank(message = "Từ tiếng Hán không được để trống") String simplified,
            @NotBlank(message = "Pinyin không được để trống") String pinyin,
            String partOfSpeech,
            @NotBlank(message = "Nghĩa tiếng Việt không được để trống") String meaningVi,
            String exampleSentenceZh,
            String exampleSentencePinyin,
            String exampleSentenceVi,
            Integer orderIndex
    ) {
    }

    public record HanziUpdateRequest(
            @NotBlank(message = "Pinyin mặc định không được để trống") String pinyinDefault,
            String radical,
            Integer strokeCount,
            String decomposition,
            @NotBlank(message = "Nghĩa tiếng Việt không được để trống") String meaningVi,
            String mnemonicVi,
            List<String> confusableChars
    ) {
    }

    public record GrammarCreateRequest(
            @NotBlank(message = "Tiêu đề ngữ pháp không được để trống") String title,
            @NotBlank(message = "Cấu trúc ngữ pháp không được để trống") String pattern,
            @NotBlank(message = "Giải thích không được để trống") String explanationVi,
            List<Map<String, String>> examples,
            Integer orderIndex
    ) {
    }

    public record ImportRowError(
            int rowNumber,
            String message
    ) {
    }

    public record ImportResultDto(
            int rowsProcessed,
            int coursesCreated,
            int lessonsCreated,
            int lessonsUpdated,
            int vocabCreated,
            int vocabUpdated,
            int hanziAutoCreated,
            List<ImportRowError> errors
    ) {
    }
}
