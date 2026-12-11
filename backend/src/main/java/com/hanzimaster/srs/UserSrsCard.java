package com.hanzimaster.srs;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "user_srs_cards", uniqueConstraints = {
        @UniqueConstraint(columnNames = {"user_id", "target_type", "target_id", "direction"})
})
@Getter
@Setter
@NoArgsConstructor
public class UserSrsCard {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(name = "target_type", nullable = false, length = 20)
    private SrsTargetType targetType;

    @Column(name = "target_id", nullable = false, length = 64)
    private String targetId;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private SrsDirection direction;

    @Column(nullable = false)
    private double stability = 0.0;

    @Column(nullable = false)
    private double difficulty = 5.0;

    @Column(nullable = false)
    private int reps = 0;

    @Column(nullable = false)
    private int lapses = 0;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private SrsState state = SrsState.NEW;

    @Column(name = "last_review_at")
    private Instant lastReviewAt;

    @Column(name = "next_review_at", nullable = false)
    private Instant nextReviewAt = Instant.now();
}
