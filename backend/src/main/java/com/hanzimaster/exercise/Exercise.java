package com.hanzimaster.exercise;

import com.hanzimaster.curriculum.Lesson;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@Entity
@Table(name = "exercises")
@Getter
@Setter
@NoArgsConstructor
public class Exercise {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    private Lesson lesson;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 30)
    private ExerciseType type;

    @Column(nullable = false)
    private int difficulty = 1;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "prompt_json", nullable = false)
    private Map<String, Object> prompt = new HashMap<>();

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "accepted_answers_json", nullable = false)
    private List<Object> acceptedAnswers = new ArrayList<>();

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "required_vocab_ids", nullable = false)
    private List<Long> requiredVocabIds = new ArrayList<>();

    @Column(name = "max_lesson_order_index", nullable = false)
    private int maxLessonOrderIndex;

    @Column(name = "order_index", nullable = false)
    private int orderIndex = 0;
}
