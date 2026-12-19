package com.hanzimaster.social;

import com.hanzimaster.economy.FishCatalog.FishRarity;
import com.hanzimaster.social.SkinCatalog.SkinRarity;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.Instant;
import java.util.List;

public final class SocialDtos {

    private SocialDtos() {
    }

    public record SkinItemDto(
            String code,
            String nameVi,
            SkinRarity rarity,
            String rarityLabel,
            String borderColorHex,
            String rateLabel,
            String imageUrl,
            boolean owned,
            int quantity,
            boolean equipped
    ) {
    }

    public record SkinSpinResponse(
            SkinItemDto wonSkin,
            boolean isNew,
            int duplicateBonusCoins,
            int remainingKeys,
            int coins,
            int winnerReelIndex,
            List<SkinItemDto> reelItems
    ) {
    }

    public record EquipSkinRequest(
            String skinCode
    ) {
    }

    public record AquariumSlotDto(
            String slotType,
            int slotIndex,
            String fishCode,
            String nameVi,
            String emoji,
            FishRarity rarity,
            String rarityLabel,
            int lengthCm,
            boolean isItem,
            boolean shiny,
            Double posX,
            Double posY
    ) {
    }

    public record AquariumStateDto(
            String tier,
            String tierLabel,
            int maxLengthCm,
            int maxCreatures,
            int maxItems,
            String nextTier,
            Integer upgradeCost,
            List<AquariumSlotDto> slots
    ) {
    }

    public record PlaceAquariumRequest(
            @NotNull String slotType,
            int slotIndex,
            String fishCode,
            Boolean shiny,
            Double posX,
            Double posY
    ) {
    }

    public record MoveAquariumItemRequest(
            int slotIndex,
            double posX,
            double posY
    ) {
    }

    public record UnlockedCatchOptionDto(
            String code,
            String nameVi,
            String emoji,
            FishRarity rarity,
            String rarityLabel,
            boolean isItem,
            int minLengthCm,
            int maxLengthCm,
            boolean fitsCurrentTank,
            boolean shinyDiscovered,
            int quantity,
            int shinyQuantity
    ) {
    }

    public record PublicUserHeaderDto(
            Long id,
            String displayName,
            String email,
            int streakDays,
            int coins,
            int skinKeys,
            int premiumBait,
            String avatarUrl,
            String equippedSkinCode,
            String equippedSkinImageUrl,
            String equippedSkinRarity
    ) {
    }

    public record SocialProfileDto(
            PublicUserHeaderDto user,
            boolean isSelf,
            List<SkinItemDto> skins,
            AquariumStateDto aquarium,
            List<UnlockedCatchOptionDto> catchOptions
    ) {
    }

    public record FriendEntryDto(
            Long friendshipId,
            Long userId,
            String displayName,
            String email,
            int streakDays,
            String avatarUrl,
            String equippedSkinCode,
            String equippedSkinImageUrl,
            String equippedSkinRarity,
            String aquariumTier,
            Instant since
    ) {
    }

    public record FriendsOverviewDto(
            List<FriendEntryDto> friends,
            List<FriendEntryDto> incomingRequests,
            List<FriendEntryDto> outgoingRequests
    ) {
    }

    public record UserSearchResultDto(
            Long userId,
            String displayName,
            String email,
            String avatarUrl,
            String equippedSkinImageUrl,
            String equippedSkinRarity,
            String relationshipStatus, // NONE | FRIEND | PENDING_OUT | PENDING_IN
            Long friendshipId
    ) {
    }

    public record FriendRequestPayload(
            @NotNull Long targetUserId
    ) {
    }

    public record UpdateDisplayNameRequest(
            @NotBlank(message = "Tên hiển thị không được để trống")
            @Size(min = 2, max = 120, message = "Tên hiển thị phải từ 2 đến 120 ký tự")
            String displayName
    ) {
    }
}
