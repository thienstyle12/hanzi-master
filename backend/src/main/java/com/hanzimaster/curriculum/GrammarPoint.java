package com.hanzimaster.curriculum;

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
@Table(name = "grammar_points")
@Getter
@Setter
@NoArgsConstructor
public class GrammarPoint {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    private Lesson lesson;

    @Column(nullable = false, length = 200)
    private String title;

    @Column(nullable = false, length = 255)
    private String pattern;

    @Column(name = "explanation_vi", nullable = false, columnDefinition = "TEXT")
    private String explanationVi;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "examples_json", nullable = false)
    private List<Map<String, String>> examples = new ArrayList<>();

    @Column(name = "order_index", nullable = false)
    private int orderIndex = 0;
}
