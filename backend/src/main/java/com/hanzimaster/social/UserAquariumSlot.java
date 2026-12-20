package com.hanzimaster.social;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "user_aquarium_slots")
@Getter
@Setter
@NoArgsConstructor
public class UserAquariumSlot {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "slot_type", nullable = false, length = 20)
    private String slotType; // CREATURE | ITEM

    @Column(name = "slot_index", nullable = false)
    private int slotIndex;

    @Column(name = "fish_code", nullable = false, length = 50)
    private String fishCode;

    @Column(name = "length_cm", nullable = false)
    private int lengthCm = 30;

    @Column(name = "is_shiny", nullable = false)
    private boolean shiny = false;

    @Column(name = "fishing_catch_id")
    private Long fishingCatchId;

    @Column(name = "pos_x")
    private Double posX;

    @Column(name = "pos_y")
    private Double posY;

    @Column(name = "updated_at", nullable = false)
    private Instant updatedAt = Instant.now();
}
