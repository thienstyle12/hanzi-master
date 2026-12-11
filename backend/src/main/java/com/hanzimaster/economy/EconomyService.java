package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.auth.UserRole;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.Lesson;
import com.hanzimaster.curriculum.LessonRepository;
import com.hanzimaster.economy.EconomyDtos.*;
import com.hanzimaster.srs.StudyProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
public class EconomyService {

    public static final int FREE_LESSON_LIMIT = 5;
    public static final int LESSON_UNLOCK_COST = 100;

    public static final String QUEST_DAILY_LOGIN = "DAILY_LOGIN";
    public static final String QUEST_FISHING_CATCH_3 = "FISHING_CATCH_3";
    public static final String QUEST_ARCHERY_HIT_10 = "ARCHERY_HIT_10";
    public static final String QUEST_STUDY_REVIEW_5 = "STUDY_REVIEW_5";
    public static final String QUEST_STUDY_VOCAB_5 = "STUDY_VOCAB_5";

    private record QuestSpec(
            String code,
            String titleVi,
            String descriptionVi,
            String categoryTag,
            int target,
            int rewardCoins,
            int rewardBait
    ) {
    }

    private record MilestoneSpec(
            String code,
            String titleVi,
            int requiredQuests,
            int rewardCoins,
            int rewardBait
    ) {
    }

    private record WeeklyDaySpec(int day, int rewardCoins, int rewardBait) {
    }

    private static final List<QuestSpec> QUEST_SPECS = List.of(
            new QuestSpec(QUEST_DAILY_LOGIN, "Điểm danh hằng ngày", "Đăng nhập Holyy nhận thưởng chuyên cần hằng ngày.", "Dễ", 1, 30, 0),
            new QuestSpec(QUEST_FISHING_CATCH_3, "Thử thách Câu cá Holyy", "Câu thành công 3 sinh vật dưới hồ nước.", "Mini Game", 3, 40, 2),
            new QuestSpec(QUEST_ARCHERY_HIT_10, "Xạ thủ Số đếm", "Bắn trúng 10 bia số tiếng Trung trong trò Bắn Cung.", "Luyện nghe", 10, 40, 1),
            new QuestSpec(QUEST_STUDY_REVIEW_5, "Ôn tập Hán tự FSRS", "Hoàn thành 5 lượt ôn thẻ hoặc luyện viết nét chữ Hán.", "Học tập", 5, 50, 0),
            new QuestSpec(QUEST_STUDY_VOCAB_5, "Học từ vựng mới", "Ghi nhớ 5 từ vựng HSK mới trong ngày.", "HSK 3.0", 5, 35, 0)
    );

    private static final Map<String, QuestSpec> SPEC_BY_CODE = QUEST_SPECS.stream()
            .collect(LinkedHashMap::new, (m, s) -> m.put(s.code(), s), Map::putAll);

    private static final List<MilestoneSpec> MILESTONE_SPECS = List.of(
            new MilestoneSpec("MILESTONE_1", "Quà nhỏ", 1, 10, 0),
            new MilestoneSpec("MILESTONE_3", "Rương Gỗ", 3, 20, 1),
            new MilestoneSpec("MILESTONE_4", "Rương Bạc", 4, 30, 2),
            new MilestoneSpec("MILESTONE_5", "Rương Vàng", 5, 50, 3)
    );

    private static final Map<String, MilestoneSpec> MILESTONE_BY_CODE = MILESTONE_SPECS.stream()
            .collect(LinkedHashMap::new, (m, s) -> m.put(s.code(), s), Map::putAll);

    private static final List<WeeklyDaySpec> WEEKLY_DAYS = List.of(
            new WeeklyDaySpec(1, 10, 0),
            new WeeklyDaySpec(2, 15, 0),
            new WeeklyDaySpec(3, 20, 0),
            new WeeklyDaySpec(4, 25, 0),
            new WeeklyDaySpec(5, 30, 0),
            new WeeklyDaySpec(6, 35, 0),
            new WeeklyDaySpec(7, 50, 2)
    );

    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final UserUnlockedLessonRepository unlockedLessonRepository;
    private final UserDailyQuestRepository dailyQuestRepository;
    private final UserDailyMilestoneRepository dailyMilestoneRepository;
    private final CoinTransactionRepository coinTransactionRepository;

