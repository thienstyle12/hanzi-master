package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "user_daily_quests")
@Getter
@Setter
@NoArgsConstructor
public class UserDailyQuest {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "quest_date", nullable = false)
    private LocalDate questDate;

    @Column(name = "quest_code", nullable = false, length = 40)
    private String questCode;

    @Column(nullable = false)
    private int progress = 0;

    @Column(nullable = false)
    private int target;

    @Column(name = "reward_coins", nullable = false)
    private int rewardCoins;

    @Column(nullable = false)
    private boolean claimed = false;

    @Column(name = "claimed_at")
    private Instant claimedAt;
}
