package com.hanzimaster.auth;

import com.hanzimaster.auth.dto.AuthDtos.*;
import com.hanzimaster.common.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @GetMapping("/providers")
    public ApiResponse<AuthProvidersDto> providers() {
        return ApiResponse.ok(authService.getAuthProviders());
    }

    @PostMapping("/google")
    public ApiResponse<AuthResponse> loginWithGoogle(@Valid @RequestBody GoogleLoginRequest request) {
        return ApiResponse.ok(authService.loginWithGoogle(request), "Đăng nhập Google thành công");
    }

    @PostMapping("/refresh")
    public ApiResponse<AuthResponse> refresh(@Valid @RequestBody RefreshRequest request) {
        return ApiResponse.ok(authService.refresh(request));
    }

    @GetMapping("/me")
    public ApiResponse<UserProfileDto> me(Authentication authentication) {
        return ApiResponse.ok(authService.getProfile(authentication.getName()));
    }
}
