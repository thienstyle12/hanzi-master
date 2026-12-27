package com.hanzimaster.auth.dto;

import com.hanzimaster.auth.AuthProvider;
import com.hanzimaster.auth.UserRole;
import jakarta.validation.constraints.NotBlank;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record RefreshRequest(
            @NotBlank(message = "Refresh token không được để trống")
            String refreshToken
    ) {
    }

    public record GoogleLoginRequest(
            @NotBlank(message = "Google ID token không được để trống")
            String idToken
    ) {
    }

    public record AuthProvidersDto(
            boolean googleEnabled,
            String googleClientId
    ) {
    }

    public record UserProfileDto(
            Long id,
            String email,
            String displayName,
            UserRole role,
            int streakDays,
            String avatarUrl,
            AuthProvider authProvider,
            String equippedSkinCode,
            String equippedSkinImageUrl,
            String equippedSkinRarity,
            int skinKeys,
            int premiumBait,
            String aquariumTier
    ) {
    }

    public record AuthResponse(
            String accessToken,
            String refreshToken,
            UserProfileDto user
    ) {
    }
}
