package com.hanzimaster.exam;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MockExamAttemptRepository extends JpaRepository<MockExamAttempt, Long> {
    List<MockExamAttempt> findByUserIdOrderBySubmittedAtDesc(Long userId);
    List<MockExamAttempt> findByUserIdAndExamIdOrderBySubmittedAtDesc(Long userId, Long examId);
}
