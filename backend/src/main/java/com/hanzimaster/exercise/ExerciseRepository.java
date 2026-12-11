package com.hanzimaster.exercise;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Collection;
import java.util.List;

public interface ExerciseRepository extends JpaRepository<Exercise, Long> {
    List<Exercise> findByLessonIdOrderByOrderIndexAsc(Long lessonId);
    List<Exercise> findByLessonIdAndTypeOrderByOrderIndexAsc(Long lessonId, ExerciseType type);
    List<Exercise> findByLessonCourseCodeInAndTypeIn(Collection<String> courseCodes, Collection<ExerciseType> types);
}
