package com.hanzimaster.curriculum;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface GrammarPointRepository extends JpaRepository<GrammarPoint, Long> {
    List<GrammarPoint> findByLessonIdOrderByOrderIndexAsc(Long lessonId);
}
