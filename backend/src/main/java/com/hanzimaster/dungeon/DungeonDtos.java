package com.hanzimaster.dungeon;

import com.hanzimaster.economy.EconomyDtos.FishingChallengeDto;
import jakarta.validation.constraints.NotBlank;

import java.time.Instant;
import java.util.List;

public final class DungeonDtos {

    private DungeonDtos() {
    }

    public record DungeonCellDto(
            int row,
            int col,
            String type, // HIDDEN | EMPTY | ROCK | SMALL_CHEST | MINIBOSS | FINAL_BOSS | FINAL_CHEST
            boolean revealed,
            boolean visited,
            boolean cleared,
            int bossHp,
            int bossMaxHp,
            int chestCoins
    ) {
    }

    public record DungeonPlayerDto(
            Long userId,
            String displayName,
            String avatarUrl,
            String equippedSkinImageUrl,
            String equippedSkinRarity,
            int row,
            int col,
            int hearts,
            int energy,
            int maxEnergy
    ) {
    }

    public record FinalChestRewardDto(
            int keysEarned,
            int coinsEarned,
            int premiumBaitEarned
    ) {
    }

    public record DungeonSessionDto(
            Long id,
            String roomCode,
            String mode,
            String hskLevel,
            String status,
            int rowsCount,
            int colsCount,
            int hearts,
            int maxHearts,
            DungeonPlayerDto host,
            DungeonPlayerDto guest,
            String finalBoss,
            String myRole, // HOST | GUEST
            List<List<DungeonCellDto>> grid,
            List<String> eventLog,
            FinalChestRewardDto myFinalReward,
            String lastEventMessage,
            int coinsEarnedThisAction,
            Instant updatedAt
    ) {
    }

    public record WaitingRoomSummaryDto(
            Long id,
            String roomCode,
            String hskLevel,
            String hostName,
            String hostSkinImageUrl,
            Instant createdAt
    ) {
    }

    public record TicketRequest(@jakarta.validation.constraints.Min(1) @jakarta.validation.constraints.Max(99) int quantity) {}
    public record TicketBalance(int tickets, int coins, int ticketPrice) {}

    public record DungeonLobbyDto(
            TicketBalance balance,
            int skinKeys,
            int premiumBait,
            List<DungeonSessionDto> recentSessions,
            List<WaitingRoomSummaryDto> incomingCoopRooms
    ) {
    }

    public record StartDungeonRequest(
            @NotBlank String mode, // SOLO | COOP
            @NotBlank String hskLevel, // HSK1 | HSK2 | HSK3 | HSK4
            Long invitedFriendId
    ) {
    }

    public record JoinDungeonRequest(
            Long sessionId,
            String roomCode
    ) {
    }

    public record MoveRequest(
            int row,
            int col
    ) {
    }

    public record BossChallengeRequest(
            int row,
            int col
    ) {
    }

    public record BossChallengeResponse(
            DungeonSessionDto session,
            FishingChallengeDto challenge,
            boolean isFinalBoss,
            int bossRow,
            int bossCol,
            int bossHp,
            int bossMaxHp
    ) {
    }

    public record ResolveBossRequest(
            @NotBlank String challengeId,
            boolean success
    ) {
    }
}
