package com.hanzimaster.auth;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "users")
@org.hibernate.annotations.DynamicUpdate
@Getter
@Setter
@NoArgsConstructor
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 255)
    private String email;

    @Column(name = "password_hash", nullable = true, length = 255)
    private String passwordHash;

    @Column(name = "display_name", nullable = false, length = 120)
    private String displayName;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 20)
    private UserRole role = UserRole.USER;

    @Enumerated(EnumType.STRING)
    @Column(name = "auth_provider", nullable = false, length = 20)
    private AuthProvider authProvider = AuthProvider.LOCAL;

    @Column(name = "google_sub", unique = true, length = 255)
    private String googleSub;

    @Column(name = "avatar_url", length = 500)
    private String avatarUrl;

    @Column(name = "streak_days", nullable = false)
    private int streakDays = 0;

    @Column(name = "last_study_date")
    private LocalDate lastStudyDate;

    @Column(name = "daily_ai_quota_used", nullable = false)
    private int dailyAiQuotaUsed = 0;

    @Column(name = "quota_reset_date")
    private LocalDate quotaResetDate;

    @Column(name = "coins", nullable = false)
    private int coins = 60;

    @Column(name = "fishing_bait", nullable = false)
    private int fishingBait = 3;

    @Column(name = "weekly_checkin_day", nullable = false)
    private int weeklyCheckinDay = 0;

    @Column(name = "last_weekly_checkin_date")
    private LocalDate lastWeeklyCheckinDate;

    @Column(name = "last_lucky_wheel_date")
    private LocalDate lastLuckyWheelDate;

    @Column(name = "skin_keys", nullable = false)
    private int skinKeys = 0;

    @Column(name = "dungeon_tickets", nullable = false)
    private int dungeonTickets;

    @Column(name = "premium_bait", nullable = false)
    private int premiumBait = 0;

    @Column(name = "equipped_skin_code", length = 64)
    private String equippedSkinCode;

    @Column(name = "aquarium_tier", nullable = false, length = 20)
    private String aquariumTier = "SMALL";

    @Column(name = "chalkboard_owned", nullable = false)
    private boolean chalkboardOwned;

    @Column(name = "chalkboard_active", nullable = false)
    private boolean chalkboardActive;

    @Column(name = "luck_potions", nullable = false)
    private int luckPotions = 0;

    @Column(name = "luck_buff_expires_at")
    private Instant luckBuffExpiresAt;

    @Column(name = "created_at", nullable = false, updatable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();
}
