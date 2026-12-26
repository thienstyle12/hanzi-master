package com.hanzimaster.social;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.economy.EconomyService;
import com.hanzimaster.economy.FishCatalog;
import com.hanzimaster.economy.FishCatalog.FishSpec;
import com.hanzimaster.economy.UserFishingInventory;
import com.hanzimaster.economy.UserFishingInventoryRepository;
import com.hanzimaster.economy.FishingCatchInventory;
import com.hanzimaster.economy.UserFishingCatch;
import com.hanzimaster.social.SkinCatalog.SkinRarity;
import com.hanzimaster.social.SkinCatalog.SkinSpec;
import com.hanzimaster.social.SocialDtos.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
public class ProfileAndSocialService {

    public record AquariumTierSpec(
            String tier,
            String labelVi,
            int maxLengthCm,
            int maxCreatures,
            int maxItems,
            String nextTier,
            Integer upgradeCost
    ) {
    }

    public static final int UNLIMITED_ITEMS = 999;

    private static final Map<String, AquariumTierSpec> TIER_SPECS = Map.of(
            "SMALL", new AquariumTierSpec("SMALL", "Size S · 1m", 100, 1, UNLIMITED_ITEMS, "MEDIUM", 5000),
            "MEDIUM", new AquariumTierSpec("MEDIUM", "Size M · 3m", 300, 2, UNLIMITED_ITEMS, "LARGE", 10000),
            "LARGE", new AquariumTierSpec("LARGE", "Size L · 5m", 500, 3, UNLIMITED_ITEMS, null, null)
    );

    private static final int REEL_TOTAL_ITEMS = 45;
    private static final int WINNER_REEL_INDEX = 36;

    private final EconomyService economyService;
    private final UserRepository userRepository;
    private final UserSkinRepository userSkinRepository;
    private final UserAquariumSlotRepository aquariumSlotRepository;
    private final UserFishingInventoryRepository fishingInventoryRepository;
    private final AquariumInventoryService aquariumInventoryService;
    private final FishingCatchInventory fishingCatchInventory;
    private final FriendshipRepository friendshipRepository;

    @Transactional(readOnly = true)
    public SocialProfileDto getOwnProfile(String email) {
        User user = economyService.findUser(email);
        return buildProfileDto(user, true);
    }

