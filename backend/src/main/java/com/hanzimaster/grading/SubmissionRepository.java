package com.hanzimaster.grading;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface SubmissionRepository extends JpaRepository<Submission, Long> {
    List<Submission> findByUserIdAndLessonIdOrderByCreatedAtDesc(Long userId, Long lessonId);
    List<Submission> findByUserIdOrderByCreatedAtDesc(Long userId);

    Optional<Submission> findFirstByUserIdAndLessonIdAndModeAndImageSha256AndStatusOrderByCreatedAtDesc(
            Long userId,
            Long lessonId,
            SubmissionMode mode,
            String imageSha256,
            SubmissionStatus status
    );

    List<Submission> findByUserIdAndLessonIdAndModeInOrderByCreatedAtDesc(
            Long userId,
            Long lessonId,
            List<SubmissionMode> modes
    );
}
