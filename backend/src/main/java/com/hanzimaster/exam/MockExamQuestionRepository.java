package com.hanzimaster.exam;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface MockExamQuestionRepository extends JpaRepository<MockExamQuestion, Long> {
    List<MockExamQuestion> findByExamIdOrderByQuestionNumberAsc(Long examId);
}
