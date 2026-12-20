package com.hanzimaster.economy;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "user_fishing_catches")
@Getter
@Setter
@NoArgsConstructor
public class UserFishingCatch {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "inventory_id", nullable = false)
    private UserFishingInventory inventory;

    @Column(name = "length_cm")
    private Integer lengthCm;

    @Column(name = "is_shiny", nullable = false)
    private boolean shiny;

    @Column(name = "caught_at")
    private Instant caughtAt;
}
