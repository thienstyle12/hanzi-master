package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface VocabularyRepository extends JpaRepository<Vocabulary, Long> {
    @Query("select v from Vocabulary v where v.lesson.id = ?1 and v.inCurriculum = true order by v.orderIndex")
    List<Vocabulary> findByLessonIdOrderByOrderIndexAsc(Long lessonId);

    @Query("select v from Vocabulary v where v.lesson.course.code in ?1 and v.inCurriculum = true")
    List<Vocabulary> findByLessonCourseCodeIn(Collection<String> courseCodes);

    @Query("select v from Vocabulary v where v.lesson.course.id = ?1 and v.lesson.orderIndex <= ?2 and v.inCurriculum = true")
    List<Vocabulary> findByLessonCourseIdAndLessonOrderIndexLessThanEqual(Long courseId, int maxOrderIndex);

    @Query("select v from Vocabulary v where v.lesson.id = ?1 and v.simplified = ?2 and v.inCurriculum = true")
    Optional<Vocabulary> findByLessonIdAndSimplified(Long lessonId, String simplified);

    @Query("select count(v) from Vocabulary v where v.lesson.id = ?1 and v.inCurriculum = true")
    long countByLessonId(Long lessonId);

    @Query("""
            SELECT COUNT(v) FROM Vocabulary v
            WHERE v.lesson.course.id = :courseId
              AND v.lesson.orderIndex <= :maxOrderIndex AND v.inCurriculum = true
            """)
    long countUpToLesson(@Param("courseId") Long courseId, @Param("maxOrderIndex") int maxOrderIndex);
}
