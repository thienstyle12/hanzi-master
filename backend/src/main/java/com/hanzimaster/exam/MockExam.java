package com.hanzimaster.exam;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "mock_exams")
@Getter
@Setter
@NoArgsConstructor
public class MockExam {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 60)
    private String code;

    @Column(nullable = false, length = 255)
    private String title;

    @Column(name = "hsk_level", nullable = false, length = 20)
    private String hskLevel = "HSK1_V3";

    @Column(columnDefinition = "TEXT")
    private String description;

    @Column(name = "listening_duration_sec", nullable = false)
    private int listeningDurationSec = 720;

    @Column(name = "reading_duration_sec", nullable = false)
    private int readingDurationSec = 1080;

    @Column(name = "total_questions", nullable = false)
    private int totalQuestions = 40;

    @Column(name = "pass_score", nullable = false)
    private int passScore = 120;

    @Column(name = "order_index", nullable = false)
    private int orderIndex = 1;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();
}