    @Transactional(readOnly = true)
    public SocialProfileDto getPublicProfile(String viewerEmail, Long targetUserId) {
        User viewer = economyService.findUser(viewerEmail);
        User target = userRepository.findById(targetUserId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng."));
        return buildProfileDto(target, viewer.getId().equals(target.getId()));
    }

    @Transactional
    public SocialProfileDto updateDisplayName(String email, String rawName) {
        User user = economyService.findUser(email);
        String trimmed = rawName == null ? "" : rawName.trim();
        if (trimmed.length() < 2 || trimmed.length() > 120) {
            throw new IllegalArgumentException("Tên hiển thị phải từ 2 đến 120 ký tự.");
        }
        user.setDisplayName(trimmed);
        user.setUpdatedAt(Instant.now());
        userRepository.save(user);
        return buildProfileDto(user, true);
    }

    @Transactional
    public SkinSpinResponse spinSkinRoulette(String email) {
        User user = economyService.lockUser(email);
        if (user.getSkinKeys() < 1) {
            throw new IllegalArgumentException(
                    "Bạn chưa có Chìa! Hãy đi Thám hiểm cùng Holyy và hạ Boss cuối để nhận chìa.");
        }

        user.setSkinKeys(user.getSkinKeys() - 1);
        SkinSpec won = SkinCatalog.rollRandomSkin();

        Optional<UserSkin> existingOpt = userSkinRepository.findByUserIdAndSkinCode(user.getId(), won.code());
        boolean isNew = existingOpt.isEmpty();
        int duplicateBonus = 0;

        if (isNew) {
            UserSkin created = new UserSkin();
            created.setUser(user);
            created.setSkinCode(won.code());
            created.setQuantity(1);
            created.setObtainedAt(Instant.now());
            userSkinRepository.save(created);
            economyService.adjustCoins(user, 50, "NEW_SKIN", "Skin mới: " + won.nameVi());
        } else {
            UserSkin existing = existingOpt.get();
            existing.setQuantity(existing.getQuantity() + 1);
            userSkinRepository.save(existing);
            duplicateBonus = won.rarity().getDuplicateBonusCoins();
            economyService.adjustCoins(
                    user,
                    duplicateBonus,
                    "SKIN_DUPLICATE",
                    "Trùng skin " + won.nameVi() + " (+" + duplicateBonus + " Xu)"
            );
        }

        user.setUpdatedAt(Instant.now());
        userRepository.save(user);

        List<SkinItemDto> reel = new ArrayList<>(REEL_TOTAL_ITEMS);
        for (int i = 0; i < REEL_TOTAL_ITEMS; i++) {
            SkinSpec item = (i == WINNER_REEL_INDEX) ? won : SkinCatalog.rollRandomSkin();
            reel.add(toSkinDto(item, item.code().equals(won.code()), item.code().equals(won.code()) ? 1 : 0, user.getEquippedSkinCode()));
        }

        SkinItemDto wonDto = toSkinDto(
                won,
                true,
                existingOpt.map(s -> s.getQuantity()).orElse(1),
                user.getEquippedSkinCode()
        );

        return new SkinSpinResponse(
                wonDto,
                isNew,
                duplicateBonus,
                user.getSkinKeys(),
                user.getCoins(),
                WINNER_REEL_INDEX,
                reel
        );
    }

    @Transactional
    public SocialProfileDto equipSkin(String email, String skinCode) {
        User user = economyService.findUser(email);
        if (skinCode == null || skinCode.isBlank()) {
            user.setEquippedSkinCode(null);
            user.setUpdatedAt(Instant.now());
            userRepository.save(user);
            return buildProfileDto(user, true);
        }

        String normalized = skinCode.trim();
        SkinSpec spec = SkinCatalog.findByCode(normalized)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy skin: " + normalized));

        userSkinRepository.findByUserIdAndSkinCode(user.getId(), spec.code())
                .orElseThrow(() -> new IllegalArgumentException("Bạn chưa sở hữu skin " + spec.nameVi() + "."));

        user.setEquippedSkinCode(spec.code());
        user.setUpdatedAt(Instant.now());
        userRepository.save(user);
        return buildProfileDto(user, true);
    }

    @Transactional
    public SocialProfileDto upgradeAquarium(String email) {
        User user = economyService.findUser(email);
        AquariumTierSpec current = resolveTierSpec(user.getAquariumTier());
        if (current.nextTier() == null || current.upgradeCost() == null) {
            throw new IllegalArgumentException("Bể cá của bạn đã đạt kích thước tối đa (Bể Lớn · 5m)!");
        }

        int cost = current.upgradeCost();
        if (user.getCoins() < cost) {
            throw new IllegalArgumentException(
                    "Cần " + cost + " Xu để nâng cấp lên " + resolveTierSpec(current.nextTier()).labelVi()
                            + " (hiện có " + user.getCoins() + " Xu).");
        }

        user.setAquariumTier(current.nextTier());
        economyService.adjustCoins(
                user,
                -cost,
                "AQUARIUM_UPGRADE",
                "Nâng cấp bể cá lên " + resolveTierSpec(current.nextTier()).labelVi()
        );
        return buildProfileDto(user, true);
    }

    @Transactional
    public SocialProfileDto placeInAquarium(String email, PlaceAquariumRequest request) {
        User user = economyService.findUser(email);
        aquariumInventoryService.removeUnownedSlots(user.getId());
        AquariumTierSpec tierSpec = resolveTierSpec(user.getAquariumTier());

        String slotType = request.slotType() == null ? "" : request.slotType().trim().toUpperCase(Locale.ROOT);
        if (!"CREATURE".equals(slotType) && !"ITEM".equals(slotType)) {
            throw new IllegalArgumentException("Loại ô bể cá phải là CREATURE hoặc ITEM.");
        }

        List<UserAquariumSlot> allSlots = aquariumSlotRepository.findByUserIdOrderBySlotTypeAscSlotIndexAsc(user.getId());
        int resolvedIndex = request.slotIndex();
        if ("CREATURE".equals(slotType)) {
            if (resolvedIndex < 0 || resolvedIndex >= tierSpec.maxCreatures()) {
                throw new IllegalArgumentException("Ô sinh vật không hợp lệ với kích thước bể hiện tại.");
            }
        } else if (resolvedIndex < 0) {
            int maxIdx = allSlots.stream()
                    .filter(s -> "ITEM".equals(s.getSlotType()))
                    .mapToInt(UserAquariumSlot::getSlotIndex)
                    .max()
                    .orElse(-1);
            resolvedIndex = maxIdx + 1;
        }

        Optional<UserAquariumSlot> existingSlot = aquariumSlotRepository
                .findByUserIdAndSlotTypeAndSlotIndex(user.getId(), slotType, resolvedIndex);

        if (request.fishCode() == null || request.fishCode().isBlank()) {
            existingSlot.ifPresent(aquariumSlotRepository::delete);
            return buildProfileDto(user, true);
        }

        String fishCode = request.fishCode().trim();
        FishSpec fishSpec = FishCatalog.findByCode(fishCode)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy loài: " + fishCode));

        boolean isItem = FishCatalog.isItem(fishSpec.code());
        if ("CREATURE".equals(slotType) && isItem) {
            throw new IllegalArgumentException("Đây là vật phẩm trang trí — hãy đặt vào ô Vật phẩm của bể cá.");
        }
        if ("ITEM".equals(slotType) && !isItem) {
            throw new IllegalArgumentException("Đây là sinh vật — hãy đặt vào ô Sinh vật của bể cá.");
        }

        boolean wantShiny = Boolean.TRUE.equals(request.shiny());
        UserFishingInventory inv = fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), fishSpec.code())
                .orElseThrow(() -> new IllegalArgumentException("Bạn không còn sở hữu " + fishSpec.nameVi() + "."));
        int ownedCount = wantShiny ? inv.getShinyQuantity() : inv.getQuantity();
        int targetIndex = resolvedIndex;
        long alreadyPlaced = allSlots.stream()
                .filter(s -> !(slotType.equals(s.getSlotType()) && s.getSlotIndex() == targetIndex)
                        && fishSpec.code().equals(s.getFishCode()) && s.isShiny() == wantShiny)
                .count();
        if (alreadyPlaced >= ownedCount) {
            throw new IllegalArgumentException("Bạn chỉ sở hữu " + ownedCount + " " + fishSpec.nameVi()
                    + (wantShiny ? " ✨ Shiny" : "") + "; không thể đặt thêm vào bể.");
        }

