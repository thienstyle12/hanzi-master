package com.hanzimaster.economy;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.economy.EconomyDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/games")
@RequiredArgsConstructor
public class MinigameController {

    private final MinigameService minigameService;

    @GetMapping("/fishing/state")
    public ApiResponse<FishingStateDto> getFishingState(Authentication authentication) {
        return ApiResponse.ok(minigameService.getFishingState(authentication.getName()));
    }

    @GetMapping("/fishing/catches/{fishCode}")
    public ApiResponse<List<FishingCatchItemDto>> getFishingCatches(
            Authentication authentication, @PathVariable String fishCode) {
        return ApiResponse.ok(minigameService.getFishingCatches(authentication.getName(), fishCode));
    }

    @PostMapping("/fishing/buy-bait")
    public ApiResponse<BuyBaitResponse> buyBait(
            Authentication authentication,
            @Valid @RequestBody BuyBaitRequest request
    ) {
        return ApiResponse.ok(minigameService.buyBait(authentication.getName(), request.quantity(), request.premium()));
    }

    @PostMapping("/fishing/use-luck-potion")
    public ApiResponse<UseLuckPotionResponse> useLuckPotion(Authentication authentication) {
        return ApiResponse.ok(minigameService.useLuckPotion(authentication.getName()));
    }

    @PostMapping("/fishing/challenge")
    public ApiResponse<FishingChallengeDto> startChallenge(
            Authentication authentication,
            @RequestParam(defaultValue = "HSK1") String hskLevel
    ) {
        return ApiResponse.ok(minigameService.generateFishingChallenge(authentication.getName(), hskLevel));
    }

    @PostMapping("/fishing/catch")
    public ApiResponse<FishingCatchResponse> resolveCatch(
            Authentication authentication,
            @Valid @RequestBody ResolveCatchRequest request
    ) {
        return ApiResponse.ok(minigameService.resolveCatch(
                authentication.getName(), request.challengeId(), request.success(), request.usePremiumBait()));
    }

    @PostMapping("/fishing/miss")
    public ApiResponse<FishingCatchResponse> consumeBaitOnMiss(
            Authentication authentication,
            @RequestParam(defaultValue = "false") boolean usePremiumBait
    ) {
        return ApiResponse.ok(minigameService.consumeBaitOnMiss(authentication.getName(), usePremiumBait));
    }

    @PostMapping("/fishing/sell")
    public ApiResponse<SellFishResponse> sellFish(
            Authentication authentication,
            @RequestBody SellFishRequest request
    ) {
        return ApiResponse.ok(minigameService.sellFish(authentication.getName(), request));
    }

    @PostMapping("/archery/hit")
    public ApiResponse<ArcheryHitResponse> recordArcheryHit(
            Authentication authentication,
            @Valid @RequestBody ArcheryHitRequest request
    ) {
        return ApiResponse.ok(minigameService.recordArcheryHit(authentication.getName(), request.tierIndex()));
    }
}
