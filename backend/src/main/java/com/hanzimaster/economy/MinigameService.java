package com.hanzimaster.economy;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.common.TooManyRequestsException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.economy.EconomyDtos.*;
import com.hanzimaster.economy.FishCatalog.FishSpec;
import com.hanzimaster.exercise.Exercise;
import com.hanzimaster.exercise.ExerciseRepository;
import com.hanzimaster.exercise.ExerciseType;
import com.hanzimaster.srs.StudyProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
public class MinigameService {

    private record ActiveChallenge(String id, Long userId, Instant createdAt, int timeLimitSeconds) {
    }

    private final Map<String, ActiveChallenge> activeChallenges = new ConcurrentHashMap<>();
    private final Map<Long, Instant> lastArcheryHitByUser = new ConcurrentHashMap<>();
    private final Map<String, Integer> archeryDailyCoins = new ConcurrentHashMap<>();

    @Value("${app.minigames.anti-cheat-enabled:true}")
    private boolean antiCheatEnabled;

    @Value("${app.minigames.archery-cooldown-ms:1200}")
    private long archeryCooldownMs;

    @Value("${app.minigames.archery-daily-coin-cap:400}")
    private int archeryDailyCoinCap;

    private final EconomyService economyService;
    private final UserRepository userRepository;
    private final UserFishingInventoryRepository fishingInventoryRepository;
    private final VocabularyRepository vocabularyRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final ExerciseRepository exerciseRepository;
    private final ObjectMapper objectMapper;

    @Transactional(readOnly = true)
    public FishingStateDto getFishingState(String email) {
        User user = economyService.findUser(email);
        List<UserFishingInventory> rows = fishingInventoryRepository.findByUserIdOrderByFishCodeAsc(user.getId());
        Map<String, UserFishingInventory> byCode = new HashMap<>();
        for (UserFishingInventory row : rows) {
            byCode.put(row.getFishCode(), row);
        }

        List<FishInventoryItemDto> inventory = new ArrayList<>();
        List<FishInventoryItemDto> catalog = new ArrayList<>();
        for (FishSpec spec : FishCatalog.all()) {
            UserFishingInventory inv = byCode.get(spec.code());
            int qty = inv != null ? inv.getQuantity() : 0;
            int totalCaught = inv != null ? inv.getTotalCaught() : 0;
            boolean discovered = totalCaught > 0;
            FishInventoryItemDto dto = new FishInventoryItemDto(
                    spec.code(),
                    spec.nameVi(),
                    spec.emoji(),
                    spec.rarity(),
                    spec.rarity().getLabelVi(),
                    spec.rarity().getRateLabel(),
                    spec.sellPrice(),
                    spec.loreVi(),
                    qty,
                    totalCaught,
                    discovered
            );
            catalog.add(dto);
            if (qty > 0) {
                inventory.add(dto);
            }
        }

        return new FishingStateDto(
                user.getCoins(),
                user.getFishingBait(),
                FishCatalog.BAIT_PRICE,
                inventory,
                catalog
        );
    }

    @Transactional
    public BuyBaitResponse buyBait(String email, int quantity) {
        if (quantity < 1 || quantity > 50) {
            throw new IllegalArgumentException("Số lượng mồi mua mỗi lần phải từ 1 đến 50.");
        }
        User user = economyService.findUser(email);
        int totalCost = quantity * FishCatalog.BAIT_PRICE;
        if (user.getCoins() < totalCost) {
            throw new IllegalArgumentException(
                    "Không đủ Xu để mua " + quantity + " mồi (cần " + totalCost + " Xu, hiện có " + user.getCoins() + " Xu).");
        }

        user.setFishingBait(user.getFishingBait() + quantity);
        economyService.adjustCoins(user, -totalCost, "BUY_BAIT", "Mua " + quantity + " mồi câu Holyy");

        return new BuyBaitResponse(quantity, totalCost, user.getCoins(), user.getFishingBait());
    }