        Set<Long> occupiedCatches = new HashSet<>();
        for (UserAquariumSlot s : allSlots) {
            if (!(slotType.equals(s.getSlotType()) && s.getSlotIndex() == targetIndex) && s.getFishingCatchId() != null) {
                occupiedCatches.add(s.getFishingCatchId());
            }
        }
        UserFishingCatch chosenCatch = fishingCatchInventory.ensureCatches(inv).stream()
                .filter(c -> c.isShiny() == wantShiny && !occupiedCatches.contains(c.getId()))
                .filter(c -> isItem || c.getLengthCm() == null || c.getLengthCm() <= tierSpec.maxLengthCm())
                .sorted(Comparator.comparing(UserFishingCatch::getLengthCm, Comparator.nullsLast(Comparator.reverseOrder())))
                .findFirst()
                .orElseThrow(() -> new IllegalArgumentException("Không còn con phù hợp với kích thước bể hiện tại."));
        int chosenLengthCm = chosenCatch.getLengthCm() != null
                ? Math.min(chosenCatch.getLengthCm(), tierSpec.maxLengthCm())
                : resolveFittingLengthCm(fishSpec, inv, tierSpec.maxLengthCm(), isItem);

        final int finalSlotIndex = resolvedIndex;
        UserAquariumSlot slot = existingSlot.orElseGet(() -> {
            UserAquariumSlot created = new UserAquariumSlot();
            created.setUser(user);
            created.setSlotType(slotType);
            created.setSlotIndex(finalSlotIndex);
            return created;
        });
        slot.setFishCode(fishSpec.code());
        slot.setLengthCm(chosenLengthCm);
        slot.setShiny(wantShiny);
        slot.setFishingCatchId(chosenCatch.getId());
        if ("ITEM".equals(slotType)) {
            double defaultX = clampPercent(18.0 + ((finalSlotIndex * 17) % 68), 8.0, 92.0);
            double chosenX = request.posX() != null
                    ? clampPercent(request.posX(), 6.0, 94.0)
                    : (slot.getPosX() != null ? slot.getPosX() : defaultX);
            double chosenY = request.posY() != null
                    ? clampPercent(request.posY(), 14.0, 92.0)
                    : (slot.getPosY() != null ? slot.getPosY() : 82.0);
            slot.setPosX(chosenX);
            slot.setPosY(chosenY);
        }
        slot.setUpdatedAt(Instant.now());
        aquariumSlotRepository.save(slot);

