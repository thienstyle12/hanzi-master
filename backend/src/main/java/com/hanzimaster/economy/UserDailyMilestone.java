package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(
        name = "user_daily_milestones",
        uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "milestone_date", "milestone_code"})
)
@Getter
@Setter
@NoArgsConstructor
public class UserDailyMilestone {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "milestone_date", nullable = false)
    private LocalDate milestoneDate;

    @Column(name = "milestone_code", nullable = false, length = 30)
    private String milestoneCode;

    @Column(name = "reward_coins", nullable = false)
    private int rewardCoins = 0;

    @Column(name = "reward_bait", nullable = false)
    private int rewardBait = 0;

    @Column(name = "claimed_at", nullable = false)
    private Instant claimedAt = Instant.now();
}
