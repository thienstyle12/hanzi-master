package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface VocabularyRepository extends JpaRepository<Vocabulary, Long> {
    List<Vocabulary> findByLessonIdOrderByOrderIndexAsc(Long lessonId);

    List<Vocabulary> findByLessonCourseCodeIn(Collection<String> courseCodes);

    List<Vocabulary> findByLessonCourseIdAndLessonOrderIndexLessThanEqual(Long courseId, int maxOrderIndex);

    Optional<Vocabulary> findByLessonIdAndSimplified(Long lessonId, String simplified);

    long countByLessonId(Long lessonId);

    @Query("""
            SELECT COUNT(v) FROM Vocabulary v
            WHERE v.lesson.course.id = :courseId
              AND v.lesson.orderIndex <= :maxOrderIndex
            """)
    long countUpToLesson(@Param("courseId") Long courseId, @Param("maxOrderIndex") int maxOrderIndex);
}
