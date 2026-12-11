package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.LocalDate;
import java.util.List;

public interface UserDailyMilestoneRepository extends JpaRepository<UserDailyMilestone, Long> {
    List<UserDailyMilestone> findByUserIdAndMilestoneDate(Long userId, LocalDate milestoneDate);

    boolean existsByUserIdAndMilestoneDateAndMilestoneCode(Long userId, LocalDate milestoneDate, String milestoneCode);
}
