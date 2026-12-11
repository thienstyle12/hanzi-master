package com.hanzimaster.curriculum.dto;

import com.hanzimaster.curriculum.LessonType;

import java.util.List;
import java.util.Map;

public final class CurriculumDtos {

    private CurriculumDtos() {
    }

    public record CourseSummaryDto(
            Long id,
            String code,
            String title,
            String description,
            int orderIndex,
            long lessonCount
    ) {
    }

    public record LessonSummaryDto(
            Long id,
            int lessonNumber,
            int orderIndex,
            String title,
            LessonType lessonType,
            String summary,
            long newVocabCount,
            long newHanziCount
    ) {
    }

    public record HanziCharacterDto(
            String charValue,
            String pinyinDefault,
            String radical,
            Integer strokeCount,
            String decomposition,
            String meaningVi,
            String mnemonicVi,
            List<String> confusableChars
    ) {
    }

    public record VocabularyDto(
            Long id,
            String simplified,
            String pinyin,
            String partOfSpeech,
            String meaningVi,
            String audioUrl,
            String exampleSentenceZh,
            String exampleSentencePinyin,
            String exampleSentenceVi
    ) {
    }

    public record GrammarPointDto(
            Long id,
            String title,
            String pattern,
            String explanationVi,
            List<Map<String, String>> examples
    ) {
    }

    public record CumulativeStatsDto(
            long totalVocabUpToLesson,
            long totalHanziUpToLesson
    ) {
    }

    public record LessonDetailDto(
            Long id,
            Long courseId,
            String courseTitle,
            int lessonNumber,
            int orderIndex,
            String title,
            LessonType lessonType,
            String summary,
            List<HanziCharacterDto> newHanziCharacters,
            List<VocabularyDto> vocabularies,
            List<GrammarPointDto> grammarPoints,
            CumulativeStatsDto cumulativeStats
    ) {
    }
}
