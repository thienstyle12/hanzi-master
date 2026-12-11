package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

public interface UserDailyQuestRepository extends JpaRepository<UserDailyQuest, Long> {
    List<UserDailyQuest> findByUserIdAndQuestDateOrderByIdAsc(Long userId, LocalDate questDate);
    Optional<UserDailyQuest> findByUserIdAndQuestDateAndQuestCode(Long userId, LocalDate questDate, String questCode);
}
