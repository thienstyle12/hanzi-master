package com.hanzimaster.curriculum;

import jakarta.persistence.*;
import lombok.*;

import java.io.Serializable;

@Entity
@Table(name = "vocab_hanzi_map")
@Getter
@Setter
@NoArgsConstructor
public class VocabHanziMap {

    @EmbeddedId
    private VocabHanziMapId id;

    @ManyToOne(fetch = FetchType.LAZY)
    @MapsId("vocabId")
    @JoinColumn(name = "vocab_id", nullable = false)
    private Vocabulary vocabulary;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "hanzi_char", nullable = false)
    private HanziCharacter hanziCharacter;

    @Embeddable
    @Getter
    @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @EqualsAndHashCode
    public static class VocabHanziMapId implements Serializable {
        @Column(name = "vocab_id")
        private Long vocabId;

        @Column(name = "position")
        private Integer position;
    }
}