    @Transactional(readOnly = true)
    public FishingChallengeDto generateFishingChallenge(String email, String hskLevelRaw) {
        User user = economyService.findUser(email);
        if (user.getFishingBait() < 1) {
            throw new IllegalArgumentException("Bạn đã hết mồi câu! Hãy vào Cửa hàng mua thêm mồi hoặc làm nhiệm vụ ngày.");
        }

        pruneExpiredChallenges();

        String normalizedLevel = normalizeHskLevel(hskLevelRaw);
        List<String> courseCodes = "HSK1".equals(normalizedLevel)
                ? List.of("HANYU_1A")
                : List.of("HANYU_1A", "HSK2_V3");

        List<Vocabulary> vocabs = vocabularyRepository.findByLessonCourseCodeIn(courseCodes);
        List<HanziCharacter> hanzis = hanziCharacterRepository.findByFirstLessonCourseCodeIn(courseCodes);
        List<Exercise> exercises = exerciseRepository.findByLessonCourseCodeInAndTypeIn(
                courseCodes, List.of(ExerciseType.CLOZE, ExerciseType.REORDER));

        // Fallback if test dataset uses custom course code
        if (vocabs.isEmpty()) {
            vocabs = vocabularyRepository.findAll();
        }
        if (hanzis.isEmpty()) {
            hanzis = hanziCharacterRepository.findAll();
        }
        if (exercises.isEmpty()) {
            exercises = exerciseRepository.findAll().stream()
                    .filter(e -> e.getType() == ExerciseType.CLOZE || e.getType() == ExerciseType.REORDER)
                    .toList();
        }

        List<String> availableTypes = new ArrayList<>();
        if (vocabs.size() >= 4) {
            availableTypes.add("TRANSLATE_ZH_VI");
            availableTypes.add("TRANSLATE_VI_ZH");
        }
        List<Exercise> clozePool = exercises.stream().filter(e -> e.getType() == ExerciseType.CLOZE).toList();
        List<Exercise> reorderPool = exercises.stream().filter(e -> e.getType() == ExerciseType.REORDER).toList();
        if (!clozePool.isEmpty()) {
            availableTypes.add("CLOZE");
        }
        if (!reorderPool.isEmpty()) {
            availableTypes.add("REORDER");
        }
        if (!hanzis.isEmpty()) {
            availableTypes.add("BLIND_WRITE");
        }
        if (availableTypes.isEmpty()) {
            throw new IllegalStateException("Chưa có dữ liệu bài học để tạo thử thách câu cá.");
        }

        String chosenType = availableTypes.get(ThreadLocalRandom.current().nextInt(availableTypes.size()));
        String challengeId = UUID.randomUUID().toString();

        FishingChallengeDto dto = switch (chosenType) {
            case "TRANSLATE_ZH_VI" -> buildTranslateZhVi(challengeId, normalizedLevel, vocabs);
            case "TRANSLATE_VI_ZH" -> buildTranslateViZh(challengeId, normalizedLevel, vocabs);
            case "CLOZE" -> buildClozeChallenge(challengeId, normalizedLevel, clozePool);
            case "REORDER" -> buildReorderChallenge(challengeId, normalizedLevel, reorderPool);
            default -> buildBlindWriteChallenge(challengeId, normalizedLevel, hanzis, vocabs);
        };
        if (dto == null && vocabs.size() >= 4) {
            dto = buildTranslateZhVi(challengeId, normalizedLevel, vocabs);
        }
        if (dto == null) {
            dto = buildBlindWriteChallenge(challengeId, normalizedLevel, hanzis, vocabs);
        }
        activeChallenges.put(challengeId, new ActiveChallenge(challengeId, user.getId(), Instant.now(), dto.timeLimitSeconds()));
        return dto;
    }

