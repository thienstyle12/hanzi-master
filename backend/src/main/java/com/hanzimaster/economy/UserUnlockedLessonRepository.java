package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UserUnlockedLessonRepository extends JpaRepository<UserUnlockedLesson, Long> {
    List<UserUnlockedLesson> findByUserId(Long userId);
    boolean existsByUserIdAndLessonId(Long userId, Long lessonId);
}
