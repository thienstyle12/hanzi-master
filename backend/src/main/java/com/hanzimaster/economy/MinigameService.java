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
import com.hanzimaster.social.AquariumInventoryService;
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

    private record ActiveChallenge(String id, Long userId, String hskZone, Instant createdAt, int timeLimitSeconds) {
    }

    private final Map<String, ActiveChallenge> activeChallenges = new ConcurrentHashMap<>();
    private final Map<Long, Instant> lastArcheryHitByUser = new ConcurrentHashMap<>();

    @Value("${app.minigames.anti-cheat-enabled:true}")
    private boolean antiCheatEnabled;

    @Value("${app.minigames.archery-cooldown-ms:1200}")
    private long archeryCooldownMs;

    @Value("${app.minigames.archery-daily-coin-cap:100}")
    private int archeryDailyCoinCap;

    private final EconomyService economyService;
    private final UserRepository userRepository;
    private final UserFishingInventoryRepository fishingInventoryRepository;
    private final UserFishingCatchRepository fishingCatchRepository;
    private final FishingCatchInventory fishingCatchInventory;
    private final AquariumInventoryService aquariumInventoryService;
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
            int shinyQty = inv != null ? inv.getShinyQuantity() : 0;
            int shinyTotal = inv != null ? inv.getShinyTotalCaught() : 0;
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
                    spec.zoneCode(),
                    spec.zoneNameVi(),
                    qty,
                    totalCaught,
                    discovered,
                    FishCatalog.isItem(spec.code()),
                    inv != null ? inv.getMinLengthCm() : 0,
                    inv != null ? inv.getMaxLengthCm() : 0,
                    shinyQty,
                    shinyTotal,
                    shinyTotal > 0,
                    FishCatalog.shinySellPrice(spec)
            );
            catalog.add(dto);
            if (qty > 0 || shinyQty > 0) {
                inventory.add(dto);
            }
        }

        Instant now = Instant.now();
        Instant activeBuffExpiry = (user.getLuckBuffExpiresAt() != null && user.getLuckBuffExpiresAt().isAfter(now))
                ? user.getLuckBuffExpiresAt()
                : null;
        long buffRemainingSeconds = EconomyService.computeRemainingSeconds(activeBuffExpiry);

        return new FishingStateDto(
                user.getCoins(),
                user.getFishingBait(),
                user.getPremiumBait(),
                user.getLuckPotions(),
                activeBuffExpiry,
                buffRemainingSeconds,
                FishCatalog.BAIT_PRICE,
                FishCatalog.PREMIUM_BAIT_PRICE,
                FishCatalog.rates(false, false),
                FishCatalog.rates(true, false),
                FishCatalog.rates(false, true),
                FishCatalog.rates(true, true),
                inventory,
                catalog
        );
    }

    @Transactional
    public UseLuckPotionResponse useLuckPotion(String email) {
        User user = economyService.findUser(email);
        if (user.getLuckPotions() < 1) {
            throw new IllegalArgumentException("Bạn chưa có Lọ thuốc may mắn nào! Hãy quay Vòng quay may mắn để nhận.");
        }
        Instant now = Instant.now();
        Instant base = (user.getLuckBuffExpiresAt() != null && user.getLuckBuffExpiresAt().isAfter(now))
                ? user.getLuckBuffExpiresAt()
                : now;
        Instant nextExpiry = base.plus(Duration.ofMinutes(FishCatalog.LUCK_POTION_DURATION_MINUTES));
        user.setLuckPotions(user.getLuckPotions() - 1);
        user.setLuckBuffExpiresAt(nextExpiry);
        user.setUpdatedAt(now);
        userRepository.save(user);

        return new UseLuckPotionResponse(
                user.getLuckPotions(),
                nextExpiry,
                EconomyService.computeRemainingSeconds(nextExpiry)
        );
    }

    @Transactional
    public BuyBaitResponse buyBait(String email, int quantity, boolean premium) {
        if (quantity < 1 || quantity > FishCatalog.MAX_BAIT_PURCHASE) {
            throw new IllegalArgumentException("Số lượng mồi mua mỗi lần phải từ 1 đến " + FishCatalog.MAX_BAIT_PURCHASE + ".");
        }
        User user = economyService.findUser(email);
        int totalCost = quantity * (premium ? FishCatalog.PREMIUM_BAIT_PRICE : FishCatalog.BAIT_PRICE);
        if (user.getCoins() < totalCost) {
            throw new IllegalArgumentException(
                    "Không đủ Xu để mua " + quantity + " mồi (cần " + totalCost + " Xu, hiện có " + user.getCoins() + " Xu).");
        }

        if (premium) {
            user.setPremiumBait(user.getPremiumBait() + quantity);
        } else {
            user.setFishingBait(user.getFishingBait() + quantity);
        }
        economyService.adjustCoins(user, -totalCost, "BUY_BAIT", "Mua " + quantity + (premium ? " mồi câu xịn" : " mồi câu thường"));
        return new BuyBaitResponse(quantity, totalCost, user.getCoins(), user.getFishingBait(), user.getPremiumBait());
    }

    @Transactional(readOnly = true)
    public FishingChallengeDto generateFishingChallenge(String email, String hskLevelRaw) {
        User user = economyService.findUser(email);
        if (user.getFishingBait() < 1 && user.getPremiumBait() < 1) {
            throw new IllegalArgumentException("Bạn đã hết mồi câu! Hãy vào Cửa hàng mua thêm mồi hoặc làm nhiệm vụ ngày.");
        }

        pruneExpiredChallenges();
        FishingChallengeDto dto = buildScopedChallenge(hskLevelRaw, false, false);
        activeChallenges.put(dto.challengeId(), new ActiveChallenge(dto.challengeId(), user.getId(), dto.hskScope(), Instant.now(), dto.timeLimitSeconds()));
        return dto;
    }

    @Transactional(readOnly = true)
    public FishingChallengeDto buildChallengeForDungeon(String hskLevelRaw, boolean isFinalBoss) {
        return buildScopedChallenge(hskLevelRaw, !isFinalBoss, isFinalBoss);
    }

    private FishingChallengeDto buildScopedChallenge(String hskLevelRaw, boolean shortMiniboss, boolean hardFinalBoss) {
        String normalizedLevel = FishCatalog.normalizeZone(hskLevelRaw);
        List<String> courseCodes = switch (normalizedLevel) {
            case FishCatalog.ZONE_HSK4 -> List.of("HSK4_V3");
            case FishCatalog.ZONE_HSK3 -> List.of("HSK3_V3");
            case FishCatalog.ZONE_HSK2 -> List.of("HSK2_V3");
            default -> List.of("HANYU_1A");
        };

        List<Vocabulary> vocabs = vocabularyRepository.findByLessonCourseCodeIn(courseCodes);
        List<HanziCharacter> hanzis = hanziCharacterRepository.findByFirstLessonCourseCodeIn(courseCodes);
        List<Exercise> exercises = exerciseRepository.findByLessonCourseCodeInAndTypeIn(
                courseCodes, List.of(ExerciseType.CLOZE, ExerciseType.REORDER));

        if (vocabs.size() < 4 || ("HSK2".equals(normalizedLevel) && ThreadLocalRandom.current().nextInt(100) < 25)) {
            List<String> wider = List.of("HANYU_1A", "HSK2_V3");
            if (vocabs.size() < 4 || hanzis.isEmpty() || exercises.isEmpty()) {
                vocabs = vocabularyRepository.findByLessonCourseCodeIn(wider);
                hanzis = hanziCharacterRepository.findByFirstLessonCourseCodeIn(wider);
                exercises = exerciseRepository.findByLessonCourseCodeInAndTypeIn(wider, List.of(ExerciseType.CLOZE, ExerciseType.REORDER));
            }
        }
        if ("HSK3".equals(normalizedLevel) && (vocabs.size() < 4 || ThreadLocalRandom.current().nextInt(100) < 25)) {
            List<String> wider = List.of("HANYU_1A", "HSK2_V3", "HSK3_V3");
            if (vocabs.size() < 4 || hanzis.isEmpty() || exercises.isEmpty()) {
                vocabs = vocabularyRepository.findByLessonCourseCodeIn(wider);
                hanzis = hanziCharacterRepository.findByFirstLessonCourseCodeIn(wider);
                exercises = exerciseRepository.findByLessonCourseCodeInAndTypeIn(wider, List.of(ExerciseType.CLOZE, ExerciseType.REORDER));
            }
        }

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

        List<Exercise> clozePool = exercises.stream().filter(e -> e.getType() == ExerciseType.CLOZE).toList();
        List<Exercise> reorderPool = exercises.stream().filter(e -> e.getType() == ExerciseType.REORDER).toList();

        List<String> availableTypes = new ArrayList<>();
        if (shortMiniboss) {
            if (vocabs.size() >= 4) {
                availableTypes.add("TRANSLATE_ZH_VI");
                availableTypes.add("TRANSLATE_VI_ZH");
            }
            if (!clozePool.isEmpty()) {
                availableTypes.add("CLOZE");
            }
            if (!hanzis.isEmpty()) {
                availableTypes.add("BLIND_WRITE");
            }
        } else if (hardFinalBoss) {
            if (!reorderPool.isEmpty()) {
                availableTypes.add("REORDER");
                availableTypes.add("REORDER");
            }
            if (!clozePool.isEmpty()) {
                availableTypes.add("CLOZE");
            }
            boolean hasMultiChar = vocabs.stream()
                    .anyMatch(v -> v.getSimplified() != null
                            && v.getSimplified().matches("^[\\u4E00-\\u9FFF]{2,3}$")
                            && v.getMeaningVi() != null && !v.getMeaningVi().isBlank()
                            && v.getPinyin() != null && !v.getPinyin().isBlank());
            if (hasMultiChar || !hanzis.isEmpty()) {
                availableTypes.add("BLIND_WRITE");
            }
            if (availableTypes.isEmpty() && vocabs.size() >= 4) {
                availableTypes.add("TRANSLATE_VI_ZH");
                availableTypes.add("TRANSLATE_ZH_VI");
            }
        } else {
            if (vocabs.size() >= 4) {
                availableTypes.add("TRANSLATE_ZH_VI");
                availableTypes.add("TRANSLATE_VI_ZH");
            }
            if (!clozePool.isEmpty()) {
                availableTypes.add("CLOZE");
            }
            if (!reorderPool.isEmpty()) {
                availableTypes.add("REORDER");
            }
            if (!hanzis.isEmpty()) {
                availableTypes.add("BLIND_WRITE");
            }
        }

        if (availableTypes.isEmpty()) {
            throw new IllegalStateException("Chưa có dữ liệu bài học để tạo thử thách.");
        }

        String chosenType = availableTypes.get(ThreadLocalRandom.current().nextInt(availableTypes.size()));
        String challengeId = UUID.randomUUID().toString();

        FishingChallengeDto dto = switch (chosenType) {
            case "TRANSLATE_ZH_VI" -> buildTranslateZhVi(challengeId, normalizedLevel, vocabs);
            case "TRANSLATE_VI_ZH" -> buildTranslateViZh(challengeId, normalizedLevel, vocabs);
            case "CLOZE" -> buildClozeChallenge(challengeId, normalizedLevel, clozePool);
            case "REORDER" -> buildReorderChallenge(challengeId, normalizedLevel, reorderPool);
            default -> buildBlindWriteChallenge(challengeId, normalizedLevel,
                    hardFinalBoss ? hanzis : hanzis,
                    shortMiniboss ? List.of() : vocabs);
        };
        if (dto == null && vocabs.size() >= 4) {
            dto = buildTranslateZhVi(challengeId, normalizedLevel, vocabs);
        }
        if (dto == null) {
            dto = buildBlindWriteChallenge(challengeId, normalizedLevel, hanzis, shortMiniboss ? List.of() : vocabs);
        }
        return dto;
    }

    @Transactional
    public FishingCatchResponse consumeBaitOnMiss(String email, Boolean usePremiumBait) {
        User user = economyService.findUser(email);
        boolean premium = Boolean.TRUE.equals(usePremiumBait) && user.getPremiumBait() > 0;
        if (premium) {
            user.setPremiumBait(user.getPremiumBait() - 1);
            user.setUpdatedAt(Instant.now());
            userRepository.save(user);
        } else if (user.getFishingBait() > 0) {
            user.setFishingBait(user.getFishingBait() - 1);
            user.setUpdatedAt(Instant.now());
            userRepository.save(user);
        }
        return new FishingCatchResponse(false, user.getFishingBait(), user.getPremiumBait(), user.getCoins(), null, false, null, false, null);
    }

    @Transactional
    public FishingCatchResponse resolveCatch(String email, String challengeId, boolean success, Boolean usePremiumBait) {
        User user = economyService.lockUser(email);
        ActiveChallenge active = activeChallenges.remove(challengeId);
        if (active == null || !active.userId().equals(user.getId())) {
            throw new IllegalArgumentException("Phiên thử thách câu cá không hợp lệ hoặc đã hết hạn.");
        }

        boolean wantsPremium = Boolean.TRUE.equals(usePremiumBait);

        if (!success) {
            // Deduct 1 bait when failing, timing out, or canceling the challenge
            if (wantsPremium && user.getPremiumBait() > 0) {
                user.setPremiumBait(user.getPremiumBait() - 1);
                user.setUpdatedAt(Instant.now());
                userRepository.save(user);
            } else if (user.getFishingBait() > 0) {
                user.setFishingBait(user.getFishingBait() - 1);
                user.setUpdatedAt(Instant.now());
                userRepository.save(user);
            }
            return new FishingCatchResponse(false, user.getFishingBait(), user.getPremiumBait(), user.getCoins(), null, false, null, false, null);
        }

        int maxAllowedSeconds = active.timeLimitSeconds() + 12;
        if (antiCheatEnabled && Duration.between(active.createdAt(), Instant.now()).toSeconds() > maxAllowedSeconds) {
            throw new IllegalArgumentException(
                    "Thử thách câu cá đã quá thời gian hợp lệ (tối đa " + active.timeLimitSeconds() + " giây).");
        }

        if (wantsPremium) {
            if (user.getPremiumBait() < 1) {
                throw new IllegalArgumentException("Bạn đã hết Mồi câu xịn!");
            }
            user.setPremiumBait(user.getPremiumBait() - 1);
        } else {
            if (user.getFishingBait() < 1) {
                throw new IllegalArgumentException("Bạn đã hết mồi câu!");
            }
            user.setFishingBait(user.getFishingBait() - 1);
        }
        Instant now = Instant.now();
        user.setUpdatedAt(now);
        userRepository.save(user);

        boolean luckBuffActive = user.getLuckBuffExpiresAt() != null && user.getLuckBuffExpiresAt().isAfter(now);
        FishSpec caught = FishCatalog.rollRandomFish(active.hskZone(), wantsPremium, luckBuffActive);
        boolean isShiny = FishCatalog.rollShiny(caught);
        Integer caughtLengthCm = FishCatalog.rollLengthCm(caught);
        // Clear old placements before a newly caught copy can make them appear again.
        aquariumInventoryService.removeUnownedSlots(user.getId());
        UserFishingInventory inv = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), caught.code())
                .orElseGet(() -> {
                    UserFishingInventory created = new UserFishingInventory();
                    created.setUser(user);
                    created.setFishCode(caught.code());
                    created.setQuantity(0);
                    created.setTotalCaught(0);
                    created.setShinyQuantity(0);
                    created.setShinyTotalCaught(0);
                    created.setMinLengthCm(0);
                    created.setMaxLengthCm(0);
                    created.setFirstCaughtAt(now);
                    return created;
                });

        if (inv.getId() != null) fishingCatchInventory.ensureCatches(inv);

        boolean isNewDiscovery = inv.getTotalCaught() == 0;
        if (isNewDiscovery) {
            economyService.adjustCoins(user, 30, "FISH_DISCOVERY", "Lần đầu câu được " + caught.nameVi());
        }
        inv.setTotalCaught(inv.getTotalCaught() + 1);
        if (isShiny) {
            inv.setShinyQuantity(inv.getShinyQuantity() + 1);
            inv.setShinyTotalCaught(inv.getShinyTotalCaught() + 1);
        } else {
            inv.setQuantity(inv.getQuantity() + 1);
        }
        if (caughtLengthCm != null) {
            inv.setMinLengthCm(inv.getMinLengthCm() == 0 ? caughtLengthCm : Math.min(inv.getMinLengthCm(), caughtLengthCm));
            inv.setMaxLengthCm(Math.max(inv.getMaxLengthCm(), caughtLengthCm));
        }
        inv.setLastCaughtAt(now);
        fishingInventoryRepository.save(inv);
        UserFishingCatch catchRecord = new UserFishingCatch();
        catchRecord.setInventory(inv);
        catchRecord.setLengthCm(caughtLengthCm);
        catchRecord.setShiny(isShiny);
        catchRecord.setCaughtAt(now);
        fishingCatchRepository.save(catchRecord);

        economyService.incrementQuestProgress(user, EconomyService.QUEST_FISHING_CATCH_3, 1);

        int shinyPrice = FishCatalog.shinySellPrice(caught);
        FishInventoryItemDto fishDto = new FishInventoryItemDto(
                caught.code(),
                caught.nameVi(),
                caught.emoji(),
                caught.rarity(),
                caught.rarity().getLabelVi(),
                FishCatalog.rates(wantsPremium, luckBuffActive).label(caught.rarity()),
                isShiny ? shinyPrice : caught.sellPrice(),
                caught.loreVi(),
                caught.zoneCode(),
                caught.zoneNameVi(),
                inv.getQuantity(),
                inv.getTotalCaught(),
                true,
                FishCatalog.isItem(caught.code()),
                inv.getMinLengthCm(),
                inv.getMaxLengthCm(),
                inv.getShinyQuantity(),
                inv.getShinyTotalCaught(),
                inv.getShinyTotalCaught() > 0,
                shinyPrice
        );

        return new FishingCatchResponse(
                true,
                user.getFishingBait(),
                user.getPremiumBait(),
                user.getCoins(),
                fishDto,
                isNewDiscovery,
                caughtLengthCm,
                isShiny,
                catchRecord.getId()
        );
    }

    @Transactional
    public List<FishingCatchItemDto> getFishingCatches(String email, String fishCode) {
        User user = economyService.findUser(email);
        UserFishingInventory inventory = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), fishCode)
                .orElseThrow(() -> new IllegalArgumentException("Bạn không có sinh vật hoặc vật phẩm này trong giỏ."));
        return fishingCatchInventory.ensureCatches(inventory).stream()
                .map(c -> new FishingCatchItemDto(c.getId(), c.getLengthCm(), c.isShiny(), c.getCaughtAt()))
                .toList();
    }

    @Transactional
    public SellFishResponse sellFish(String email, SellFishRequest request) {
        User user = economyService.findUser(email);
        List<UserFishingInventory> rows = fishingInventoryRepository.findByUserIdOrderByFishCodeAsc(user.getId());

        int totalSold = 0;
        int totalEarned = 0;

        boolean filtered = request.rarities() != null;
        if (filtered && (request.rarities().isEmpty() || request.rarities().stream().anyMatch(java.util.Objects::isNull))) {
            throw new IllegalArgumentException("Hãy chọn ít nhất một độ hiếm.");
        }
        if (filtered || Boolean.TRUE.equals(request.sellAll())) {
            boolean includeShiny = !filtered || Boolean.TRUE.equals(request.includeShiny());
            for (UserFishingInventory row : rows) {
                if (row.getQuantity() <= 0 && row.getShinyQuantity() <= 0) continue;
                FishSpec spec = FishCatalog.findByCode(row.getFishCode()).orElse(null);
                if (spec == null || (filtered && !request.rarities().contains(spec.rarity()))) continue;
                int shinyQty = includeShiny ? row.getShinyQuantity() : 0;
                if (row.getQuantity() + shinyQty == 0) continue;
                List<UserFishingCatch> catches = fishingCatchInventory.ensureCatches(row);
                removeCatches(includeShiny ? catches : catches.stream().filter(c -> !c.isShiny()).toList());
                totalSold += row.getQuantity() + shinyQty;
                totalEarned += row.getQuantity() * spec.sellPrice() + shinyQty * FishCatalog.shinySellPrice(spec);
                row.setQuantity(0);
                if (includeShiny) row.setShinyQuantity(0);
                fishingCatchInventory.updateLengthRange(row,
                        includeShiny ? List.of() : catches.stream().filter(UserFishingCatch::isShiny).toList());
                fishingInventoryRepository.save(row);
            }
            if (totalSold == 0) {
                throw new IllegalArgumentException(filtered ? "Không có cá phù hợp để bán." : "Giỏ cá của bạn đang trống, chưa có cá để bán.");
            }
            economyService.adjustCoins(user, totalEarned, "SELL_FISH", (filtered ? "Bán nhanh " : "Bán toàn bộ ") + totalSold + " chiến lợi phẩm câu cá");
        } else {
            String code = request.fishCode();
            if (code == null || code.isBlank()) {
                throw new IllegalArgumentException("Vui lòng chọn loài cá cần bán.");
            }
            FishSpec spec = FishCatalog.findByCode(code.trim())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy loài cá: " + code));
            UserFishingInventory row = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), spec.code())
                    .orElseThrow(() -> new IllegalArgumentException("Bạn không có " + spec.nameVi() + " trong giỏ."));
            boolean sellShiny = Boolean.TRUE.equals(request.shiny());
            int available = sellShiny ? row.getShinyQuantity() : row.getQuantity();
            int qtyToSell = request.quantity() != null ? request.quantity() : 1;
            List<UserFishingCatch> catches = fishingCatchInventory.ensureCatches(row);
            List<UserFishingCatch> matching = catches.stream().filter(c -> c.isShiny() == sellShiny).toList();
            List<UserFishingCatch> selected;
            if (request.catchId() != null) {
                if (qtyToSell != 1) throw new IllegalArgumentException("Mỗi lần chọn chỉ bán một con.");
                selected = matching.stream().filter(c -> c.getId().equals(request.catchId())).toList();
                if (selected.isEmpty()) throw new IllegalArgumentException("Con đã chọn không còn trong giỏ.");
            } else {
                if (qtyToSell < available && available > 1) {
                    throw new IllegalArgumentException("Hãy chọn từng con muốn bán trong giỏ.");
                }
                selected = matching.stream().limit(Math.max(0, qtyToSell)).toList();
            }
            if (qtyToSell < 1 || qtyToSell > available) {
                throw new IllegalArgumentException("Số lượng bán không hợp lệ (đang có " + available + ").");
            }
            removeCatches(selected);
            fishingCatchInventory.updateLengthRange(row, catches.stream().filter(c -> !selected.contains(c)).toList());
            if (sellShiny) {
                row.setShinyQuantity(row.getShinyQuantity() - qtyToSell);
                totalEarned = qtyToSell * FishCatalog.shinySellPrice(spec);
                economyService.adjustCoins(user, totalEarned, "SELL_FISH", "Bán " + qtyToSell + "x ✨ Shiny " + spec.nameVi());
            } else {
                row.setQuantity(row.getQuantity() - qtyToSell);
                totalEarned = qtyToSell * spec.sellPrice();
                economyService.adjustCoins(user, totalEarned, "SELL_FISH", "Bán " + qtyToSell + "x " + spec.nameVi());
            }
            fishingInventoryRepository.save(row);
            totalSold = qtyToSell;
        }

        aquariumInventoryService.removeUnownedSlots(user.getId());
        FishingStateDto state = getFishingState(email);
        return new SellFishResponse(totalSold, totalEarned, state.coins(), state.inventory());
    }

    private void removeCatches(List<UserFishingCatch> catches) {
        aquariumInventoryService.removeSoldCatches(catches.stream().map(UserFishingCatch::getId).toList());
        fishingCatchRepository.deleteAll(catches);
    }

    @Transactional
    public ArcheryHitResponse recordArcheryHit(String email, int tierIndex) {
        if (tierIndex < 0 || tierIndex > 7) {
            throw new IllegalArgumentException("Cấp độ số đếm phải nằm trong khoảng 0 đến 7.");
        }
        User user = economyService.findUser(email);

        if (antiCheatEnabled) {
            Instant now = Instant.now();
            Instant prev = lastArcheryHitByUser.get(user.getId());
            if (prev != null && Duration.between(prev, now).toMillis() < archeryCooldownMs) {
                throw new TooManyRequestsException("Nhịp bắn quá nhanh, hãy ngắm chuẩn trước khi bắn tiếp!");
            }
            lastArcheryHitByUser.put(user.getId(), now);
        }

        int earnedToday = economyService.getTodayArcheryCoinsEarned(user.getId());
        int remainingCap = Math.max(0, archeryDailyCoinCap - earnedToday);
        int baseReward = 3 + tierIndex; // 3 Xu at 0-100 up to 10 Xu at 100M-1B
        int coinsEarned = Math.min(baseReward, remainingCap);

        if (coinsEarned > 0) {
            economyService.adjustCoins(user, coinsEarned, "ARCHERY_HIT", "Bắn trúng bia số đếm bậc " + (tierIndex + 1));
        }
        economyService.incrementQuestProgress(user, EconomyService.QUEST_ARCHERY_HIT_10, 1);

        return new ArcheryHitResponse(tierIndex, coinsEarned, user.getCoins(), earnedToday + coinsEarned, archeryDailyCoinCap);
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

    private void pruneExpiredChallenges() {
        Instant cutoff = Instant.now().minus(Duration.ofMinutes(3));
        activeChallenges.entrySet().removeIf(e -> e.getValue().createdAt().isBefore(cutoff));
    }
}
