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
    static final String NEW_YEAR_CODE = "NEW_YEAR_2027";
    static final LocalDate NEW_YEAR = LocalDate.of(2027, 1, 1);
    static final LocalDate NEW_YEAR_END = NEW_YEAR.plusDays(3);
    private static final LocalDate DAY = LocalDate.of(2026, 12, 28);
    private final Clock clock;
    private final UserRepository users;
    private final UserMailRepository mail;

    @Transactional
    public void deliver(User user) {
        LocalDate day = clock.instant().atZone(StudyProgressService.VN_ZONE).toLocalDate();
        boolean newYear = !day.isBefore(NEW_YEAR) && day.isBefore(NEW_YEAR_END);
        if (!newYear && !DAY.equals(day)) return;
        String code = newYear ? NEW_YEAR_CODE : CODE;
        // The same visit can trigger both Google sign-in and the daily login quest.
        users.findLockedByEmailIgnoreCase(user.getEmail()).orElseThrow();
        if (!mail.existsByUserIdAndCode(user.getId(), code)) {
            mail.save(newYear ? UserMail.newYearGift(user.getId()) : UserMail.loginGift(user.getId(), day));
        }
    }
}
