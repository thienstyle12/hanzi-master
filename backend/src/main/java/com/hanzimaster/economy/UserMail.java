package com.hanzimaster.economy;

import com.hanzimaster.srs.StudyProgressService;
import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.Instant;
import java.time.LocalDate;

@Entity
@Table(name = "user_mail", uniqueConstraints = @UniqueConstraint(columnNames = {"user_id", "code"}))
@Getter
@NoArgsConstructor
public class UserMail {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;
    @Column(name = "user_id", nullable = false)
    private Long userId;
    @Column(nullable = false, length = 60)
    private String code;
    @Column(nullable = false, length = 120)
    private String title;
    @Column(nullable = false, length = 500)
    private String body;
    @Column(nullable = false)
    private LocalDate sentDate;
    @Column(nullable = false)
    private int rewardCoins;
    @Column(nullable = false)
    private Instant expiresAt;
    private Instant claimedAt;

    static UserMail loginGift(Long userId, LocalDate date) {
        UserMail mail = new UserMail();
        mail.userId = userId;
        mail.code = LoginGift.CODE;
        mail.title = "Quà đăng nhập 28/12";
        mail.body = "Cảm ơn bạn đã ghé Holyy ngày 28/12/2026. Chúc bạn học thật vui!";
        mail.sentDate = date;
        mail.expiresAt = date.plusDays(1).atStartOfDay(StudyProgressService.VN_ZONE).toInstant();
        mail.rewardCoins = 10_000;
        return mail;
    }

    boolean visibleAt(Instant now) {
        return claimedAt != null || now.isBefore(expiresAt);
    }

    void claim(Instant now) {
        if (claimedAt != null) throw new IllegalArgumentException("Bạn đã nhận quà từ thư này.");
        if (!now.isBefore(expiresAt)) throw new IllegalArgumentException("Quà trong thư đã hết hạn.");
        claimedAt = now;
    }
}