    @Transactional
    public EconomySummaryDto getSummary(String email) {
        User user = findUser(email);
        LocalDate today = todayVn();
        List<UserDailyQuest> quests = ensureTodayQuests(user, today);

        List<DailyQuestDto> questDtos = new ArrayList<>();
        int completedQuestCount = 0;
        for (UserDailyQuest q : quests) {
            QuestSpec spec = SPEC_BY_CODE.get(q.getQuestCode());
            if (spec == null) continue;
            if (q.getProgress() >= q.getTarget()) {
                completedQuestCount++;
            }
            boolean claimable = !q.isClaimed() && q.getProgress() >= q.getTarget();
            questDtos.add(new DailyQuestDto(
                    q.getQuestCode(),
                    spec.titleVi(),
                    spec.descriptionVi(),
                    spec.categoryTag(),
                    q.getProgress(),
                    q.getTarget(),
                    q.getRewardCoins(),
                    spec.rewardBait(),
                    q.isClaimed(),
                    claimable,
                    false
            ));
        }

        Set<String> claimedMilestones = new HashSet<>();
        for (UserDailyMilestone m : dailyMilestoneRepository.findByUserIdAndMilestoneDate(user.getId(), today)) {
            claimedMilestones.add(m.getMilestoneCode());
        }

        List<DailyMilestoneDto> milestoneDtos = new ArrayList<>();
        for (MilestoneSpec ms : MILESTONE_SPECS) {
            boolean unlocked = completedQuestCount >= ms.requiredQuests();
            boolean claimed = claimedMilestones.contains(ms.code());
            milestoneDtos.add(new DailyMilestoneDto(
                    ms.code(),
                    ms.titleVi(),
                    ms.requiredQuests(),
                    ms.rewardCoins(),
                    ms.rewardBait(),
                    unlocked,
                    claimed,
                    unlocked && !claimed
            ));
        }

        WeeklyCheckinDto weeklyDto = buildWeeklyCheckinDto(user, today);

        List<Long> unlockedIds = unlockedLessonRepository.findByUserId(user.getId()).stream()
                .map(u -> u.getLesson().getId())
                .toList();

        List<CoinTransactionDto> recentTx = coinTransactionRepository.findTop12ByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(tx -> new CoinTransactionDto(tx.getId(), tx.getDelta(), tx.getReason(), tx.getNote(), tx.getCreatedAt()))
                .toList();

        return new EconomySummaryDto(
                user.getCoins(),
                user.getFishingBait(),
                FishCatalog.BAIT_PRICE,
                FREE_LESSON_LIMIT,
                LESSON_UNLOCK_COST,
                completedQuestCount,
                QUEST_SPECS.size(),
                unlockedIds,
                questDtos,
                milestoneDtos,
                weeklyDto,
                recentTx
        );
    }

    public static int calculateLessonUnlockCost(String courseCode, int lessonNumber) {
        if (lessonNumber <= FREE_LESSON_LIMIT) {
            return 0;
        }
        String upper = courseCode == null ? "" : courseCode.toUpperCase(Locale.ROOT);
        int offset = lessonNumber - (FREE_LESSON_LIMIT + 1);
        if (upper.contains("HSK4") || upper.contains("HSK 4")) {
            return 400 + offset * 40;
        }
        if (upper.contains("HSK3") || upper.contains("HSK 3")) {
            return 300 + offset * 30;
        }
        if (upper.contains("HSK2") || upper.contains("HSK 2")) {
            return 200 + offset * 20;
        }
        return 100 + offset * 10;
    }

    @Transactional
    public UnlockLessonResponse unlockLesson(String email, Long lessonId) {
        User user = findUser(email);
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        if (lesson.getLessonNumber() <= FREE_LESSON_LIMIT
                || user.getRole() == UserRole.ADMIN
                || unlockedLessonRepository.existsByUserIdAndLessonId(user.getId(), lessonId)) {
            return new UnlockLessonResponse(lessonId, true, 0, user.getCoins());
        }

        int cost = calculateLessonUnlockCost(lesson.getCourse().getCode(), lesson.getLessonNumber());

        if (user.getCoins() < cost) {
            throw new IllegalArgumentException(
                    "Bạn cần " + cost + " Xu để mở khóa bài học này (hiện có " + user.getCoins() + " Xu).");
        }

        adjustCoins(user, -cost, "UNLOCK_LESSON", "Mở khóa Bài " + lesson.getLessonNumber() + " (" + lesson.getCourse().getCode() + ")");

        UserUnlockedLesson entry = new UserUnlockedLesson();
        entry.setUser(user);
        entry.setLesson(lesson);
        entry.setCostCoins(cost);
        entry.setUnlockedAt(Instant.now());
        unlockedLessonRepository.save(entry);

        return new UnlockLessonResponse(lessonId, true, cost, user.getCoins());
    }

