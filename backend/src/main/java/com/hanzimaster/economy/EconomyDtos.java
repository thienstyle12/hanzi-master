package com.hanzimaster.economy;

import com.hanzimaster.economy.FishCatalog.FishRarity;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;

import java.time.Instant;
import java.util.List;

public final class EconomyDtos {

    private EconomyDtos() {
    }

    public record DailyQuestDto(
            String questCode,
            String titleVi,
            String descriptionVi,
            String categoryTag,
            int progress,
            int target,
            int rewardCoins,
            int rewardBait,
            boolean claimed,
            boolean claimable,
            boolean comingSoon
    ) {
    }

    public record DailyMilestoneDto(
            String code,
            String titleVi,
            int requiredQuests,
            int rewardCoins,
            int rewardBait,
            int rewardTickets,
            int rewardSkinKeys,
            boolean unlocked,
            boolean claimed,
            boolean claimable
    ) {
    }

    public record WeeklyCheckinDayDto(
            int day,
            int rewardCoins,
            int rewardBait,
            boolean claimed,
            boolean isToday
    ) {
    }

    public record WeeklyCheckinDto(
            int currentDay,
            boolean checkedInToday,
            List<WeeklyCheckinDayDto> days
    ) {
    }

    public record LuckyWheelSliceDto(
            int index,
            String code,
            String label,
            String rewardType,
            int amount,
            double weightPercent
    ) {
    }

    public record LuckyWheelStateDto(
            boolean spunToday,
            int extraSpinCost,
            List<LuckyWheelSliceDto> slices
    ) {
    }

    public record LuckyWheelBatchResponse(List<LuckyWheelSliceDto> rewards, boolean freeSpin,
                                          int costPaid, EconomySummaryDto summary) {}

    public record LuckyWheelSpinResponse(
            int sliceIndex,
            String code,
            String label,
            String rewardType,
            int amount,
            boolean freeSpin,
            int costPaid,
            int coins,
            int fishingBait,
            int luckPotions,
            EconomySummaryDto summary
    ) {
    }

    public record CoinTransactionDto(
            Long id,
            int delta,
            String reason,
            String note,
            Instant createdAt
    ) {
    }

    public record MailDto(Long id, String title, String body, java.time.LocalDate sentDate,
                          int rewardCoins, UserMail.Items items, Instant expiresAt, Instant claimedAt) {}

    public record EconomySummaryDto(
            int coins,
            int fishingBait,
            int premiumBait,
            int skinKeys,
            int luckPotions,
            boolean chalkboardOwned,
            boolean chalkboardActive,
            Instant luckBuffExpiresAt,
            long luckBuffRemainingSeconds,
            int baitPrice,
            int freeLessonLimit,
            int lessonUnlockCost,
            int completedQuestCount,
            int totalQuestCount,
            List<Long> unlockedLessonIds,
            List<DailyQuestDto> dailyQuests,
            List<DailyMilestoneDto> dailyMilestones,
            WeeklyCheckinDto weeklyCheckin,
            LuckyWheelStateDto luckyWheel,
            int archeryDailyEarned,
            int archeryDailyCap,
            List<MailDto> inbox,
            List<CoinTransactionDto> recentTransactions
    ) {
    }

    public record UnlockLessonResponse(
            Long lessonId,
            boolean unlocked,
            int costPaid,
            int remainingCoins
    ) {
    }

    public record FishInventoryItemDto(
            String code,
            String nameVi,
            String emoji,
            FishRarity rarity,
            String rarityLabel,
            String rateLabel,
            int sellPrice,
            String loreVi,
            String zoneCode,
            String zoneNameVi,
            int quantity,
            int totalCaught,
            boolean discovered,
            boolean isItem,
            int minLengthCm,
            int maxLengthCm,
            int shinyQuantity,
            int shinyTotalCaught,
            boolean shinyDiscovered,
            int shinySellPrice
    ) {
    }

    public record FishingStateDto(
            int coins,
            int fishingBait,
            int premiumBait,
            int luckPotions,
            Instant luckBuffExpiresAt,
            long luckBuffRemainingSeconds,
            int baitPrice,
            int premiumBaitPrice,
            FishCatalog.Rates standardRates,
            FishCatalog.Rates premiumRates,
            FishCatalog.Rates luckyStandardRates,
            FishCatalog.Rates luckyPremiumRates,
            List<FishInventoryItemDto> inventory,
            List<FishInventoryItemDto> catalog
    ) {
    }

    public record BuyBaitRequest(
            @Min(1) @Max(FishCatalog.MAX_BAIT_PURCHASE) int quantity,
            boolean premium
    ) {
    }

    public record BuyBaitResponse(
            int quantityBought,
            int totalCost,
            int coins,
            int fishingBait,
            int premiumBait
    ) {
    }

    public record FishingChallengeDto(
            String challengeId,
            String type,
            String hskScope,
            int timeLimitSeconds,
            String promptVi,
            String promptZh,
            String hintPinyin,
            List<String> options,
            String correctAnswer,
            List<String> reorderTokens,
            String targetChar,
            String radical,
            Integer strokeCount
    ) {
    }

    public record ResolveCatchRequest(
            @NotBlank String challengeId,
            boolean success,
            Boolean usePremiumBait
    ) {
    }

    public record FishingCatchResponse(
            boolean caught,
            int baitRemaining,
            int premiumBaitRemaining,
            int coins,
            FishInventoryItemDto fish,
            boolean newDiscovery,
            Integer caughtLengthCm,
            boolean shiny,
            Long catchId
    ) {
    }

    public record FishingCatchItemDto(Long id, Integer lengthCm, boolean shiny, Instant caughtAt) {
    }

    public record SellFishRequest(
            String fishCode,
            Integer quantity,
            Boolean sellAll,
            Boolean shiny,
            Long catchId,
            List<FishRarity> rarities,
            Boolean includeShiny
    ) {
    }

    public record UseLuckPotionResponse(
            int luckPotions,
            Instant luckBuffExpiresAt,
            long luckBuffRemainingSeconds
    ) {
    }

    public record SellFishResponse(
            int soldCount,
            int coinsEarned,
            int coins,
            List<FishInventoryItemDto> inventory
    ) {
    }

    public record ArcheryHitRequest(
            @Min(0) @Max(7) int tierIndex
    ) {
    }

    public record ArcheryHitResponse(
            int tierIndex,
            int coinsEarned,
            int coins,
            int dailyCoinsEarned,
            int dailyCoinCap
    ) {
    }
}
