package com.hanzimaster.grading;

import com.hanzimaster.auth.User;
import com.hanzimaster.curriculum.Lesson;
import com.hanzimaster.exercise.Exercise;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.Map;

@Entity
@Table(name = "submissions")
@Getter
@Setter
@NoArgsConstructor
public class Submission {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    private Lesson lesson;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "exercise_id")
    private Exercise exercise;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private SubmissionMode mode;

    @Column(name = "raw_text", columnDefinition = "TEXT")
    private String rawText;

    @Column(name = "image_url", length = 500)
    private String imageUrl;

    @Column(name = "image_sha256", length = 64)
    private String imageSha256;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private SubmissionStatus status = SubmissionStatus.PENDING;

    private Integer score;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "ai_feedback_json")
    private Map<String, Object> aiFeedback;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "user_self_correction_json")
    private Map<String, Object> userSelfCorrection;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "graded_at")
    private Instant gradedAt;
}
