package com.hanzimaster.social;

import com.hanzimaster.auth.User;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.Instant;

@Entity
@Table(name = "user_skins")
@Getter
@Setter
@NoArgsConstructor
public class UserSkin {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Column(name = "skin_code", nullable = false, length = 64)
    private String skinCode;

    @Column(nullable = false)
    private int quantity = 1;

    @Column(name = "obtained_at", nullable = false)
    private Instant obtainedAt = Instant.now();
}
