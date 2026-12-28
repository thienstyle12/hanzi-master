package com.hanzimaster.dungeon;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.dungeon.DungeonDtos.*;
import com.hanzimaster.economy.EconomyDtos.FishingChallengeDto;
import com.hanzimaster.economy.EconomyService;
import com.hanzimaster.economy.FishCatalog;
import com.hanzimaster.economy.MinigameService;
import com.hanzimaster.social.ProfileAndSocialService;
import com.hanzimaster.social.SkinCatalog;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.*;
import java.util.concurrent.ThreadLocalRandom;

@Service
@RequiredArgsConstructor
public class DungeonService {
    public static final int TICKET_PRICE = 150;

    public static final int INITIAL_ENERGY = 300;
    public static final int MOVE_UNLIT_COST = 5;
    public static final int MINIBOSS_COST = 5;
    public static final int FINAL_BOSS_COST = 10;

    @Getter
    @Setter
    @NoArgsConstructor
    public static class CellState {
        private int row;
        private int col;
        private String type; // EMPTY | ROCK | SMALL_CHEST | MINIBOSS | FINAL_BOSS | FINAL_CHEST
        private boolean revealed;
        private boolean visited;
        private boolean cleared;
        private int bossHp;
        private int bossMaxHp;
        private int chestCoins;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    public static class ActiveBossChallengeState {
        private String challengeId;
        private Long userId;
        private int row;
        private int col;
        private boolean isFinalBoss;
        private FishingChallengeDto challenge;
        private Instant createdAt;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    public static class MapState {
        private String finalBoss;
        private List<List<CellState>> grid = new ArrayList<>();
        private Map<String, ActiveBossChallengeState> activeChallenges = new HashMap<>();
        private List<String> eventLog = new ArrayList<>();
        private Map<String, FinalChestRewardDto> finalRewards = new HashMap<>();
    }

    private final DungeonSessionRepository sessionRepository;
    private final EconomyService economyService;
    private final MinigameService minigameService;
    private final ProfileAndSocialService socialService;
    private final UserRepository userRepository;
    private final jakarta.persistence.EntityManager entityManager;
    private final ObjectMapper objectMapper;

    @Transactional
    public TicketBalance buyTickets(String email, int quantity) {
        if (quantity < 1 || quantity > 99) throw new IllegalArgumentException("Chọn từ 1 đến 99 vé.");
        User user = economyService.lockUser(email);
        int cost = quantity * TICKET_PRICE;
        if (user.getCoins() < cost) throw new IllegalArgumentException("Không đủ tiền mua vé.");
        user.setDungeonTickets(Math.addExact(user.getDungeonTickets(), quantity));
        economyService.adjustCoins(user, -cost, "DUNGEON_TICKET", "Mua " + quantity + " vé thám hiểm");
        return new TicketBalance(user.getDungeonTickets(), user.getCoins(), TICKET_PRICE);
    }

    @Transactional(readOnly = true)
    public DungeonLobbyDto getLobby(String email) {
        User me = economyService.findUser(email);
        List<DungeonSession> recent = sessionRepository.findForUser(me.getId()).stream()
                .limit(10)
                .toList();
        List<DungeonSessionDto> recentDtos = recent.stream()
                .map(s -> toSessionDto(s, me.getId(), null, 0))
                .toList();

        var friendsOverview = socialService.getFriendsOverview(email);
        List<Long> friendIds = new ArrayList<>();
        for (var f : friendsOverview.friends()) {
            friendIds.add(f.userId());
        }
        if (friendIds.isEmpty()) {
            friendIds = List.of(-1L);
        }

        List<WaitingRoomSummaryDto> waitingRooms = sessionRepository
                .findWaitingCoopRoomsForUser(me.getId(), friendIds)
                .stream()
                .filter(s -> !s.getHostUser().getId().equals(me.getId()))
                .filter(s -> s.getGuestUser() == null || s.getGuestUser().getId().equals(me.getId()))
                .map(s -> {
                    var skin = SkinCatalog.findByCode(s.getHostUser().getEquippedSkinCode()).orElse(null);
                    return new WaitingRoomSummaryDto(
                            s.getId(),
                            s.getRoomCode(),
                            s.getHskLevel(),
                            s.getHostUser().getDisplayName(),
                            skin != null ? skin.imageUrl() : null,
                            s.getCreatedAt()
                    );
                })
                .toList();

        return new DungeonLobbyDto(new TicketBalance(me.getDungeonTickets(), me.getCoins(), TICKET_PRICE), me.getSkinKeys(), me.getPremiumBait(), recentDtos, waitingRooms);
    }

    @Transactional
    public void dismissInvite(String email, Long sessionId) {
        Long userId = economyService.findUser(email).getId();
        DungeonSession room = sessionRepository.findLockedById(sessionId)
                .orElseThrow(() -> new ResourceNotFoundException("Phòng không tồn tại."));
        Long hostId = room.getHostUser().getId();
        if (!"WAITING".equals(room.getStatus()) || !"COOP".equals(room.getMode())
                || hostId.equals(userId) || !socialService.areFriends(hostId, userId)
                || (room.getGuestUser() != null && !room.getGuestUser().getId().equals(userId))) {
            throw new IllegalArgumentException("Lời mời không còn khả dụng.");
        }
        room.getHiddenInviteUsers().add(userId);
    }

    @Transactional
    public DungeonSessionDto startDungeon(String email, StartDungeonRequest request) {
        User host = economyService.lockUser(email);
        if (host.getDungeonTickets() < 1) throw new IllegalArgumentException("Bạn cần 1 vé thám hiểm.");
        String mode = request.mode() != null && "COOP".equalsIgnoreCase(request.mode().trim()) ? "COOP" : "SOLO";
        String hskLevel = FishCatalog.normalizeZone(request.hskLevel());
        boolean isCoop = "COOP".equals(mode);

        int rows = isCoop ? 16 : 12;
        int cols = isCoop ? 8 : 6;

        User invitedFriend = null;
        if (isCoop && request.invitedFriendId() != null) {
            if (!socialService.areFriends(host.getId(), request.invitedFriendId())) {
                throw new IllegalArgumentException("Bạn cần kết bạn trước khi mời người chơi này vào Co-op.");
            }
            invitedFriend = userRepository.findById(request.invitedFriendId())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người bạn được mời."));
        }

        // Waiting rooms do not charge either player until both can enter.
        if (!isCoop) host.setDungeonTickets(host.getDungeonTickets() - 1);
        MapState mapState = generateMap(rows, cols, isCoop);
        mapState.setFinalBoss(switch (hskLevel) {
            case "HSK2" -> "spider";
            case "HSK3" -> "shark";
            case "HSK4" -> "reaper";
            default -> List.of("tiger", "leopard", "lion").get(ThreadLocalRandom.current().nextInt(3));
        });
        String startMsg = host.getDisplayName() + " bắt đầu " + (isCoop ? "chế độ Co-op 8x16" : "thám hiểm 6x12")
                + " (" + hskLevel + ")!";
        appendLog(mapState, startMsg);

        DungeonSession session = new DungeonSession();
        session.setRoomCode(generateRoomCode());
        session.setMode(mode);
        session.setHskLevel(hskLevel);
        session.setStatus(isCoop ? "WAITING" : "IN_PROGRESS");
        session.setRowsCount(rows);
        session.setColsCount(cols);
        session.setHostUser(host);
        session.setGuestUser(invitedFriend);
        session.setHearts(3);
        session.setMaxHearts(3);
        int initialEnergy = isCoop ? 450 : INITIAL_ENERGY;
        session.setHostEnergy(initialEnergy);
        session.setGuestEnergy(initialEnergy);
        session.setMaxEnergy(initialEnergy);
        session.setHostRow(0);
        session.setHostCol(0);
        session.setGuestRow(0);
        session.setGuestCol(0);
        session.setStateJson(serializeState(mapState));
        session.setCreatedAt(Instant.now());
        session.setUpdatedAt(Instant.now());

        session = sessionRepository.save(session);
        return toSessionDto(session, host.getId(), startMsg, 0);
    }

    @Transactional
    public DungeonSessionDto joinCoopRoom(String email, JoinDungeonRequest request) {
        User guest = economyService.findUser(email);
        DungeonSession session;
        if (request.sessionId() != null) {
            session = sessionRepository.findLockedById(request.sessionId())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy phòng thám hiểm."));
        } else if (request.roomCode() != null && !request.roomCode().isBlank()) {
            session = sessionRepository.findByRoomCodeIgnoreCase(request.roomCode().trim())
                    .orElseThrow(() -> new ResourceNotFoundException("Mã phòng không tồn tại: " + request.roomCode()));
        } else {
            throw new IllegalArgumentException("Vui lòng nhập mã phòng hoặc chọn lời mời.");
        }

        if (!"COOP".equals(session.getMode())) {
            throw new IllegalArgumentException("Phòng này là chế độ 1 người.");
        }
        if (session.getHostUser().getId().equals(guest.getId())) {
            return toSessionDto(session, guest.getId(), null, 0);
        }
        if (!socialService.areFriends(session.getHostUser().getId(), guest.getId())) {
            throw new IllegalArgumentException("Hai bạn phải kết bạn với nhau trước khi vào chơi Co-op.");
        }
        if (session.getGuestUser() != null && !session.getGuestUser().getId().equals(guest.getId())) {
            throw new IllegalArgumentException("Phòng này đã có người chơi khác tham gia.");
        }
        if (!"WAITING".equals(session.getStatus()) && !"IN_PROGRESS".equals(session.getStatus())) {
            throw new IllegalArgumentException("Trận thám hiểm này đã kết thúc.");
        }

        if ("IN_PROGRESS".equals(session.getStatus())) return toSessionDto(session, guest.getId(), null, 0);

        // Re-read both balances under locks in ID order before committing either ticket.
        var players = List.of(session.getHostUser(), guest).stream()
                .sorted(java.util.Comparator.comparing(User::getId)).toList();
        entityManager.flush();
        for (User player : players) {
            entityManager.refresh(player, jakarta.persistence.LockModeType.PESSIMISTIC_WRITE);
            if (player.getDungeonTickets() < 1) {
                throw new IllegalArgumentException(player.getId().equals(guest.getId())
                        ? "Bạn cần 1 vé thám hiểm." : "Chủ phòng chưa có vé.");
            }
        }
        players.forEach(player -> player.setDungeonTickets(player.getDungeonTickets() - 1));
        session.setGuestUser(guest);
        session.setStatus("IN_PROGRESS");
        MapState state = deserializeState(session.getStateJson());
        String msg = guest.getDisplayName() + " đã vào phòng Co-op! Cùng tiến lên!";
        appendLog(state, msg);
        session.setStateJson(serializeState(state));
        session.setUpdatedAt(Instant.now());
        session = sessionRepository.save(session);

        return toSessionDto(session, guest.getId(), msg, 0);
    }

    @Transactional(readOnly = true)
    public DungeonSessionDto getSessionState(String email, Long sessionId) {
        User me = economyService.findUser(email);
        DungeonSession session = loadParticipantSession(sessionId, me.getId(), false);
        return toSessionDto(session, me.getId(), null, 0);
    }

    @Transactional
    public void abandonSession(String email, Long sessionId) {
        User me = economyService.findUser(email);
        DungeonSession session = loadParticipantSession(sessionId, me.getId(), true);
        if ("WAITING".equals(session.getStatus()) || "IN_PROGRESS".equals(session.getStatus())) {
            session.setStatus("ABANDONED");
            MapState state = deserializeState(session.getStateJson());
            appendLog(state, me.getDisplayName() + " đã rời khỏi chuyến thám hiểm.");
            session.setStateJson(serializeState(state));
            session.setUpdatedAt(Instant.now());
            sessionRepository.save(session);
        }
    }

    @Transactional
    public DungeonSessionDto move(String email, Long sessionId, MoveRequest request) {
        User me = economyService.findUser(email);
        DungeonSession session = loadParticipantSession(sessionId, me.getId(), true);
        ensurePlayable(session);

        int targetRow = request.row();
        int targetCol = request.col();
        if (targetRow < 0 || targetRow >= session.getRowsCount() || targetCol < 0 || targetCol >= session.getColsCount()) {
            throw new IllegalArgumentException("Tọa độ ô không hợp lệ.");
        }

        boolean isHost = session.getHostUser().getId().equals(me.getId());
        if ((isHost ? session.getHearts() : session.getGuestHearts()) <= 0) {
            throw new IllegalArgumentException("Bạn đã hết tim.");
        }
        int curRow = isHost ? session.getHostRow() : session.getGuestRow();
        int curCol = isHost ? session.getHostCol() : session.getGuestCol();

        MapState state = deserializeState(session.getStateJson());
        CellState target = state.getGrid().get(targetRow).get(targetCol);

        int manhattan = Math.abs(curRow - targetRow) + Math.abs(curCol - targetCol);
        boolean isAdjacent = manhattan == 1;
        boolean isSameCell = manhattan == 0;
        boolean canFastTravel = target.isRevealed()
                && ("EMPTY".equals(target.getType()) || target.isVisited() && isWalkableOrOpenable(target));

        if (!isAdjacent && !isSameCell && !canFastTravel) {
            throw new IllegalArgumentException("Bạn chỉ có thể bước sang ô kề cạnh hoặc dịch chuyển đến ô trống đã sáng.");
        }

        // If already known as ROCK, cannot move there
        if (target.isRevealed() && "ROCK".equals(target.getType())) {
            throw new IllegalArgumentException("Ô này là tảng đá chặn đường!");
        }

        // Check Final Boss guard BEFORE consuming energy if stepping onto FINAL_CHEST
        if ("FINAL_CHEST".equals(target.getType())) {
            CellState guardBoss = state.getGrid().get(session.getRowsCount() - 1).get(session.getColsCount() - 2);
            if (!guardBoss.isCleared()) {
                throw new IllegalArgumentException("Phải đánh bại Boss Cuối canh rương ở ô kế bên trước!");
            }
        }

        boolean wasVisitedBefore = target.isVisited();

        // Exploration cost: 5 mana when moving into an unvisited cell (except Final Chest after defeating Final Boss)
        if (!wasVisitedBefore && !isSameCell && !"FINAL_CHEST".equals(target.getType())) {
            consumeEnergy(session, isHost, MOVE_UNLIT_COST,
                    "cần " + MOVE_UNLIT_COST + " năng lượng để khám phá ô mới");
        }

        // Reveal target + its 4 orthogonal neighbors
        revealCellAndNeighbors(state, targetRow, targetCol);

        String eventMsg;
        int coinsEarned = 0;

        switch (target.getType()) {
            case "ROCK" -> {
                target.setVisited(true);
                eventMsg = me.getDisplayName() + " gặp tảng đá chắn đường tại (" + (targetRow + 1) + "," + (targetCol + 1) + ")!";
            }
            case "MINIBOSS", "FINAL_BOSS" -> {
                if (!target.isCleared()) {
                    String bossLabel = "FINAL_BOSS".equals(target.getType()) ? "Boss Cuối canh rương" : "Miniboss";
                    eventMsg = me.getDisplayName() + " chạm trán " + bossLabel + " (HP: " + target.getBossHp() + "/" + target.getBossMaxHp() + ")! Hãy bấm để khiêu chiến.";
                } else {
                    target.setVisited(true);
                    setPlayerPosition(session, isHost, targetRow, targetCol);
                    eventMsg = me.getDisplayName() + " đi qua chiến trường đã dọn sạch.";
                }
            }
            case "SMALL_CHEST" -> {
                target.setVisited(true);
                setPlayerPosition(session, isHost, targetRow, targetCol);
                if (!target.isCleared()) {
                    target.setCleared(true);
                    coinsEarned = target.getChestCoins();
                    economyService.adjustCoins(me, coinsEarned, "DUNGEON_CHEST", "Mở rương nhỏ Thám hiểm cùng Holyy");
                    eventMsg = me.getDisplayName() + " mở rương nhỏ nhận +" + coinsEarned + " Xu!";
                } else {
                    eventMsg = me.getDisplayName() + " đi qua rương nhỏ đã mở.";
                }
            }
            case "FINAL_CHEST" -> {
                CellState guardBoss = state.getGrid().get(session.getRowsCount() - 1).get(session.getColsCount() - 2);
                if (!guardBoss.isCleared()) {
                    throw new IllegalArgumentException("Phải đánh bại Boss Cuối canh rương ở ô kế bên trước!");
                }
                target.setVisited(true);
                target.setCleared(true);
                setPlayerPosition(session, isHost, targetRow, targetCol);
                coinsEarned = grantFinalChestRewards(session, state, me);
                eventMsg = "CHIẾN THẮNG! Mở Rương Kho Báu nhận +1 Chìa khóa Skin và +" + coinsEarned + " Xu!";
            }
            default -> {
                target.setVisited(true);
                setPlayerPosition(session, isHost, targetRow, targetCol);
                eventMsg = me.getDisplayName() + " tiến tới ô (" + (targetRow + 1) + "," + (targetCol + 1) + ").";
            }
        }

        appendLog(state, eventMsg);
        session.setStateJson(serializeState(state));
        session.setUpdatedAt(Instant.now());
        session = sessionRepository.save(session);

        return toSessionDto(session, me.getId(), eventMsg, coinsEarned);
    }

    @Transactional
    public BossChallengeResponse startBossChallenge(String email, Long sessionId, BossChallengeRequest request) {
        User me = economyService.findUser(email);
        DungeonSession session = loadParticipantSession(sessionId, me.getId(), true);
        ensurePlayable(session);

        int r = request.row();
        int c = request.col();
        if (r < 0 || r >= session.getRowsCount() || c < 0 || c >= session.getColsCount()) {
            throw new IllegalArgumentException("Tọa độ boss không hợp lệ.");
        }

        boolean isHost = session.getHostUser().getId().equals(me.getId());
        if ((isHost ? session.getHearts() : session.getGuestHearts()) <= 0) {
            throw new IllegalArgumentException("Bạn đã hết tim.");
        }
        int curRow = isHost ? session.getHostRow() : session.getGuestRow();
        int curCol = isHost ? session.getHostCol() : session.getGuestCol();
        if (Math.abs(curRow - r) + Math.abs(curCol - c) > 1) {
            throw new IllegalArgumentException("Hãy di chuyển đến sát bên cạnh Boss để tấn công!");
        }

        MapState state = deserializeState(session.getStateJson());
        CellState cell = state.getGrid().get(r).get(c);
        if (!cell.isRevealed() || (!"MINIBOSS".equals(cell.getType()) && !"FINAL_BOSS".equals(cell.getType()))) {
            throw new IllegalArgumentException("Ô này không có Boss đang hoạt động.");
        }
        if (cell.isCleared() || cell.getBossHp() <= 0) {
            throw new IllegalArgumentException("Con Boss này đã bị tiêu diệt rồi.");
        }

        boolean isFinalBoss = "FINAL_BOSS".equals(cell.getType());
        {
            int cost = isFinalBoss ? FINAL_BOSS_COST : MINIBOSS_COST;
            consumeEnergy(session, isHost, cost,
                    "cần " + cost + " năng lượng để đánh " + (isFinalBoss ? "Boss Cuối" : "Miniboss"));
        }

        FishingChallengeDto challenge = minigameService.buildChallengeForDungeon(session.getHskLevel(), isFinalBoss);
        ActiveBossChallengeState active = new ActiveBossChallengeState();
        active.setChallengeId(challenge.challengeId());
        active.setUserId(me.getId());
        active.setRow(r);
        active.setCol(c);
        active.setFinalBoss(isFinalBoss);
        active.setChallenge(challenge);
        active.setCreatedAt(Instant.now());
        state.getActiveChallenges().put(String.valueOf(me.getId()), active);

        String msg = me.getDisplayName() + " tung đòn vào " + (isFinalBoss ? "Boss Cuối" : "Miniboss") + "!";
        appendLog(state, msg);
        session.setStateJson(serializeState(state));
        session.setUpdatedAt(Instant.now());
        session = sessionRepository.save(session);

        return new BossChallengeResponse(
                toSessionDto(session, me.getId(), msg, 0),
                challenge,
                isFinalBoss,
                r,
                c,
                cell.getBossHp(),
                cell.getBossMaxHp()
        );
    }

    @Transactional
    public DungeonSessionDto resolveBossChallenge(String email, Long sessionId, ResolveBossRequest request) {
        User me = economyService.findUser(email);
        DungeonSession session = loadParticipantSession(sessionId, me.getId(), true);
        ensurePlayable(session);

        MapState state = deserializeState(session.getStateJson());
        ActiveBossChallengeState active = state.getActiveChallenges().remove(String.valueOf(me.getId()));
        if (active == null || !active.getChallengeId().equals(request.challengeId())) {
            throw new IllegalArgumentException("Thử thách đánh Boss không hợp lệ hoặc đã hoàn tất.");
        }

        boolean isHost = session.getHostUser().getId().equals(me.getId());
        CellState bossCell = state.getGrid().get(active.getRow()).get(active.getCol());
        String bossName = active.isFinalBoss() ? "Boss Cuối" : "Miniboss";

        String eventMsg;
        int coinsEarned = 0;

        if (bossCell.isCleared()) {
            eventMsg = "Đồng đội đã hạ gục " + bossName + "!";
        } else if (request.success()) {
            int nextHp = Math.max(0, bossCell.getBossHp() - 1);
            bossCell.setBossHp(nextHp);
            if (nextHp == 0) {
                bossCell.setCleared(true);
                bossCell.setVisited(true);
                setPlayerPosition(session, isHost, bossCell.getRow(), bossCell.getCol());
                revealCellAndNeighbors(state, bossCell.getRow(), bossCell.getCol());

                if (!active.isFinalBoss()) {
                    coinsEarned = ThreadLocalRandom.current().nextInt(15, 36);
                    economyService.adjustCoins(me, coinsEarned, "DUNGEON_MINIBOSS", "Hạ gục Miniboss Thám hiểm Holyy");
                    eventMsg = me.getDisplayName() + " đã hạ gục " + bossName + "! Nhận +" + coinsEarned + " Xu!";
                } else {
                    economyService.incrementQuestProgress(session.getHostUser(), EconomyService.QUEST_FINAL_BOSS, 1);
                    if (session.getGuestUser() != null) {
                        economyService.incrementQuestProgress(session.getGuestUser(), EconomyService.QUEST_FINAL_BOSS, 1);
                    }
                    eventMsg = me.getDisplayName() + " đã đánh bại Boss Cuối! Ô Rương Kho Báu phía trước đã mở!";
                }
            } else {
                eventMsg = me.getDisplayName() + " đánh trúng " + bossName + "! Còn " + nextHp + "/" + bossCell.getBossMaxHp() + " máu.";
            }
        } else {
            int nextHearts = Math.max(0, (isHost ? session.getHearts() : session.getGuestHearts()) - 1);
            if (isHost) session.setHearts(nextHearts);
            else session.setGuestHearts(nextHearts);
            if (session.getHearts() == 0 && ("SOLO".equals(session.getMode()) || session.getGuestHearts() == 0)) {
                session.setStatus("LOST");
                eventMsg = me.getDisplayName() + " trả lời sai — hết 3 trái tim! Thám hiểm thất bại.";
            } else {
                eventMsg = me.getDisplayName() + " bị " + bossName + " phản đòn! Còn " + nextHearts + "/" + session.getMaxHearts() + " trái tim.";
            }
        }

        appendLog(state, eventMsg);
        session.setStateJson(serializeState(state));
        session.setUpdatedAt(Instant.now());
        session = sessionRepository.save(session);

        return toSessionDto(session, me.getId(), eventMsg, coinsEarned);
    }

    private int grantFinalChestRewards(DungeonSession session, MapState state, User triggerUser) {
        session.setStatus("WON");
        List<User> recipients = new ArrayList<>();
        recipients.add(session.getHostUser());
        if ("COOP".equals(session.getMode()) && session.getGuestUser() != null
                && !session.getGuestUser().getId().equals(session.getHostUser().getId())) {
            recipients.add(session.getGuestUser());
        }

        int callerCoins = 0;
        for (User recipient : recipients) {
            User fresh = userRepository.findById(recipient.getId()).orElse(recipient);
            int coins = ThreadLocalRandom.current().nextInt(5, 51);
            int premiumBait = ThreadLocalRandom.current().nextInt(100) < 5 ? 1 : 0; // 5% rate

            fresh.setSkinKeys(fresh.getSkinKeys() + 1);
            if (premiumBait > 0) {
                fresh.setPremiumBait(fresh.getPremiumBait() + premiumBait);
            }
            economyService.adjustCoins(
                    fresh,
                    coins,
                    "DUNGEON_FINAL_CHEST",
                    "Rương Kho Báu Thám hiểm Holyy (+1 Chìa Skin" + (premiumBait > 0 ? ", +1 Mồi Xịn" : "") + ")"
            );
            state.getFinalRewards().put(
                    String.valueOf(fresh.getId()),
                    new FinalChestRewardDto(1, coins, premiumBait)
            );
            if (fresh.getId().equals(triggerUser.getId())) {
                callerCoins = coins;
            }
        }
        return callerCoins;
    }

    private MapState generateMap(int rows, int cols, boolean isCoop) {
        MapState state = new MapState();
        List<List<CellState>> grid = new ArrayList<>(rows);
        for (int r = 0; r < rows; r++) {
            List<CellState> rowList = new ArrayList<>(cols);
            for (int c = 0; c < cols; c++) {
                CellState cell = new CellState();
                cell.setRow(r);
                cell.setCol(c);
                cell.setType("EMPTY");
                cell.setRevealed(false);
                cell.setVisited(false);
                cell.setCleared(false);
                cell.setBossHp(0);
                cell.setBossMaxHp(0);
                cell.setChestCoins(0);
                rowList.add(cell);
            }
            grid.add(rowList);
        }

        int minibossHp = isCoop ? 6 : 3;
        int finalBossHp = isCoop ? 10 : 5;

        // Guaranteed randomized winding path from (0,0) to (rows-1, cols-2) so the Final Boss is always reachable
        Set<String> mainPath = buildGuaranteedPath(rows, cols);

        // Fixed start & final boss / chest layout
        CellState start = grid.get(0).get(0);
        start.setType("EMPTY");
        start.setVisited(true);

        CellState finalChest = grid.get(rows - 1).get(cols - 1);
        finalChest.setType("FINAL_CHEST");

        CellState finalBoss = grid.get(rows - 1).get(cols - 2);
        finalBoss.setType("FINAL_BOSS");
        finalBoss.setBossHp(finalBossHp);
        finalBoss.setBossMaxHp(finalBossHp);

        // Block top approach (rows-2, cols-1) with a rock so players MUST defeat Final Boss to reach Final Chest
        CellState chestTopRock = grid.get(rows - 2).get(cols - 1);
        chestTopRock.setType("ROCK");

        // Random obstacle / reward pool on non-fixed cells
        List<CellState> offPathCells = new ArrayList<>();
        List<CellState> midPathCells = new ArrayList<>();
        for (int r = 0; r < rows; r++) {
            for (int c = 0; c < cols; c++) {
                if ((r == 0 && c == 0)
                        || (r == rows - 1 && c == cols - 1)
                        || (r == rows - 1 && c == cols - 2)
                        || (r == rows - 2 && c == cols - 1)) {
                    continue;
                }
                if (mainPath.contains(r + "," + c)) {
                    midPathCells.add(grid.get(r).get(c));
                } else {
                    offPathCells.add(grid.get(r).get(c));
                }
            }
        }

        Collections.shuffle(midPathCells);
        Collections.shuffle(offPathCells);

        int rockTarget = isCoop ? ThreadLocalRandom.current().nextInt(26, 37) : ThreadLocalRandom.current().nextInt(14, 21);
        int minibossTarget = isCoop ? ThreadLocalRandom.current().nextInt(7, 11) : ThreadLocalRandom.current().nextInt(4, 7);
        int chestTarget = isCoop ? ThreadLocalRandom.current().nextInt(7, 11) : ThreadLocalRandom.current().nextInt(4, 7);

        // Place 1-2 minibosses & 1-2 small chests on the main path (never ROCKs on mainPath!)
        int pathMiniCount = Math.min(midPathCells.size(), isCoop ? 2 : 1);
        for (int i = 0; i < pathMiniCount; i++) {
            CellState c = midPathCells.get(i);
            c.setType("MINIBOSS");
            c.setBossHp(minibossHp);
            c.setBossMaxHp(minibossHp);
        }
        if (midPathCells.size() > pathMiniCount + 1) {
            CellState chest = midPathCells.get(pathMiniCount);
            chest.setType("SMALL_CHEST");
            chest.setChestCoins(ThreadLocalRandom.current().nextInt(5, 51));
            chestTarget--;
        }
        minibossTarget -= pathMiniCount;

        int idx = 0;
        for (int i = 0; i < rockTarget && idx < offPathCells.size(); i++, idx++) {
            offPathCells.get(idx).setType("ROCK");
        }
        for (int i = 0; i < minibossTarget && idx < offPathCells.size(); i++, idx++) {
            CellState c = offPathCells.get(idx);
            c.setType("MINIBOSS");
            c.setBossHp(minibossHp);
            c.setBossMaxHp(minibossHp);
        }
        for (int i = 0; i < chestTarget && idx < offPathCells.size(); i++, idx++) {
            CellState c = offPathCells.get(idx);
            c.setType("SMALL_CHEST");
            c.setChestCoins(ThreadLocalRandom.current().nextInt(5, 51));
        }

        state.setGrid(grid);
        revealCellAndNeighbors(state, 0, 0);
        return state;
    }

    private static Set<String> buildGuaranteedPath(int rows, int cols) {
        int targetR = rows - 1;
        int targetC = cols - 2;
        int r = 0;
        int c = 0;
        Set<String> path = new LinkedHashSet<>();
        path.add("0,0");

        int guard = 0;
        while ((r != targetR || c != targetC) && guard++ < rows * cols * 4) {
            List<int[]> moves = new ArrayList<>();
            if (r < targetR) {
                moves.add(new int[]{r + 1, c});
                moves.add(new int[]{r + 1, c});
            }
            if (c < targetC) {
                moves.add(new int[]{r, c + 1});
                moves.add(new int[]{r, c + 1});
            }
            // Allow occasional zig-zag up/left as long as it doesn't land on (rows-2, cols-1)
            if (r > 0 && ThreadLocalRandom.current().nextInt(100) < 20) {
                moves.add(new int[]{r - 1, c});
            }
            if (c > 0 && ThreadLocalRandom.current().nextInt(100) < 15) {
                moves.add(new int[]{r, c - 1});
            }
            int[] next = moves.get(ThreadLocalRandom.current().nextInt(moves.size()));
            if ((next[0] == rows - 2 && next[1] == cols - 1) || (next[0] == rows - 1 && next[1] == cols - 1)) {
                continue;
            }
            r = next[0];
            c = next[1];
            path.add(r + "," + c);
        }
        while (r < targetR) {
            r++;
            path.add(r + "," + c);
        }
        while (c < targetC) {
            c++;
            path.add(r + "," + c);
        }
        return path;
    }

    private static void revealCellAndNeighbors(MapState state, int r, int c) {
        int rows = state.getGrid().size();
        int cols = state.getGrid().get(0).size();
        int[][] deltas = {{0, 0}, {-1, 0}, {1, 0}, {0, -1}, {0, 1}};
        for (int[] d : deltas) {
            int nr = r + d[0];
            int nc = c + d[1];
            if (nr >= 0 && nr < rows && nc >= 0 && nc < cols) {
                state.getGrid().get(nr).get(nc).setRevealed(true);
            }
        }
    }

    private static boolean isWalkableOrOpenable(CellState c) {
        return switch (c.getType()) {
            case "ROCK" -> false;
            case "MINIBOSS", "FINAL_BOSS" -> c.isCleared();
            default -> true;
        };
    }

    private void consumeEnergy(DungeonSession session, boolean isHost, int cost, String reasonMsg) {
        int cur = isHost ? session.getHostEnergy() : session.getGuestEnergy();
        if (cur < cost) {
            throw new IllegalArgumentException("Bạn đã hết năng lượng (" + reasonMsg + ", hiện còn " + cur + " ⚡)!");
        }
        if (isHost) {
            session.setHostEnergy(cur - cost);
        } else {
            session.setGuestEnergy(cur - cost);
        }
    }

    private static void setPlayerPosition(DungeonSession session, boolean isHost, int row, int col) {
        if (isHost) {
            session.setHostRow(row);
            session.setHostCol(col);
        } else {
            session.setGuestRow(row);
            session.setGuestCol(col);
        }
    }

    private DungeonSession loadParticipantSession(Long sessionId, Long userId, boolean lock) {
        DungeonSession session = (lock ? sessionRepository.findLockedById(sessionId) : sessionRepository.findById(sessionId))
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy trận thám hiểm."));
        boolean isHost = session.getHostUser().getId().equals(userId);
        boolean isGuest = session.getGuestUser() != null && session.getGuestUser().getId().equals(userId);
        if (!isHost && !isGuest) {
            throw new IllegalArgumentException("Bạn không phải thành viên của phòng thám hiểm này.");
        }
        return session;
    }

    private static void ensurePlayable(DungeonSession session) {
        if ("WAITING".equals(session.getStatus())) {
            throw new IllegalArgumentException("Đang chờ bạn bè tham gia phòng Co-op để bắt đầu.");
        }
        if (!"IN_PROGRESS".equals(session.getStatus())) {
            throw new IllegalArgumentException("Trận thám hiểm đã kết thúc (" + session.getStatus() + ").");
        }
    }

    private static void appendLog(MapState state, String msg) {
        if (msg == null || msg.isBlank()) return;
        state.getEventLog().add(0, msg);
        while (state.getEventLog().size() > 10) {
            state.getEventLog().remove(state.getEventLog().size() - 1);
        }
    }

    private DungeonSessionDto toSessionDto(DungeonSession session, Long viewerId, String lastEventMessage, int coinsEarned) {
        MapState state = deserializeState(session.getStateJson());
        List<List<DungeonCellDto>> maskedGrid = new ArrayList<>(session.getRowsCount());
        for (List<CellState> row : state.getGrid()) {
            List<DungeonCellDto> dtoRow = new ArrayList<>(row.size());
            for (CellState cell : row) {
                if (!cell.isRevealed()) {
                    // Fog-of-war security: NEVER leak hidden tile types to the client
                    dtoRow.add(new DungeonCellDto(
                            cell.getRow(),
                            cell.getCol(),
                            "HIDDEN",
                            false,
                            false,
                            false,
                            0,
                            0,
                            0
                    ));
                } else {
                    dtoRow.add(new DungeonCellDto(
                            cell.getRow(),
                            cell.getCol(),
                            cell.getType(),
                            true,
                            cell.isVisited(),
                            cell.isCleared(),
                            cell.getBossHp(),
                            cell.getBossMaxHp(),
                            cell.isCleared() ? cell.getChestCoins() : 0
                    ));
                }
            }
            maskedGrid.add(dtoRow);
        }

        DungeonPlayerDto hostDto = toPlayerDto(
                session.getHostUser(),
                session.getHostRow(),
                session.getHostCol(),
                session.getHearts(),
                session.getHostEnergy(),
                session.getMaxEnergy()
        );
        DungeonPlayerDto guestDto = session.getGuestUser() != null
                ? toPlayerDto(session.getGuestUser(), session.getGuestRow(), session.getGuestCol(),
                        session.getGuestHearts(), session.getGuestEnergy(), session.getMaxEnergy())
                : null;

        String myRole = session.getHostUser().getId().equals(viewerId) ? "HOST" : "GUEST";
        FinalChestRewardDto myReward = state.getFinalRewards().get(String.valueOf(viewerId));

        return new DungeonSessionDto(
                session.getId(),
                session.getRoomCode(),
                session.getMode(),
                session.getHskLevel(),
                session.getStatus(),
                session.getRowsCount(),
                session.getColsCount(),
                "HOST".equals(myRole) ? session.getHearts() : session.getGuestHearts(),
                session.getMaxHearts(),
                hostDto,
                guestDto,
                "HSK4".equals(session.getHskLevel()) ? "reaper" : state.getFinalBoss(),
                myRole,
                maskedGrid,
                state.getEventLog(),
                myReward,
                lastEventMessage,
                coinsEarned,
                session.getUpdatedAt()
        );
    }

    private static DungeonPlayerDto toPlayerDto(User u, int row, int col, int hearts, int energy, int maxEnergy) {
        var skin = SkinCatalog.findByCode(u.getEquippedSkinCode()).orElse(null);
        return new DungeonPlayerDto(
                u.getId(),
                u.getDisplayName(),
                u.getAvatarUrl(),
                skin != null ? skin.imageUrl() : null,
                skin != null ? skin.rarity().name() : null,
                row,
                col,
                hearts,
                energy,
                maxEnergy
        );
    }

    private String generateRoomCode() {
        String chars = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
        for (int attempt = 0; attempt < 15; attempt++) {
            StringBuilder sb = new StringBuilder(6);
            for (int i = 0; i < 6; i++) {
                sb.append(chars.charAt(ThreadLocalRandom.current().nextInt(chars.length())));
            }
            String candidate = sb.toString();
            if (sessionRepository.findByRoomCodeIgnoreCase(candidate).isEmpty()) {
                return candidate;
            }
        }
        return UUID.randomUUID().toString().substring(0, 6).toUpperCase(Locale.ROOT);
    }

    private String serializeState(MapState state) {
        try {
            return objectMapper.writeValueAsString(state);
        } catch (Exception ex) {
            throw new IllegalStateException("Không thể lưu trạng thái bản đồ thám hiểm.", ex);
        }
    }

    private MapState deserializeState(String json) {
        try {
            MapState state = objectMapper.readValue(json, MapState.class);
            // Existing saves may have only the spawn tile lit.
            revealCellAndNeighbors(state, 0, 0);
            return state;
        } catch (Exception ex) {
            throw new IllegalStateException("Không thể đọc trạng thái bản đồ thám hiểm.", ex);
        }
    }
}
