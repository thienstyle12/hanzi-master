package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.hanzimaster.srs.StudyProgressService;
import java.time.Clock;
import java.time.LocalDate;

@Service
@RequiredArgsConstructor
public class LoginGift {
    static final String CODE = "LOGIN_20261228";
    private static final LocalDate DAY = LocalDate.of(2026, 12, 28);
    private final Clock clock;
    private final UserRepository users;
    private final UserMailRepository mail;

    @Transactional
    public void deliver(User user) {
        LocalDate day = clock.instant().atZone(StudyProgressService.VN_ZONE).toLocalDate();
        if (!DAY.equals(day)) return;
        // The same visit can trigger both Google sign-in and the daily login quest.
        users.findLockedByEmailIgnoreCase(user.getEmail()).orElseThrow();
        if (!mail.existsByUserIdAndCode(user.getId(), CODE)) {
            mail.save(UserMail.loginGift(user.getId(), day));
        }
    }
}
