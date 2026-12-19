package com.hanzimaster.auth.dto;

import com.hanzimaster.auth.AuthProvider;
import com.hanzimaster.auth.UserRole;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public final class AuthDtos {

    private AuthDtos() {
    }

    public record RegisterRequest(
            @NotBlank(message = "Email không được để trống")
            @Email(message = "Email không đúng định dạng")
            String email,

            @NotBlank(message = "Mật khẩu không được để trống")
            @Size(min = 6, max = 100, message = "Mật khẩu phải từ 6 đến 100 ký tự")
            String password,

            @NotBlank(message = "Tên hiển thị không được để trống")
            @Size(min = 2, max = 120, message = "Tên hiển thị phải từ 2 đến 120 ký tự")
            String displayName
    ) {
    }

    public record LoginRequest(
            @NotBlank(message = "Email không được để trống")
            @Email(message = "Email không đúng định dạng")
            String email,

            @NotBlank(message = "Mật khẩu không được để trống")
            String password
    ) {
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
