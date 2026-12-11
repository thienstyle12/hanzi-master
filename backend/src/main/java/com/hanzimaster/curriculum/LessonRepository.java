package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface LessonRepository extends JpaRepository<Lesson, Long> {
    List<Lesson> findByCourseIdOrderByOrderIndexAsc(Long courseId);
    Optional<Lesson> findByCourseIdAndLessonNumber(Long courseId, int lessonNumber);
    long countByCourseId(Long courseId);
}