    @Transactional
    public EconomySummaryDto claimQuest(String email, String questCode) {
        User user = findUser(email);
        LocalDate today = todayVn();
        ensureTodayQuests(user, today);

        UserDailyQuest quest = dailyQuestRepository
                .findByUserIdAndQuestDateAndQuestCode(user.getId(), today, questCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy nhiệm vụ: " + questCode));

        if (quest.isClaimed()) {
            throw new IllegalArgumentException("Bạn đã nhận thưởng nhiệm vụ này hôm nay rồi.");
        }
        if (quest.getProgress() < quest.getTarget()) {
            throw new IllegalArgumentException("Bạn chưa hoàn thành đủ tiến độ nhiệm vụ này.");
        }

        quest.setClaimed(true);
        quest.setClaimedAt(Instant.now());
        dailyQuestRepository.save(quest);

        QuestSpec spec = SPEC_BY_CODE.get(questCode);
        String label = spec != null ? spec.titleVi() : questCode;
        int baitBonus = spec != null ? spec.rewardBait() : 0;
        if (baitBonus > 0) {
            user.setFishingBait(user.getFishingBait() + baitBonus);
        }
        String note = "Nhận thưởng nhiệm vụ: " + label + (baitBonus > 0 ? " (+" + baitBonus + " Mồi)" : "");
        adjustCoins(user, quest.getRewardCoins(), "DAILY_QUEST", note);

        return getSummary(email);
    }

    @Transactional
    public EconomySummaryDto claimMilestone(String email, String milestoneCode) {
        MilestoneSpec spec = MILESTONE_BY_CODE.get(milestoneCode);
        if (spec == null) {
            throw new ResourceNotFoundException("Không tìm thấy mốc rương thưởng: " + milestoneCode);
        }
        User user = findUser(email);
        LocalDate today = todayVn();
        List<UserDailyQuest> quests = ensureTodayQuests(user, today);

        int completedCount = 0;
        for (UserDailyQuest q : quests) {
            if (SPEC_BY_CODE.containsKey(q.getQuestCode()) && q.getProgress() >= q.getTarget()) {
                completedCount++;
            }
        }
        if (completedCount < spec.requiredQuests()) {
            throw new IllegalArgumentException(
                    "Bạn cần hoàn thành ít nhất " + spec.requiredQuests() + " nhiệm vụ trong ngày để mở " + spec.titleVi() + ".");
        }
        if (dailyMilestoneRepository.existsByUserIdAndMilestoneDateAndMilestoneCode(user.getId(), today, milestoneCode)) {
            throw new IllegalArgumentException("Bạn đã mở " + spec.titleVi() + " hôm nay rồi.");
        }

        UserDailyMilestone record = new UserDailyMilestone();
        record.setUser(user);
        record.setMilestoneDate(today);
        record.setMilestoneCode(milestoneCode);
        record.setRewardCoins(spec.rewardCoins());
        record.setRewardBait(spec.rewardBait());
        record.setClaimedAt(Instant.now());
        dailyMilestoneRepository.save(record);

        if (spec.rewardBait() > 0) {
            user.setFishingBait(user.getFishingBait() + spec.rewardBait());
        }
        String note = "Mở " + spec.titleVi() + " (Mốc " + spec.requiredQuests() + " nhiệm vụ)"
                + (spec.rewardBait() > 0 ? " (+" + spec.rewardBait() + " Mồi)" : "");
        adjustCoins(user, spec.rewardCoins(), "DAILY_MILESTONE", note);

        return getSummary(email);
    }

    @Transactional
    public EconomySummaryDto claimWeeklyCheckin(String email) {
        User user = findUser(email);
        LocalDate today = todayVn();
        if (today.equals(user.getLastWeeklyCheckinDate())) {
            throw new IllegalArgumentException("Bạn đã điểm danh tuần hôm nay rồi.");
        }

        int current = user.getWeeklyCheckinDay();
        int nextDay = (current >= 7 || current < 0) ? 1 : current + 1;
        WeeklyDaySpec spec = WEEKLY_DAYS.get(nextDay - 1);

        user.setWeeklyCheckinDay(nextDay);
        user.setLastWeeklyCheckinDate(today);
        if (spec.rewardBait() > 0) {
            user.setFishingBait(user.getFishingBait() + spec.rewardBait());
        }

        String note = "Điểm danh tuần Ngày " + nextDay
                + (spec.rewardBait() > 0 ? " (+" + spec.rewardBait() + " Mồi)" : "");
        adjustCoins(user, spec.rewardCoins(), "WEEKLY_CHECKIN", note);

        return getSummary(email);
    }

    @Transactional
    public void incrementQuestProgress(User user, String questCode, int delta) {
        if (user == null || delta <= 0 || !SPEC_BY_CODE.containsKey(questCode)) {
            return;
        }
        LocalDate today = todayVn();
        ensureTodayQuests(user, today);
        dailyQuestRepository.findByUserIdAndQuestDateAndQuestCode(user.getId(), today, questCode)
                .ifPresent(quest -> {
                    int next = Math.min(quest.getTarget(), quest.getProgress() + delta);
                    if (next > quest.getProgress()) {
                        quest.setProgress(next);
                        dailyQuestRepository.save(quest);
                    }
                });
    }

    public void adjustCoins(User user, int delta, String reason, String note) {
        user.setCoins(Math.max(0, user.getCoins() + delta));
        user.setUpdatedAt(Instant.now());
        userRepository.save(user);

        CoinTransaction tx = new CoinTransaction();
        tx.setUser(user);
        tx.setDelta(delta);
        tx.setReason(reason);
        tx.setNote(note);
        tx.setCreatedAt(Instant.now());
        coinTransactionRepository.save(tx);
    }

    private WeeklyCheckinDto buildWeeklyCheckinDto(User user, LocalDate today) {
        boolean checkedInToday = today.equals(user.getLastWeeklyCheckinDate());
        int rawDay = user.getWeeklyCheckinDay();
        int effectiveDay;
        if (checkedInToday) {
            effectiveDay = Math.max(1, Math.min(7, rawDay));
        } else {
            effectiveDay = (rawDay >= 7 || rawDay < 0) ? 0 : rawDay;
        }

        int highlightDay = checkedInToday ? effectiveDay : Math.min(7, effectiveDay + 1);
        List<WeeklyCheckinDayDto> dayDtos = new ArrayList<>();
        for (WeeklyDaySpec spec : WEEKLY_DAYS) {
            boolean claimed = spec.day() <= effectiveDay;
            boolean isToday = spec.day() == highlightDay;
            dayDtos.add(new WeeklyCheckinDayDto(
                    spec.day(),
                    spec.rewardCoins(),
                    spec.rewardBait(),
                    claimed,
                    isToday
            ));
        }
        return new WeeklyCheckinDto(effectiveDay, checkedInToday, dayDtos);
    }

    private List<UserDailyQuest> ensureTodayQuests(User user, LocalDate today) {
        List<UserDailyQuest> existing = dailyQuestRepository.findByUserIdAndQuestDateOrderByIdAsc(user.getId(), today);
        Map<String, UserDailyQuest> byCode = new HashMap<>();
        for (UserDailyQuest q : existing) {
            byCode.put(q.getQuestCode(), q);
        }

        boolean createdAny = false;
        for (QuestSpec spec : QUEST_SPECS) {
            if (!byCode.containsKey(spec.code())) {
                UserDailyQuest q = new UserDailyQuest();
                q.setUser(user);
                q.setQuestDate(today);
                q.setQuestCode(spec.code());
                q.setTarget(spec.target());
                q.setRewardCoins(spec.rewardCoins());
                q.setProgress(QUEST_DAILY_LOGIN.equals(spec.code()) ? 1 : 0);
                q.setClaimed(false);
                dailyQuestRepository.save(q);
                createdAny = true;
            }
        }
        if (createdAny) {
            return dailyQuestRepository.findByUserIdAndQuestDateOrderByIdAsc(user.getId(), today);
        }
        return existing;
    }

    private LocalDate todayVn() {
        return LocalDate.now(StudyProgressService.VN_ZONE);
    }

    public User findUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }
}
