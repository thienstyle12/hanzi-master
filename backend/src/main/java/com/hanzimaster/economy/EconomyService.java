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
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
public class EconomyService {

    public static final int FREE_LESSON_LIMIT = 5;
    public static final int LESSON_UNLOCK_COST = 100;
    public static final int LUCKY_WHEEL_EXTRA_SPIN_COST = 30;

    public static final String QUEST_DAILY_LOGIN = "DAILY_LOGIN";
    public static final String QUEST_FISHING_CATCH_3 = "FISHING_CATCH_3";
    public static final String QUEST_ARCHERY_HIT_10 = "ARCHERY_HIT_10";
    public static final String QUEST_STUDY_REVIEW_5 = "STUDY_REVIEW_5";
    public static final String QUEST_STUDY_VOCAB_5 = "STUDY_VOCAB_5";

    public static final String QUEST_FINAL_BOSS = "DUNGEON_FINAL_BOSS";
    public static final String QUEST_WHEEL_10 = "LUCKY_WHEEL_10";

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
            int rewardBait,
            int rewardTickets,
            int rewardSkinKeys
    ) {
    }

    private record WeeklyDaySpec(int day, int rewardCoins, int rewardBait) {
    }

    private static final List<QuestSpec> QUEST_SPECS = List.of(
            new QuestSpec(QUEST_DAILY_LOGIN, "Điểm danh hằng ngày", "Đăng nhập Holyy nhận thưởng chuyên cần hằng ngày.", "Dễ", 1, 10, 0),
            new QuestSpec(QUEST_FISHING_CATCH_3, "Thử thách Câu cá Holyy", "Câu thành công 3 sinh vật dưới hồ nước.", "Mini Game", 3, 20, 0),
            new QuestSpec(QUEST_ARCHERY_HIT_10, "Xạ thủ Số đếm", "Bắn trúng 10 bia số tiếng Trung trong trò Bắn Cung.", "Luyện nghe", 10, 20, 0),
            new QuestSpec(QUEST_STUDY_REVIEW_5, "Ôn tập Hán tự FSRS", "Hoàn thành 5 lượt ôn thẻ hoặc luyện viết nét chữ Hán.", "Học tập", 5, 25, 0),
            new QuestSpec(QUEST_STUDY_VOCAB_5, "Học từ vựng mới", "Ghi nhớ 5 từ vựng HSK mới trong ngày.", "HSK 3.0", 5, 20, 0),
            new QuestSpec(QUEST_FINAL_BOSS, "Chinh phục mê cung", "Đánh bại boss cuối 1 lần trong Thám hiểm cùng Holyy.", "Thám hiểm", 1, 20, 0),
            new QuestSpec(QUEST_WHEEL_10, "Thử vận may", "Quay Vòng quay May mắn 10 lần trong ngày.", "Mini Game", 10, 20, 0)
    );

    private static final Map<String, QuestSpec> SPEC_BY_CODE = QUEST_SPECS.stream()
            .collect(LinkedHashMap::new, (m, s) -> m.put(s.code(), s), Map::putAll);

    private static final List<MilestoneSpec> MILESTONE_SPECS = List.of(
            new MilestoneSpec("MILESTONE_1", "Rương Gỗ", 1, 10, 0, 0, 0),
            new MilestoneSpec("MILESTONE_3", "Rương Ngọc", 3, 0, 2, 0, 0),
            new MilestoneSpec("MILESTONE_5", "Rương Pha Lê", 5, 0, 0, 1, 0),
            new MilestoneSpec("MILESTONE_7", "Rương Vàng", 7, 0, 0, 0, 1)
    );

    private static final Map<String, MilestoneSpec> MILESTONE_BY_CODE = MILESTONE_SPECS.stream()
            .collect(LinkedHashMap::new, (m, s) -> m.put(s.code(), s), Map::putAll);

    private static final List<WeeklyDaySpec> WEEKLY_DAYS = List.of(
            new WeeklyDaySpec(1, 5, 0),
            new WeeklyDaySpec(2, 8, 0),
            new WeeklyDaySpec(3, 10, 0),
            new WeeklyDaySpec(4, 12, 0),
            new WeeklyDaySpec(5, 15, 0),
            new WeeklyDaySpec(6, 20, 0),
            new WeeklyDaySpec(7, 30, 0)
    );

    // Each ticket represents 0.1 percentage points.
    static LuckyWheelSliceDto wheelPrize(int ticket, boolean owned) {
        int cumulative = 0;
        for (LuckyWheelSliceDto slice : owned ? STANDARD_SLICES : WHEEL_SLICES) {
            cumulative += (int) Math.round(slice.weightPercent() * 10);
            if (ticket < cumulative) return slice;
        }
        throw new IllegalArgumentException("Invalid wheel ticket: " + ticket);
    }

    private static final List<LuckyWheelSliceDto> STANDARD_SLICES = List.of(
            new LuckyWheelSliceDto(0, "COIN_10", "10 Xu", "COIN", 10, 30),
            new LuckyWheelSliceDto(1, "BAIT_1", "1 Mồi", "BAIT", 1, 22),
            new LuckyWheelSliceDto(2, "COIN_20", "20 Xu", "COIN", 20, 16),
            new LuckyWheelSliceDto(3, "BAIT_2", "2 Mồi", "BAIT", 2, 11),
            new LuckyWheelSliceDto(4, "COIN_50", "50 Xu", "COIN", 50, 8),
            new LuckyWheelSliceDto(5, "LUCK_POTION_1", "Thuốc MM", "LUCK_POTION", 1, 5),
            new LuckyWheelSliceDto(6, "BAIT_3", "3 Mồi", "BAIT", 3, 5),
            new LuckyWheelSliceDto(7, "COIN_100", "100 Xu", "COIN", 100, 2.4),
            new LuckyWheelSliceDto(8, "COIN_300", "300 Xu", "COIN", 300, 0.5),
            new LuckyWheelSliceDto(9, "COIN_999", "999 Xu", "COIN", 999, 0.1)
    );

    // Transfer half a percentage point from the 10-coin slice until the theme is won.
    private static final List<LuckyWheelSliceDto> WHEEL_SLICES;
    static {
        var slices = new ArrayList<>(STANDARD_SLICES);
        slices.set(0, new LuckyWheelSliceDto(0, "COIN_10", "10 Xu", "COIN", 10, 29.5));
        slices.add(new LuckyWheelSliceDto(10, "CHALKBOARD", "Bảng phấn", "CHALKBOARD", 1, 0.5));
        WHEEL_SLICES = List.copyOf(slices);
    }

    @Transactional
    public EconomySummaryDto setChalkboard(String email, boolean active) {
        User user = lockUser(email);
        if (!user.isChalkboardOwned()) throw new IllegalArgumentException("Bạn chưa sở hữu Bảng phấn.");
        user.setChalkboardActive(active);
        return getSummary(email);
    }

    @Value("${app.minigames.archery-daily-coin-cap:100}")
    private int archeryDailyCoinCap;

    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final UserUnlockedLessonRepository unlockedLessonRepository;
    private final UserDailyQuestRepository dailyQuestRepository;
    private final UserDailyMilestoneRepository dailyMilestoneRepository;
    private final CoinTransactionRepository coinTransactionRepository;
    private final UserMailRepository mailRepository;
    private final Clock clock;
    private final LoginGift loginGift;

    @Transactional
    public EconomySummaryDto claimMail(String email, Long id) {
        User user = lockUser(email);
        UserMail mail = mailRepository.findByIdAndUserId(id, user.getId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy thư."));
        mail.claim(clock.instant());
        var items = mail.items();
        user.setFishingBait(user.getFishingBait() + items.fishingBait());
        user.setPremiumBait(user.getPremiumBait() + items.premiumBait());
        user.setLuckPotions(user.getLuckPotions() + items.luckPotions());
        user.setDungeonTickets(user.getDungeonTickets() + items.dungeonTickets());
        user.setSkinKeys(user.getSkinKeys() + items.skinKeys());
        adjustCoins(user, mail.getRewardCoins(), "MAIL_GIFT", mail.getTitle());
        return getSummary(email);
    }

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
                    ms.rewardTickets(),
                    ms.rewardSkinKeys(),
                    unlocked,
                    claimed,
                    unlocked && !claimed
            ));
        }

        WeeklyCheckinDto weeklyDto = buildWeeklyCheckinDto(user, today);
        LuckyWheelStateDto luckyWheelDto = new LuckyWheelStateDto(
                today.equals(user.getLastLuckyWheelDate()),
                LUCKY_WHEEL_EXTRA_SPIN_COST,
                user.isChalkboardOwned() ? STANDARD_SLICES : WHEEL_SLICES
        );
        int archeryDailyEarned = getTodayArcheryCoinsEarned(user.getId());

        List<Long> unlockedIds = unlockedLessonRepository.findByUserId(user.getId()).stream()
                .map(u -> u.getLesson().getId())
                .toList();

        List<CoinTransactionDto> recentTx = coinTransactionRepository.findTop12ByUserIdOrderByCreatedAtDesc(user.getId())
                .stream()
                .map(tx -> new CoinTransactionDto(tx.getId(), tx.getDelta(), tx.getReason(), tx.getNote(), tx.getCreatedAt()))
                .toList();

        Instant now = clock.instant();
        Instant activeBuffExpiry = (user.getLuckBuffExpiresAt() != null && user.getLuckBuffExpiresAt().isAfter(now))
                ? user.getLuckBuffExpiresAt()
                : null;
        long buffRemainingSeconds = computeRemainingSeconds(activeBuffExpiry);

        return new EconomySummaryDto(
                user.getCoins(),
                user.getFishingBait(),
                user.getPremiumBait(),
                user.getSkinKeys(),
                user.getLuckPotions(),
                user.isChalkboardOwned(),
                user.isChalkboardActive(),
                activeBuffExpiry,
                buffRemainingSeconds,
                FishCatalog.BAIT_PRICE,
                FREE_LESSON_LIMIT,
                LESSON_UNLOCK_COST,
                completedQuestCount,
                QUEST_SPECS.size(),
                unlockedIds,
                questDtos,
                milestoneDtos,
                weeklyDto,
                luckyWheelDto,
                archeryDailyEarned,
                archeryDailyCoinCap,
                mailRepository.findByUserIdOrderByIdDesc(user.getId()).stream()
                        .filter(m -> m.visibleAt(now))
                        .map(m -> new MailDto(m.getId(), m.getTitle(), m.getBody(), m.getSentDate(),
                                m.getRewardCoins(), m.items(), m.getExpiresAt(), m.getClaimedAt())).toList(),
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
        User user = lockUser(email);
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
        user.setDungeonTickets(user.getDungeonTickets() + spec.rewardTickets());
        user.setSkinKeys(user.getSkinKeys() + spec.rewardSkinKeys());
        String note = "Mở " + spec.titleVi() + " (Mốc " + spec.requiredQuests() + " nhiệm vụ)"
                + (spec.rewardBait() > 0 ? " (+" + spec.rewardBait() + " Mồi)" : "");
        if (spec.rewardTickets() > 0) note += " (+" + spec.rewardTickets() + " vé thám hiểm)";
        if (spec.rewardSkinKeys() > 0) note += " (+" + spec.rewardSkinKeys() + " chìa quay skin)";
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

        int current = streakBeforeToday(user, today);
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
    public LuckyWheelSpinResponse spinLuckyWheel(String email) {
        var batch = spin(email, 1);
        var chosen = batch.rewards().get(0);
        var summary = batch.summary();
        return new LuckyWheelSpinResponse(chosen.index(), chosen.code(), chosen.label(),
                chosen.rewardType(), chosen.amount(), batch.freeSpin(), batch.costPaid(),
                summary.coins(), summary.fishingBait(), summary.luckPotions(), summary);
    }

    @Transactional
    public LuckyWheelBatchResponse spinLuckyWheelTen(String email) {
        return spin(email, 10);
    }

    private LuckyWheelBatchResponse spin(String email, int count) {
        User user = lockUser(email);
        LocalDate today = todayVn();
        boolean freeSpin = !today.equals(user.getLastLuckyWheelDate());
        int cost = (count - (freeSpin ? 1 : 0)) * LUCKY_WHEEL_EXTRA_SPIN_COST;
        if (user.getCoins() < cost) {
            throw new IllegalArgumentException("Bạn cần " + cost + " Xu để quay " + count + " lượt.");
        }
        if (freeSpin) user.setLastLuckyWheelDate(today);
        if (cost > 0) {
            adjustCoins(user, -cost, "LUCKY_WHEEL_COST", "Vòng quay may mắn ×" + count + " (-" + cost + " Xu)");
        }
        List<LuckyWheelSliceDto> rewards = new ArrayList<>(count);
        for (int i = 0; i < count; i++) {
            var chosen = wheelPrize(ThreadLocalRandom.current().nextInt(1000), user.isChalkboardOwned());
            rewards.add(chosen);
            grantWheelPrize(user, chosen);
        }
        incrementQuestProgress(user, QUEST_WHEEL_10, count);
        return new LuckyWheelBatchResponse(rewards, freeSpin, cost, getSummary(email));
    }

    void grantWheelPrize(User user, LuckyWheelSliceDto chosen) {
        if ("COIN".equals(chosen.rewardType())) {
            adjustCoins(user, chosen.amount(), "LUCKY_WHEEL", "Vòng quay may mắn: +" + chosen.amount() + " Xu");
        } else if ("CHALKBOARD".equals(chosen.rewardType())) {
            user.setChalkboardOwned(true);
            adjustCoins(user, 0, "LUCKY_WHEEL", "Mở khóa chủ đề Bảng phấn");
        } else if ("LUCK_POTION".equals(chosen.rewardType())) {
            user.setLuckPotions(user.getLuckPotions() + chosen.amount());
            adjustCoins(user, 0, "LUCKY_WHEEL", "Vòng quay may mắn: +" + chosen.amount() + " Thuốc may mắn");
        } else {
            user.setFishingBait(user.getFishingBait() + chosen.amount());
            adjustCoins(user, 0, "LUCKY_WHEEL", "Vòng quay may mắn: +" + chosen.amount() + " Mồi câu");
        }

    }

    public int getTodayArcheryCoinsEarned(Long userId) {
        Instant startOfTodayVn = todayVn().atStartOfDay(StudyProgressService.VN_ZONE).toInstant();
        return coinTransactionRepository.sumDeltaByUserIdAndReasonSince(userId, "ARCHERY_HIT", startOfTodayVn);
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

    /** Chuỗi điểm danh hiện tại; về 0 nếu hôm qua không điểm danh (bỏ lỡ ngày). */
    private int streakBeforeToday(User user, LocalDate today) {
        LocalDate last = user.getLastWeeklyCheckinDate();
        if (last == null || last.isBefore(today.minusDays(1))) {
            return 0;
        }
        return user.getWeeklyCheckinDay();
    }

    private WeeklyCheckinDto buildWeeklyCheckinDto(User user, LocalDate today) {
        boolean checkedInToday = today.equals(user.getLastWeeklyCheckinDate());
        int rawDay = checkedInToday ? user.getWeeklyCheckinDay() : streakBeforeToday(user, today);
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
            UserDailyQuest current = byCode.get(spec.code());
            if (current == null) {
                UserDailyQuest q = new UserDailyQuest();
                q.setUser(user);
                q.setQuestDate(today);
                q.setQuestCode(spec.code());
                q.setTarget(spec.target());
                q.setRewardCoins(spec.rewardCoins());
                q.setProgress(QUEST_DAILY_LOGIN.equals(spec.code()) ? 1 : 0);
                q.setClaimed(false);
                dailyQuestRepository.save(q);
                if (QUEST_DAILY_LOGIN.equals(spec.code())) loginGift.deliver(user);
                createdAny = true;
            } else if (!current.isClaimed() && current.getRewardCoins() != spec.rewardCoins()) {
                current.setRewardCoins(spec.rewardCoins());
                dailyQuestRepository.save(current);
                createdAny = true;
            }
        }
        if (createdAny) {
            return dailyQuestRepository.findByUserIdAndQuestDateOrderByIdAsc(user.getId(), today);
        }
        return existing;
    }

    public static long computeRemainingSeconds(Instant expiresAt) {
        if (expiresAt == null) {
            return 0L;
        }
        Instant now = Instant.now();
        if (!expiresAt.isAfter(now)) {
            return 0L;
        }
        return Math.max(0L, Duration.between(now, expiresAt).getSeconds());
    }

    private LocalDate todayVn() {
        return clock.instant().atZone(StudyProgressService.VN_ZONE).toLocalDate();
    }

    public User lockUser(String email) {
        return userRepository.findLockedByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }

    public User findUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }
}
