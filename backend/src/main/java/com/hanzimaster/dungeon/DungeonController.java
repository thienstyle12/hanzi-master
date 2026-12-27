package com.hanzimaster.dungeon;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.dungeon.DungeonDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/dungeon")
@RequiredArgsConstructor
public class DungeonController {

    private final DungeonService dungeonService;

    @GetMapping("/lobby")
    public ApiResponse<DungeonLobbyDto> getLobby(Authentication authentication) {
        return ApiResponse.ok(dungeonService.getLobby(authentication.getName()));
    }

    @DeleteMapping("/invites/{sessionId}")
    public ApiResponse<Boolean> dismissInvite(Authentication authentication, @PathVariable Long sessionId) {
        dungeonService.dismissInvite(authentication.getName(), sessionId);
        return ApiResponse.ok(true);
    }

    @PostMapping("/tickets")
    public ApiResponse<TicketBalance> buyTickets(Authentication authentication, @Valid @RequestBody TicketRequest request) {
        return ApiResponse.ok(dungeonService.buyTickets(authentication.getName(), request.quantity()));
    }

    @PostMapping("/start")
    public ApiResponse<DungeonSessionDto> startDungeon(
            Authentication authentication,
            @Valid @RequestBody StartDungeonRequest request
    ) {
        return ApiResponse.ok(dungeonService.startDungeon(authentication.getName(), request));
    }

    @PostMapping("/join")
    public ApiResponse<DungeonSessionDto> joinCoopRoom(
            Authentication authentication,
            @RequestBody JoinDungeonRequest request
    ) {
        return ApiResponse.ok(dungeonService.joinCoopRoom(authentication.getName(), request));
    }

    @GetMapping("/sessions/{sessionId}")
    public ApiResponse<DungeonSessionDto> getSession(
            Authentication authentication,
            @PathVariable Long sessionId
    ) {
        return ApiResponse.ok(dungeonService.getSessionState(authentication.getName(), sessionId));
    }

    @PostMapping("/sessions/{sessionId}/abandon")
    public ApiResponse<Void> abandonSession(
            Authentication authentication,
            @PathVariable Long sessionId
    ) {
        dungeonService.abandonSession(authentication.getName(), sessionId);
        return ApiResponse.ok(null);
    }

    @PostMapping("/sessions/{sessionId}/move")
    public ApiResponse<DungeonSessionDto> move(
            Authentication authentication,
            @PathVariable Long sessionId,
            @RequestBody MoveRequest request
    ) {
        return ApiResponse.ok(dungeonService.move(authentication.getName(), sessionId, request));
    }

    @PostMapping("/sessions/{sessionId}/boss/challenge")
    public ApiResponse<BossChallengeResponse> startBossChallenge(
            Authentication authentication,
            @PathVariable Long sessionId,
            @RequestBody BossChallengeRequest request
    ) {
        return ApiResponse.ok(dungeonService.startBossChallenge(authentication.getName(), sessionId, request));
    }

    @PostMapping("/sessions/{sessionId}/boss/resolve")
    public ApiResponse<DungeonSessionDto> resolveBossChallenge(
            Authentication authentication,
            @PathVariable Long sessionId,
            @Valid @RequestBody ResolveBossRequest request
    ) {
        return ApiResponse.ok(dungeonService.resolveBossChallenge(authentication.getName(), sessionId, request));
    }
}