    @Transactional
    public FishingCatchResponse resolveCatch(String email, String challengeId, boolean success) {
        User user = economyService.findUser(email);
        ActiveChallenge active = activeChallenges.remove(challengeId);
        if (active == null || !active.userId().equals(user.getId())) {
            throw new IllegalArgumentException("Phiên thử thách câu cá không hợp lệ hoặc đã hết hạn.");
        }

        if (!success) {
            // Never deduct bait when canceled, timed out, or answered wrong
            return new FishingCatchResponse(false, user.getFishingBait(), user.getCoins(), null, false);
        }

        int maxAllowedSeconds = active.timeLimitSeconds() + 12;
        if (antiCheatEnabled && Duration.between(active.createdAt(), Instant.now()).toSeconds() > maxAllowedSeconds) {
            throw new IllegalArgumentException(
                    "Thử thách câu cá đã quá thời gian hợp lệ (tối đa " + active.timeLimitSeconds() + " giây).");
        }

        if (user.getFishingBait() < 1) {
            throw new IllegalArgumentException("Bạn đã hết mồi câu!");
        }

        user.setFishingBait(user.getFishingBait() - 1);
        user.setUpdatedAt(Instant.now());
        userRepository.save(user);

        FishSpec caught = FishCatalog.rollRandomFish();
        Instant now = Instant.now();
        UserFishingInventory inv = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), caught.code())
                .orElseGet(() -> {
                    UserFishingInventory created = new UserFishingInventory();
                    created.setUser(user);
                    created.setFishCode(caught.code());
                    created.setQuantity(0);
                    created.setTotalCaught(0);
                    created.setFirstCaughtAt(now);
                    return created;
                });

        boolean isNewDiscovery = inv.getTotalCaught() == 0;
        inv.setQuantity(inv.getQuantity() + 1);
        inv.setTotalCaught(inv.getTotalCaught() + 1);
        inv.setLastCaughtAt(now);
        fishingInventoryRepository.save(inv);

        economyService.incrementQuestProgress(user, EconomyService.QUEST_FISHING_CATCH_3, 1);

        FishInventoryItemDto fishDto = new FishInventoryItemDto(
                caught.code(),
                caught.nameVi(),
                caught.emoji(),
                caught.rarity(),
                caught.rarity().getLabelVi(),
                caught.rarity().getRateLabel(),
                caught.sellPrice(),
                caught.loreVi(),
                inv.getQuantity(),
                inv.getTotalCaught(),
                true
        );

        return new FishingCatchResponse(true, user.getFishingBait(), user.getCoins(), fishDto, isNewDiscovery);
    }

    @Transactional
    public SellFishResponse sellFish(String email, SellFishRequest request) {
        User user = economyService.findUser(email);
        List<UserFishingInventory> rows = fishingInventoryRepository.findByUserIdOrderByFishCodeAsc(user.getId());

        int totalSold = 0;
        int totalEarned = 0;

        if (Boolean.TRUE.equals(request.sellAll())) {
            for (UserFishingInventory row : rows) {
                if (row.getQuantity() <= 0) continue;
                FishSpec spec = FishCatalog.findByCode(row.getFishCode()).orElse(null);
                if (spec == null) continue;
                totalSold += row.getQuantity();
                totalEarned += row.getQuantity() * spec.sellPrice();
                row.setQuantity(0);
                fishingInventoryRepository.save(row);
            }
            if (totalSold == 0) {
                throw new IllegalArgumentException("Giỏ cá của bạn đang trống, chưa có cá để bán.");
            }
            economyService.adjustCoins(user, totalEarned, "SELL_FISH", "Bán toàn bộ " + totalSold + " chiến lợi phẩm câu cá");
        } else {
            String code = request.fishCode();
            if (code == null || code.isBlank()) {
                throw new IllegalArgumentException("Vui lòng chọn loài cá cần bán.");
            }
            FishSpec spec = FishCatalog.findByCode(code.trim())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy loài cá: " + code));
            UserFishingInventory row = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), spec.code())
                    .orElseThrow(() -> new IllegalArgumentException("Bạn không có " + spec.nameVi() + " trong giỏ."));
            int qtyToSell = request.quantity() != null ? request.quantity() : 1;
            if (qtyToSell < 1 || qtyToSell > row.getQuantity()) {
                throw new IllegalArgumentException("Số lượng bán không hợp lệ (đang có " + row.getQuantity() + ").");
            }
            row.setQuantity(row.getQuantity() - qtyToSell);
            fishingInventoryRepository.save(row);
            totalSold = qtyToSell;
            totalEarned = qtyToSell * spec.sellPrice();
            economyService.adjustCoins(user, totalEarned, "SELL_FISH", "Bán " + qtyToSell + "x " + spec.nameVi());
        }

        FishingStateDto state = getFishingState(email);
        return new SellFishResponse(totalSold, totalEarned, state.coins(), state.inventory());
    }

    @Transactional
    public ArcheryHitResponse recordArcheryHit(String email, int tierIndex) {
        if (tierIndex < 0 || tierIndex > 7) {
            throw new IllegalArgumentException("Cấp độ số đếm phải nằm trong khoảng 0 đến 7.");
        }
        User user = economyService.findUser(email);
        int coinsEarned = 3 + tierIndex; // 3 Xu at 0-100 up to 10 Xu at 100M-1B

        if (antiCheatEnabled) {
            Instant now = Instant.now();
            Instant prev = lastArcheryHitByUser.get(user.getId());
            if (prev != null && Duration.between(prev, now).toMillis() < archeryCooldownMs) {
                throw new TooManyRequestsException("Nhịp bắn quá nhanh, hãy ngắm chuẩn trước khi bắn tiếp!");
            }
            String dayKey = user.getId() + ":" + LocalDate.now(StudyProgressService.VN_ZONE);
            int earnedToday = archeryDailyCoins.getOrDefault(dayKey, 0);
            if (earnedToday >= archeryDailyCoinCap) {
                throw new IllegalArgumentException(
                        "Bạn đã đạt giới hạn thưởng Xu Bắn Cung hôm nay (" + archeryDailyCoinCap + " Xu/ngày). Hãy quay lại vào ngày mai hoặc chơi Câu Cá!");
            }
            lastArcheryHitByUser.put(user.getId(), now);
            archeryDailyCoins.put(dayKey, earnedToday + coinsEarned);
            if (archeryDailyCoins.size() > 5000) {
                archeryDailyCoins.clear();
            }
        }

        economyService.adjustCoins(user, coinsEarned, "ARCHERY_HIT", "Bắn trúng bia số đếm bậc " + (tierIndex + 1));
        economyService.incrementQuestProgress(user, EconomyService.QUEST_ARCHERY_HIT_10, 1);

        return new ArcheryHitResponse(tierIndex, coinsEarned, user.getCoins());
    }

    private FishingChallengeDto buildTranslateZhVi(String challengeId, String hskScope, List<Vocabulary> vocabs) {
        List<Vocabulary> shuffled = new ArrayList<>(vocabs);
        Collections.shuffle(shuffled);
        Vocabulary target = shuffled.get(0);

        List<String> options = new ArrayList<>();
        options.add(target.getMeaningVi());
        Set<String> seen = new HashSet<>();
        seen.add(target.getMeaningVi());
        for (int i = 1; i < shuffled.size() && options.size() < 4; i++) {
            String m = shuffled.get(i).getMeaningVi();
            if (m != null && !m.isBlank() && seen.add(m)) {
                options.add(m);
            }
        }
        Collections.shuffle(options);

        return new FishingChallengeDto(
                challengeId,
                "TRANSLATE_ZH_VI",
                hskScope,
                10,
                "Nhanh tay chọn đúng nghĩa tiếng Việt của từ sau để giật cá:",
                target.getSimplified(),
                target.getPinyin(),
                options,
                target.getMeaningVi(),
                null,
                null,
                null,
                null
        );
    }

    private FishingChallengeDto buildTranslateViZh(String challengeId, String hskScope, List<Vocabulary> vocabs) {
        List<Vocabulary> shuffled = new ArrayList<>(vocabs);
        Collections.shuffle(shuffled);
        Vocabulary target = shuffled.get(0);

        List<String> options = new ArrayList<>();
        options.add(target.getSimplified());
        Set<String> seen = new HashSet<>();
        seen.add(target.getSimplified());
        for (int i = 1; i < shuffled.size() && options.size() < 4; i++) {
            String zh = shuffled.get(i).getSimplified();
            if (zh != null && !zh.isBlank() && seen.add(zh)) {
                options.add(zh);
            }
        }
        Collections.shuffle(options);

        return new FishingChallengeDto(
                challengeId,
                "TRANSLATE_VI_ZH",
                hskScope,
                10,
                "Từ tiếng Trung nào có nghĩa là: “" + target.getMeaningVi() + "”?",
                null,
                target.getPinyin(),
                options,
                target.getSimplified(),
                null,
                null,
                null,
                null
        );
    }

    private FishingChallengeDto buildClozeChallenge(String challengeId, String hskScope, List<Exercise> clozePool) {
        Exercise ex = clozePool.get(ThreadLocalRandom.current().nextInt(clozePool.size()));
        try {
            JsonNode prompt = objectMapper.valueToTree(ex.getPrompt());
            JsonNode answers = objectMapper.valueToTree(ex.getAcceptedAnswers());
            String template = prompt.path("sentenceTemplate").asText("");
            String meaningVi = prompt.path("meaningVi").asText("");
            List<String> options = new ArrayList<>();
            for (JsonNode opt : prompt.path("options")) {
                options.add(opt.asText());
            }
            String correct = answers.isArray() && !answers.isEmpty() ? answers.get(0).asText("") : "";
            if (template.isBlank() || options.size() < 2 || correct.isBlank()) {
                return null;
            }
            Collections.shuffle(options);
            return new FishingChallengeDto(
                    challengeId,
                    "CLOZE",
                    hskScope,
                    15,
                    meaningVi.isBlank() ? "Chọn từ đúng điền vào chỗ trống:" : "Điền vào chỗ trống (" + meaningVi + "):",
                    template,
                    prompt.path("pinyin").asText(null),
                    options,
                    correct,
                    null,
                    null,
                    null,
                    null
            );
        } catch (Exception exIgnore) {
            return null;
        }
    }

    private FishingChallengeDto buildReorderChallenge(String challengeId, String hskScope, List<Exercise> reorderPool) {
        Exercise ex = reorderPool.get(ThreadLocalRandom.current().nextInt(reorderPool.size()));
        try {
            JsonNode prompt = objectMapper.valueToTree(ex.getPrompt());
            JsonNode answers = objectMapper.valueToTree(ex.getAcceptedAnswers());
            String instructionVi = prompt.path("instructionVi").asText("Sắp xếp các mảnh sau thành câu hoàn chỉnh:");
            List<String> tokens = new ArrayList<>();
            for (JsonNode tok : prompt.path("tokens")) {
                tokens.add(tok.asText());
            }
            String correct = answers.isArray() && !answers.isEmpty() ? answers.get(0).asText("") : "";
            if (tokens.size() < 2 || correct.isBlank()) {
                return null;
            }
            List<String> shuffled = new ArrayList<>(tokens);
            Collections.shuffle(shuffled);
            int timeLimit = tokens.size() >= 6 ? 25 : 20;
            return new FishingChallengeDto(
                    challengeId,
                    "REORDER",
                    hskScope,
                    timeLimit,
                    instructionVi,
                    null,
                    prompt.path("pinyin").asText(null),
                    null,
                    correct,
                    shuffled,
                    null,
                    null,
                    null
            );
        } catch (Exception exIgnore) {
            return null;
        }
    }

    private FishingChallengeDto buildBlindWriteChallenge(
            String challengeId,
            String hskScope,
            List<HanziCharacter> hanzis,
            List<Vocabulary> vocabs
    ) {
        List<Vocabulary> multiCharVocabs = vocabs.stream()
                .filter(v -> v.getSimplified() != null
                        && v.getSimplified().matches("^[\\u4E00-\\u9FFF]{2,3}$")
                        && v.getMeaningVi() != null && !v.getMeaningVi().isBlank()
                        && v.getPinyin() != null && !v.getPinyin().isBlank())
                .toList();

        boolean pickMultiChar = !multiCharVocabs.isEmpty()
                && (hanzis.isEmpty() || ThreadLocalRandom.current().nextBoolean());
        if (pickMultiChar) {
            Vocabulary word = multiCharVocabs.get(ThreadLocalRandom.current().nextInt(multiCharVocabs.size()));
            int charCount = word.getSimplified().codePointCount(0, word.getSimplified().length());
            int timeLimit = charCount * 20;
            return new FishingChallengeDto(
                    challengeId,
                    "BLIND_WRITE",
                    hskScope,
                    timeLimit,
                    "Viết mù lần lượt " + charCount + " chữ Hán có nghĩa “" + word.getMeaningVi() + "” (" + word.getPinyin() + "):",
                    null,
                    word.getPinyin(),
                    null,
                    word.getSimplified(),
                    null,
                    word.getSimplified(),
                    null,
                    null
            );
        }

        List<HanziCharacter> preferred = hanzis.stream()
                .filter(h -> h.getStrokeCount() != null && h.getStrokeCount() >= 2 && h.getStrokeCount() <= 10)
                .toList();
        List<HanziCharacter> pool = preferred.isEmpty() ? hanzis : preferred;
        HanziCharacter target = pool.get(ThreadLocalRandom.current().nextInt(pool.size()));
        int charCount = Math.max(1, target.getCharValue().codePointCount(0, target.getCharValue().length()));
        int timeLimit = charCount * 20;

        return new FishingChallengeDto(
                challengeId,
                "BLIND_WRITE",
                hskScope,
                timeLimit,
                "Viết mù đúng chữ Hán có nghĩa “" + target.getMeaningVi() + "” (" + target.getPinyinDefault() + "):",
                null,
                target.getPinyinDefault(),
                null,
                target.getCharValue(),
                null,
                target.getCharValue(),
                target.getRadical(),
                target.getStrokeCount()
        );
    }

    private String normalizeHskLevel(String raw) {
        if (raw == null) return "HSK1";
        String upper = raw.trim().toUpperCase(Locale.ROOT);
        if ("HSK2".equals(upper) || "HSK3".equals(upper) || "HSK4".equals(upper)) {
            return upper;
        }
        return "HSK1";
    }

    private void pruneExpiredChallenges() {
        Instant cutoff = Instant.now().minus(Duration.ofMinutes(3));
        activeChallenges.entrySet().removeIf(e -> e.getValue().createdAt().isBefore(cutoff));
    }
}
