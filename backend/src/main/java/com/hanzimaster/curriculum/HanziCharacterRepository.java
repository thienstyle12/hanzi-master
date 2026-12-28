package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface HanziCharacterRepository extends JpaRepository<HanziCharacter, String> {
    // firstLesson also records components used to explain a word's strokes.
    // For PREP they are study targets only when the lesson lists the character as a word.
    String PREP_CODES = "('HANYU_1A', 'HSK2_V3', 'HSK3_V3', 'HSK4_V3')";
    String STUDY_TARGET = " and (h.firstLesson.course.code not in " + PREP_CODES + """
             or exists (select v.id from Vocabulary v where v.lesson = h.firstLesson
                         and v.inCurriculum = true and v.simplified = h.charValue))
            """;

    @Query("select h from HanziCharacter h where 1=1" + STUDY_TARGET)
    List<HanziCharacter> findStudyCharacters();

    @Query("select h from HanziCharacter h where h.firstLesson.id = ?1" + STUDY_TARGET + " order by h.charValue")
    List<HanziCharacter> findByFirstLessonIdOrderByCharValueAsc(Long lessonId);

    @Query("select h from HanziCharacter h where h.firstLesson.course.code in ?1" + STUDY_TARGET)
    List<HanziCharacter> findByFirstLessonCourseCodeIn(Collection<String> courseCodes);

    @Query("select h from HanziCharacter h where h.firstLesson.course.id = ?1 and h.firstLesson.orderIndex <= ?2" + STUDY_TARGET)
    List<HanziCharacter> findByFirstLessonCourseIdAndFirstLessonOrderIndexLessThanEqual(Long courseId, int maxOrderIndex);

    @Query("select count(h) from HanziCharacter h where h.firstLesson.id = ?1" + STUDY_TARGET)
    long countByFirstLessonId(Long lessonId);

    @Query("""
            SELECT COUNT(h) FROM HanziCharacter h
            WHERE h.firstLesson.course.id = :courseId
              AND h.firstLesson.orderIndex <= :maxOrderIndex
            """ + STUDY_TARGET)
    long countUpToLesson(@Param("courseId") Long courseId, @Param("maxOrderIndex") int maxOrderIndex);
}
