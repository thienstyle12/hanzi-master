package com.hanzimaster.curriculum;

import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.dto.CurriculumDtos.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class CurriculumService {

    private final CourseRepository courseRepository;
    private final LessonRepository lessonRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabularyRepository vocabularyRepository;
    private final GrammarPointRepository grammarPointRepository;

    public List<CourseSummaryDto> getCourses() {
        return courseRepository.findAllByOrderByOrderIndexAsc().stream()
                .map(course -> new CourseSummaryDto(
                        course.getId(),
                        course.getCode(),
                        course.getTitle(),
                        course.getDescription(),
                        course.getOrderIndex(),
                        lessonRepository.countByCourseId(course.getId())
                ))
                .toList();
    }

    public List<LessonSummaryDto> getLessonsByCourse(Long courseId) {
        if (!courseRepository.existsById(courseId)) {
            throw new ResourceNotFoundException("Không tìm thấy khóa học id=" + courseId);
        }
        return lessonRepository.findByCourseIdOrderByOrderIndexAsc(courseId).stream()
                .map(lesson -> {
                    long words = vocabularyRepository.countByLessonId(lesson.getId());
                    return new LessonSummaryDto(
                            lesson.getId(),
                            lesson.getLessonNumber(),
                            lesson.getOrderIndex(),
                            lesson.getTitle(),
                            lesson.getLessonType(),
                            summaryWithWordCount(lesson, words),
                            words,
                            hanziCharacterRepository.countByFirstLessonId(lesson.getId())
                    );
                })
                .toList();
    }

    private static String summaryWithWordCount(Lesson lesson, long words) {
        String summary = lesson.getSummary();
        return summary == null ? null : summary.replaceFirst("^[0-9]+(?= từ vựng)", Long.toString(words));
    }

    public LessonDetailDto getLessonDetail(Long lessonId) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        Course course = lesson.getCourse();

        List<HanziCharacterDto> newHanzi = hanziCharacterRepository
                .findByFirstLessonIdOrderByCharValueAsc(lessonId).stream()
                .map(h -> new HanziCharacterDto(
                        h.getCharValue(),
                        h.getPinyinDefault(),
                        h.getRadical(),
                        h.getStrokeCount(),
                        h.getDecomposition(),
                        h.getMeaningVi(),
                        h.getMnemonicVi(),
                        h.getConfusableChars()
                ))
                .toList();

        List<VocabularyDto> vocabs = vocabularyRepository
                .findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                .map(v -> new VocabularyDto(
                        v.getId(),
                        v.getSimplified(),
                        v.getPinyin(),
                        v.getPartOfSpeech(),
                        v.getMeaningVi(),
                        v.getAudioUrl(),
                        v.getExampleSentenceZh(),
                        v.getExampleSentencePinyin(),
                        v.getExampleSentenceVi()
                ))
                .toList();

        List<GrammarPointDto> grammarPoints = grammarPointRepository
                .findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                .map(g -> new GrammarPointDto(
                        g.getId(),
                        g.getTitle(),
                        g.getPattern(),
                        g.getExplanationVi(),
                        g.getExamples()
                ))
                .toList();

        CumulativeStatsDto cumulativeStats = new CumulativeStatsDto(
                vocabularyRepository.countUpToLesson(course.getId(), lesson.getOrderIndex()),
                hanziCharacterRepository.countUpToLesson(course.getId(), lesson.getOrderIndex())
        );

        return new LessonDetailDto(
                lesson.getId(),
                course.getId(),
                course.getTitle(),
                lesson.getLessonNumber(),
                lesson.getOrderIndex(),
                lesson.getTitle(),
                lesson.getLessonType(),
                summaryWithWordCount(lesson, vocabs.size()),
                newHanzi,
                vocabs,
                grammarPoints,
                cumulativeStats
        );
    }
}
