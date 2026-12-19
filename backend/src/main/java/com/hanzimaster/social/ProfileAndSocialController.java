package com.hanzimaster.social;

import com.hanzimaster.common.ApiResponse;
import com.hanzimaster.social.SocialDtos.*;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/social")
@RequiredArgsConstructor
public class ProfileAndSocialController {

    private final ProfileAndSocialService socialService;

    @GetMapping("/profile")
    public ApiResponse<SocialProfileDto> getOwnProfile(Authentication authentication) {
        return ApiResponse.ok(socialService.getOwnProfile(authentication.getName()));
    }

    @GetMapping("/profile/{userId}")
    public ApiResponse<SocialProfileDto> getPublicProfile(
            Authentication authentication,
            @PathVariable Long userId
    ) {
        return ApiResponse.ok(socialService.getPublicProfile(authentication.getName(), userId));
    }

    @PatchMapping("/profile/name")
    public ApiResponse<SocialProfileDto> updateDisplayName(
            Authentication authentication,
            @Valid @RequestBody UpdateDisplayNameRequest request
    ) {
        return ApiResponse.ok(socialService.updateDisplayName(authentication.getName(), request.displayName()));
    }

    @PostMapping("/skins/spin")
    public ApiResponse<SkinSpinResponse> spinSkinRoulette(Authentication authentication) {
        return ApiResponse.ok(socialService.spinSkinRoulette(authentication.getName()));
    }

    @PostMapping("/skins/equip")
    public ApiResponse<SocialProfileDto> equipSkin(
            Authentication authentication,
            @RequestBody EquipSkinRequest request
    ) {
        return ApiResponse.ok(socialService.equipSkin(authentication.getName(), request.skinCode()));
    }

    @PostMapping("/aquarium/upgrade")
    public ApiResponse<SocialProfileDto> upgradeAquarium(Authentication authentication) {
        return ApiResponse.ok(socialService.upgradeAquarium(authentication.getName()));
    }

    @PostMapping("/aquarium/place")
    public ApiResponse<SocialProfileDto> placeInAquarium(
            Authentication authentication,
            @Valid @RequestBody PlaceAquariumRequest request
    ) {
        return ApiResponse.ok(socialService.placeInAquarium(authentication.getName(), request));
    }

    @PatchMapping("/aquarium/items/position")
    public ApiResponse<SocialProfileDto> moveAquariumItem(
            Authentication authentication,
            @Valid @RequestBody MoveAquariumItemRequest request
    ) {
        return ApiResponse.ok(socialService.moveAquariumItem(authentication.getName(), request));
    }

    @GetMapping("/friends")
    public ApiResponse<FriendsOverviewDto> getFriendsOverview(Authentication authentication) {
        return ApiResponse.ok(socialService.getFriendsOverview(authentication.getName()));
    }

    @GetMapping("/users/search")
    public ApiResponse<List<UserSearchResultDto>> searchUsers(
            Authentication authentication,
            @RequestParam(defaultValue = "") String q
    ) {
        return ApiResponse.ok(socialService.searchUsers(authentication.getName(), q));
    }

    @PostMapping("/friends/request")
    public ApiResponse<FriendsOverviewDto> sendFriendRequest(
            Authentication authentication,
            @Valid @RequestBody FriendRequestPayload payload
    ) {
        return ApiResponse.ok(socialService.sendFriendRequest(authentication.getName(), payload.targetUserId()));
    }

    @PostMapping("/friends/{friendshipId}/accept")
    public ApiResponse<FriendsOverviewDto> acceptFriendRequest(
            Authentication authentication,
            @PathVariable Long friendshipId
    ) {
        return ApiResponse.ok(socialService.acceptFriendRequest(authentication.getName(), friendshipId));
    }

    @PostMapping("/friends/{friendshipId}/decline")
    public ApiResponse<FriendsOverviewDto> declineFriendRequest(
            Authentication authentication,
            @PathVariable Long friendshipId
    ) {
        return ApiResponse.ok(socialService.removeOrDeclineFriend(authentication.getName(), friendshipId));
    }

    @DeleteMapping("/friends/{friendshipId}")
    public ApiResponse<FriendsOverviewDto> removeFriend(
            Authentication authentication,
            @PathVariable Long friendshipId
    ) {
        return ApiResponse.ok(socialService.removeOrDeclineFriend(authentication.getName(), friendshipId));
    }
}