        return buildProfileDto(user, true);
    }

    @Transactional
    public SocialProfileDto moveAquariumItem(String email, MoveAquariumItemRequest request) {
        User user = economyService.findUser(email);
        UserAquariumSlot slot = aquariumSlotRepository
                .findByUserIdAndSlotTypeAndSlotIndex(user.getId(), "ITEM", request.slotIndex())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy vật phẩm này trong bể cá."));
        slot.setPosX(clampPercent(request.posX(), 6.0, 94.0));
        slot.setPosY(clampPercent(request.posY(), 14.0, 92.0));
        slot.setUpdatedAt(Instant.now());
        aquariumSlotRepository.save(slot);
        return buildProfileDto(user, true);
    }

    private static double clampPercent(double val, double min, double max) {
        if (Double.isNaN(val) || Double.isInfinite(val)) return (min + max) / 2.0;
        return Math.max(min, Math.min(max, Math.round(val * 10.0) / 10.0));
    }

    @Transactional(readOnly = true)
    public FriendsOverviewDto getFriendsOverview(String email) {
        User me = economyService.findUser(email);
        List<Friendship> rows = friendshipRepository.findAllForUser(me.getId());
        List<FriendEntryDto> friends = new ArrayList<>();
        List<FriendEntryDto> incoming = new ArrayList<>();
        List<FriendEntryDto> outgoing = new ArrayList<>();

        for (Friendship f : rows) {
            boolean iAmRequester = f.getRequester().getId().equals(me.getId());
            User other = iAmRequester ? f.getAddressee() : f.getRequester();
            FriendEntryDto dto = toFriendEntryDto(f, other);
            if ("ACCEPTED".equals(f.getStatus())) {
                friends.add(dto);
            } else if (iAmRequester) {
                outgoing.add(dto);
            } else {
                incoming.add(dto);
            }
        }
        return new FriendsOverviewDto(friends, incoming, outgoing);
    }

    @Transactional(readOnly = true)
    public List<UserSearchResultDto> searchUsers(String email, String query) {
        User me = economyService.findUser(email);
        String q = query == null ? "" : query.trim();
        if (q.length() < 2) {
            return List.of();
        }
        List<User> matches = userRepository
                .findTop20ByDisplayNameContainingIgnoreCaseOrEmailContainingIgnoreCase(q, q);
        Map<Long, Friendship> relByOtherId = new HashMap<>();
        for (Friendship f : friendshipRepository.findAllForUser(me.getId())) {
            Long otherId = f.getRequester().getId().equals(me.getId())
                    ? f.getAddressee().getId()
                    : f.getRequester().getId();
            relByOtherId.put(otherId, f);
        }

        List<UserSearchResultDto> results = new ArrayList<>();
        for (User u : matches) {
            if (u.getId().equals(me.getId())) continue;
            Friendship f = relByOtherId.get(u.getId());
            String relStatus = "NONE";
            Long friendshipId = null;
            if (f != null) {
                friendshipId = f.getId();
                if ("ACCEPTED".equals(f.getStatus())) {
                    relStatus = "FRIEND";
                } else if (f.getRequester().getId().equals(me.getId())) {
                    relStatus = "PENDING_OUT";
                } else {
                    relStatus = "PENDING_IN";
                }
            }
            var skin = SkinCatalog.findByCode(u.getEquippedSkinCode()).orElse(null);
            results.add(new UserSearchResultDto(
                    u.getId(),
                    u.getDisplayName(),
                    u.getEmail(),
                    u.getAvatarUrl(),
                    skin != null ? skin.imageUrl() : null,
                    skin != null ? skin.rarity().name() : null,
                    relStatus,
                    friendshipId
            ));
        }
        return results;
    }

    @Transactional
    public FriendsOverviewDto sendFriendRequest(String email, Long targetUserId) {
        User me = economyService.findUser(email);
        if (me.getId().equals(targetUserId)) {
            throw new IllegalArgumentException("Bạn không thể gửi lời mời kết bạn cho chính mình.");
        }
        User target = userRepository.findById(targetUserId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người chơi này."));

        Optional<Friendship> existing = friendshipRepository.findBetweenUsers(me.getId(), target.getId());
        if (existing.isPresent()) {
            Friendship f = existing.get();
            if ("ACCEPTED".equals(f.getStatus())) {
                throw new IllegalArgumentException("Hai bạn đã là bạn bè rồi.");
            }
            if (f.getAddressee().getId().equals(me.getId())) {
                // Target already sent us a request -> auto-accept cleanly
                f.setStatus("ACCEPTED");
                f.setUpdatedAt(Instant.now());
                friendshipRepository.save(f);
                return getFriendsOverview(email);
            }
            throw new IllegalArgumentException("Bạn đã gửi lời mời kết bạn tới người này rồi.");
        }

        Friendship created = new Friendship();
        created.setRequester(me);
        created.setAddressee(target);
        created.setStatus("PENDING");
        created.setCreatedAt(Instant.now());
        created.setUpdatedAt(Instant.now());
        friendshipRepository.save(created);
        return getFriendsOverview(email);
    }

    @Transactional
    public FriendsOverviewDto acceptFriendRequest(String email, Long friendshipId) {
        User me = economyService.findUser(email);
        Friendship f = friendshipRepository.findById(friendshipId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy lời mời kết bạn."));
        if (!f.getAddressee().getId().equals(me.getId())) {
            throw new IllegalArgumentException("Bạn không có quyền chấp nhận lời mời này.");
        }
        f.setStatus("ACCEPTED");
        f.setUpdatedAt(Instant.now());
        friendshipRepository.save(f);
        return getFriendsOverview(email);
    }

    @Transactional
    public FriendsOverviewDto removeOrDeclineFriend(String email, Long friendshipId) {
        User me = economyService.findUser(email);
        Friendship f = friendshipRepository.findById(friendshipId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy quan hệ bạn bè."));
        if (!f.getRequester().getId().equals(me.getId()) && !f.getAddressee().getId().equals(me.getId())) {
            throw new IllegalArgumentException("Bạn không có quyền thao tác với lời mời này.");
        }
        friendshipRepository.delete(f);
        return getFriendsOverview(email);
    }

    public boolean areFriends(Long userId1, Long userId2) {
        return friendshipRepository.findBetweenUsers(userId1, userId2)
                .map(f -> "ACCEPTED".equals(f.getStatus()))
                .orElse(false);
    }

    private SocialProfileDto buildProfileDto(User user, boolean isSelf) {
        var equippedSkin = SkinCatalog.findByCode(user.getEquippedSkinCode()).orElse(null);
        PublicUserHeaderDto header = new PublicUserHeaderDto(
                user.getId(),
                user.getDisplayName(),
                isSelf ? user.getEmail() : "",
                user.getStreakDays(),
                user.getCoins(),
                user.getSkinKeys(),
                user.getPremiumBait(),
                user.getAvatarUrl(),
                equippedSkin != null ? equippedSkin.code() : null,
                equippedSkin != null ? equippedSkin.imageUrl() : null,
                equippedSkin != null ? equippedSkin.rarity().name() : null
        );

        List<SkinItemDto> skins = List.of();
        if (isSelf) {
            Map<String, Integer> qtyByCode = new HashMap<>();
            for (UserSkin us : userSkinRepository.findByUserId(user.getId())) {
                qtyByCode.put(us.getSkinCode(), us.getQuantity());
            }
            skins = SkinCatalog.all().stream()
                    .map(spec -> {
                        int qty = qtyByCode.getOrDefault(spec.code(), 0);
                        return toSkinDto(spec, qty > 0, qty, user.getEquippedSkinCode());
                    })
                    .toList();
        }

        AquariumTierSpec tierSpec = resolveTierSpec(user.getAquariumTier());
        List<UserFishingInventory> inventory = fishingInventoryRepository.findByUserIdOrderByFishCodeAsc(user.getId());
        List<AquariumSlotDto> slotDtos = new ArrayList<>();
        for (UserAquariumSlot slot : AquariumInventoryService.ownedSlots(
                aquariumSlotRepository.findByUserIdOrderBySlotTypeAscSlotIndexAsc(user.getId()), inventory)) {
            FishSpec fish = FishCatalog.findByCode(slot.getFishCode()).orElse(null);
            if (fish == null) continue;
            slotDtos.add(new AquariumSlotDto(
                    slot.getSlotType(),
                    slot.getSlotIndex(),
                    fish.code(),
                    fish.nameVi(),
                    fish.emoji(),
                    fish.rarity(),
                    fish.rarity().getLabelVi(),
                    slot.getLengthCm(),
                    FishCatalog.isItem(fish.code()),
                    slot.isShiny(),
                    slot.getPosX(),
                    slot.getPosY()
            ));
        }
        AquariumStateDto aquariumDto = new AquariumStateDto(
                tierSpec.tier(),
                tierSpec.labelVi(),
                tierSpec.maxLengthCm(),
                tierSpec.maxCreatures(),
                tierSpec.maxItems(),
                tierSpec.nextTier(),
                tierSpec.upgradeCost(),
                slotDtos
        );

        List<UnlockedCatchOptionDto> catchOptions = new ArrayList<>();
        if (isSelf) {
            for (UserFishingInventory inv : inventory) {
                if (inv.getQuantity() <= 0 && inv.getShinyQuantity() <= 0) continue;
                FishSpec spec = FishCatalog.findByCode(inv.getFishCode()).orElse(null);
                if (spec == null) continue;
                boolean isItem = FishCatalog.isItem(spec.code());
                int effectiveMin = inv.getMinLengthCm() > 0 ? inv.getMinLengthCm() : 30;
                int effectiveMax = inv.getMaxLengthCm() > 0 ? inv.getMaxLengthCm() : 30;
                boolean fits = isItem || effectiveMin <= tierSpec.maxLengthCm();
                catchOptions.add(new UnlockedCatchOptionDto(
                        spec.code(),
                        spec.nameVi(),
                        spec.emoji(),
                        spec.rarity(),
                        spec.rarity().getLabelVi(),
                        isItem,
                        effectiveMin,
                        effectiveMax,
                        fits,
                        inv.getShinyTotalCaught() > 0,
                        inv.getQuantity(),
                        inv.getShinyQuantity()
                ));
            }
        }

        return new SocialProfileDto(header, isSelf, skins, aquariumDto, catchOptions);
    }

    private static int resolveFittingLengthCm(FishSpec fishSpec, UserFishingInventory inv, int tankMaxLengthCm, boolean isItem) {
        if (isItem) {
            int raw = inv.getMaxLengthCm() > 0 ? inv.getMaxLengthCm() : 30;
            return Math.min(raw, tankMaxLengthCm);
        }
        int minLen = inv.getMinLengthCm();
        int maxLen = inv.getMaxLengthCm();
        if (maxLen <= 0) {
            return Math.min(45, tankMaxLengthCm);
        }
        if (maxLen <= tankMaxLengthCm) {
            return maxLen;
        }
        if (minLen > 0 && minLen <= tankMaxLengthCm) {
            return minLen;
        }
        String fishLenMeters = String.format(Locale.US, "%.2f", minLen / 100.0);
        String tankMeters = String.format(Locale.US, "%.0f", tankMaxLengthCm / 100.0);
        throw new IllegalArgumentException(
                fishSpec.nameVi() + " dài tối thiểu " + fishLenMeters + "m, vượt quá kích thước bể "
                        + tankMeters + "m hiện tại — hãy nâng cấp bể cá!");
    }

    private static AquariumTierSpec resolveTierSpec(String rawTier) {
        if (rawTier == null) return TIER_SPECS.get("SMALL");
        return TIER_SPECS.getOrDefault(rawTier.trim().toUpperCase(Locale.ROOT), TIER_SPECS.get("SMALL"));
    }

    private static SkinItemDto toSkinDto(SkinSpec spec, boolean owned, int quantity, String equippedCode) {
        String rateLabel = switch (spec.rarity()) {
            case D -> "50%";
            case C -> "30%";
            case B -> "15%";
            case A -> "4.5%";
            case S -> "0.5%";
        };
        return new SkinItemDto(
                spec.code(),
                spec.nameVi(),
                spec.rarity(),
                spec.rarity().getLabelVi(),
                spec.rarity().getBorderColorHex(),
                rateLabel,
                spec.imageUrl(),
                owned,
                quantity,
                spec.code().equals(equippedCode)
        );
    }

    private static FriendEntryDto toFriendEntryDto(Friendship f, User other) {
        var skin = SkinCatalog.findByCode(other.getEquippedSkinCode()).orElse(null);
        return new FriendEntryDto(
                f.getId(),
                other.getId(),
                other.getDisplayName(),
                other.getEmail(),
                other.getStreakDays(),
                other.getAvatarUrl(),
                skin != null ? skin.code() : null,
                skin != null ? skin.imageUrl() : null,
                skin != null ? skin.rarity().name() : null,
                other.getAquariumTier() != null ? other.getAquariumTier() : "SMALL",
                f.getUpdatedAt()
        );
    }
}
