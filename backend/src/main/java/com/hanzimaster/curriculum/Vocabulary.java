package com.hanzimaster.curriculum;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "vocabularies")
@Getter
@Setter
@NoArgsConstructor
public class Vocabulary {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "lesson_id", nullable = false)
    private Lesson lesson;

    @Column(nullable = false, length = 50)
    private String simplified;

    @Column(nullable = false, length = 120)
    private String pinyin;

    @Column(name = "part_of_speech", length = 30)
    private String partOfSpeech;

    @Column(name = "meaning_vi", nullable = false, length = 255)
    private String meaningVi;

    @Column(name = "audio_url", length = 500)
    private String audioUrl;

    @Column(name = "example_sentence_zh", columnDefinition = "TEXT")
    private String exampleSentenceZh;

    @Column(name = "example_sentence_pinyin", columnDefinition = "TEXT")
    private String exampleSentencePinyin;

    @Column(name = "example_sentence_vi", columnDefinition = "TEXT")
    private String exampleSentenceVi;

    // Historical reviews still resolve retired entries by ID.
    @Column(name = "in_curriculum", nullable = false)
    private boolean inCurriculum = true;

    @Column(name = "order_index", nullable = false)
    private int orderIndex = 0;
}
