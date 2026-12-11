package com.hanzimaster.exam;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Entity
@Table(
        name = "mock_exam_questions",
        uniqueConstraints = @UniqueConstraint(columnNames = {"exam_id", "question_number"})
)
@Getter
@Setter
@NoArgsConstructor
public class MockExamQuestion {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "exam_id", nullable = false)
    private MockExam exam;

    @Column(name = "question_number", nullable = false)
    private int questionNumber;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private ExamSection section;

    @Column(name = "part_number", nullable = false)
    private int partNumber;

    @Column(name = "part_title", nullable = false, length = 200)
    private String partTitle;

    @Column(name = "question_type", nullable = false, length = 30)
    private String questionType;

    @Column(name = "audio_script_zh", columnDefinition = "TEXT")
    private String audioScriptZh;

    @Column(name = "audio_script_pinyin", columnDefinition = "TEXT")
    private String audioScriptPinyin;

    @Column(name = "prompt_zh", columnDefinition = "TEXT")
    private String promptZh;

    @Column(name = "prompt_pinyin", columnDefinition = "TEXT")
    private String promptPinyin;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "visual_scene_json")
    private Map<String, Object> visualScene;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "options_json", nullable = false)
    private List<Map<String, Object>> options = new ArrayList<>();

    @Column(name = "correct_answer", nullable = false, length = 40)
    private String correctAnswer;

    @Column(name = "explanation_vi", nullable = false, columnDefinition = "TEXT")
    private String explanationVi;

    @Column(nullable = false)
    private int points = 5;
}
