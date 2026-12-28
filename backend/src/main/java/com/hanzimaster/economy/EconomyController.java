package com.hanzimaster.economy;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.economy.EconomyDtos.EconomySummaryDto;
import com.hanzimaster.economy.EconomyDtos.LuckyWheelSpinResponse;
import com.hanzimaster.economy.EconomyDtos.UnlockLessonResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/economy")
@RequiredArgsConstructor
public class EconomyController {

    private final EconomyService economyService;

    @PostMapping("/mail/{id}/claim")
    public ApiResponse<EconomySummaryDto> claimMail(Authentication auth, @PathVariable Long id) {
        return ApiResponse.ok(economyService.claimMail(auth.getName(), id));
    }

    @PostMapping("/chalkboard")
    public ApiResponse<EconomySummaryDto> setChalkboard(Authentication auth, @RequestParam boolean active) {
        return ApiResponse.ok(economyService.setChalkboard(auth.getName(), active));
    }

    @GetMapping("/summary")
    public ApiResponse<EconomySummaryDto> getSummary(Authentication authentication) {
        return ApiResponse.ok(economyService.getSummary(authentication.getName()));
    }

    @PostMapping("/lessons/{lessonId}/unlock")
    public ApiResponse<UnlockLessonResponse> unlockLesson(
            Authentication authentication,
            @PathVariable Long lessonId
    ) {
        return ApiResponse.ok(economyService.unlockLesson(authentication.getName(), lessonId));
    }

    @PostMapping("/quests/{questCode}/claim")
    public ApiResponse<EconomySummaryDto> claimQuest(
            Authentication authentication,
            @PathVariable String questCode
    ) {
        return ApiResponse.ok(economyService.claimQuest(authentication.getName(), questCode));
    }

    @PostMapping("/milestones/{milestoneCode}/claim")
    public ApiResponse<EconomySummaryDto> claimMilestone(
            Authentication authentication,
            @PathVariable String milestoneCode
    ) {
        return ApiResponse.ok(economyService.claimMilestone(authentication.getName(), milestoneCode));
    }

    @PostMapping("/weekly-checkin")
    public ApiResponse<EconomySummaryDto> claimWeeklyCheckin(Authentication authentication) {
        return ApiResponse.ok(economyService.claimWeeklyCheckin(authentication.getName()));
    }

    @PostMapping("/wheel/spin-ten")
    public ApiResponse<EconomyDtos.LuckyWheelBatchResponse> spinTen(Authentication authentication) {
        return ApiResponse.ok(economyService.spinLuckyWheelTen(authentication.getName()));
    }

    @PostMapping("/wheel/spin")
    public ApiResponse<LuckyWheelSpinResponse> spinLuckyWheel(Authentication authentication) {
        return ApiResponse.ok(economyService.spinLuckyWheel(authentication.getName()));
    }
}
