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

    static UserMail newYearGift(Long userId) {
        UserMail mail = new UserMail();
        mail.userId = userId;
        mail.code = LoginGift.NEW_YEAR_CODE;
        mail.title = "Chúc mừng năm mới 2027!";
        mail.body = "Holyy chúc bạn năm mới nhiều niềm vui, học thêm thật nhiều chữ Hán và tự tin nói tiếng Trung mỗi ngày!";
        mail.sentDate = LoginGift.NEW_YEAR;
        mail.expiresAt = LoginGift.NEW_YEAR_END.atStartOfDay(StudyProgressService.VN_ZONE).toInstant();
        mail.rewardCoins = 1_000;
        return mail;
    }

    // One server-side reward definition for both the preview and the claim.
    public record Items(int fishingBait, int premiumBait, int luckPotions, int dungeonTickets, int skinKeys) {}

    Items items() {
        return LoginGift.NEW_YEAR_CODE.equals(code) ? new Items(10, 1, 1, 1, 1) : new Items(0, 0, 0, 0, 0);
    }

    boolean visibleAt(Instant now) {
        if (now.isBefore(sentDate.atStartOfDay(StudyProgressService.VN_ZONE).toInstant())) return false;
        return claimedAt != null || now.isBefore(expiresAt);
    }

    void claim(Instant now) {
        if (claimedAt != null) throw new IllegalArgumentException("Bạn đã nhận quà từ thư này.");
        if (now.isBefore(sentDate.atStartOfDay(StudyProgressService.VN_ZONE).toInstant())) {
            throw new IllegalArgumentException("Chưa đến thời gian nhận quà.");
        }
        if (!now.isBefore(expiresAt)) throw new IllegalArgumentException("Quà trong thư đã hết hạn.");
        claimedAt = now;
    }
}
