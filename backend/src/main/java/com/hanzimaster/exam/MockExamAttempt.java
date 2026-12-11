package com.hanzimaster.exam;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.Instant;
import java.util.HashMap;
import java.util.Map;

@Entity
@Table(name = "mock_exam_attempts")
@Getter
@Setter
@NoArgsConstructor
public class MockExamAttempt {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "exam_id", nullable = false)
    private MockExam exam;

    @Column(name = "listening_score", nullable = false)
    private int listeningScore;

    @Column(name = "reading_score", nullable = false)
    private int readingScore;

    @Column(name = "total_score", nullable = false)
    private int totalScore;

    @Column(nullable = false)
    private boolean passed;

    @Column(name = "correct_count", nullable = false)
    private int correctCount;

    @Column(name = "total_questions", nullable = false)
    private int totalQuestions;

    @Column(name = "duration_seconds", nullable = false)
    private int durationSeconds = 0;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "answers_json", nullable = false)
    private Map<String, String> answers = new HashMap<>();

    @Column(name = "submitted_at", nullable = false)
    private Instant submittedAt = Instant.now();
}
