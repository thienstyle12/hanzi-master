package com.hanzimaster.dungeon;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "dungeon_sessions")
@Getter
@Setter
@NoArgsConstructor
public class DungeonSession {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "room_code", nullable = false, unique = true, length = 16)
    private String roomCode;

    @Column(nullable = false, length = 16)
    private String mode; // SOLO | COOP

    @Column(name = "hsk_level", nullable = false, length = 16)
    private String hskLevel; // HSK1 | HSK2 | HSK3 | HSK4

    @Column(nullable = false, length = 24)
    private String status; // WAITING | IN_PROGRESS | WON | LOST

    @Column(name = "rows_count", nullable = false)
    private int rowsCount;

    @Column(name = "cols_count", nullable = false)
    private int colsCount;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "host_user_id", nullable = false)
    private User hostUser;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "guest_user_id")
    private User guestUser;

    @ElementCollection
    @CollectionTable(name = "dungeon_hidden_invites", joinColumns = @JoinColumn(name = "session_id"))
    @Column(name = "user_id", nullable = false)
    private java.util.Set<Long> hiddenInviteUsers = new java.util.HashSet<>();

    @Column(nullable = false)
    private int hearts = 3; // host

    @Column(name = "guest_hearts", nullable = false)
    private int guestHearts = 3;

    @Column(name = "max_hearts", nullable = false)
    private int maxHearts = 3;

    @Column(name = "host_energy", nullable = false)
    private int hostEnergy = 0;

    @Column(name = "guest_energy", nullable = false)
    private int guestEnergy = 0;

    @Column(name = "max_energy", nullable = false)
    private int maxEnergy = 300;

    @Column(name = "host_row", nullable = false)
    private int hostRow = 0;

    @Column(name = "host_col", nullable = false)
    private int hostCol = 0;

    @Column(name = "guest_row", nullable = false)
    private int guestRow = 0;

    @Column(name = "guest_col", nullable = false)
    private int guestCol = 0;

    @Column(name = "state_json", nullable = false, columnDefinition = "TEXT")
    private String stateJson;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt = Instant.now();

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();
}
