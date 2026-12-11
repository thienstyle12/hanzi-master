package com.hanzimaster.curriculum;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "hanzi_characters")
@Getter
@Setter
@NoArgsConstructor
public class HanziCharacter {

    @Id
    @Column(name = "char_value", nullable = false, length = 4)
    private String charValue;

    @Column(name = "pinyin_default", nullable = false, length = 30)
    private String pinyinDefault;

    @Column(length = 10)
    private String radical;

    @Column(name = "stroke_count")
    private Integer strokeCount;

    @Column(length = 100)
    private String decomposition;

    @Column(name = "meaning_vi", nullable = false, length = 255)
    private String meaningVi;

    @Column(name = "mnemonic_vi", columnDefinition = "TEXT")
    private String mnemonicVi;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "confusable_chars", nullable = false)
    private List<String> confusableChars = new ArrayList<>();

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "first_lesson_id")
    private Lesson firstLesson;
}
