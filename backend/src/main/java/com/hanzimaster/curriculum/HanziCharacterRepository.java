package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;

public interface HanziCharacterRepository extends JpaRepository<HanziCharacter, String> {
    List<HanziCharacter> findByFirstLessonIdOrderByCharValueAsc(Long lessonId);

    List<HanziCharacter> findByFirstLessonCourseCodeIn(Collection<String> courseCodes);

    List<HanziCharacter> findByFirstLessonCourseIdAndFirstLessonOrderIndexLessThanEqual(Long courseId, int maxOrderIndex);

    long countByFirstLessonId(Long lessonId);

    @Query("""
            SELECT COUNT(h) FROM HanziCharacter h
            WHERE h.firstLesson.course.id = :courseId
              AND h.firstLesson.orderIndex <= :maxOrderIndex
            """)
    long countUpToLesson(@Param("courseId") Long courseId, @Param("maxOrderIndex") int maxOrderIndex);
}
