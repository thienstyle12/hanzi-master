package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "user_fishing_inventory")
@Getter
@Setter
@NoArgsConstructor
public class UserFishingInventory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "fish_code", nullable = false, length = 50)
    private String fishCode;

    @Column(nullable = false)
    private int quantity = 0;

    @Column(name = "total_caught", nullable = false)
    private int totalCaught = 0;

    @Column(name = "shiny_quantity", nullable = false)
    private int shinyQuantity = 0;

    @Column(name = "shiny_total_caught", nullable = false)
    private int shinyTotalCaught = 0;

    @Column(name = "min_length_cm", nullable = false)
    private int minLengthCm = 0;

    @Column(name = "max_length_cm", nullable = false)
    private int maxLengthCm = 0;

    @Column(name = "first_caught_at", nullable = false)
    private Instant firstCaughtAt = Instant.now();

    @Column(name = "last_caught_at", nullable = false)
    private Instant lastCaughtAt = Instant.now();
}
