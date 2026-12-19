package com.hanzimaster.auth;

import com.hanzimaster.auth.dto.AuthDtos.*;
import com.hanzimaster.common.DuplicateResourceException;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.social.SkinCatalog;
import io.jsonwebtoken.Claims;
import io.jsonwebtoken.JwtException;
import lombok.RequiredArgsConstructor;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;
    private final GoogleTokenVerifier googleTokenVerifier;

    @Transactional
    public AuthResponse register(RegisterRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        if (userRepository.existsByEmailIgnoreCase(normalizedEmail)) {
            throw new DuplicateResourceException("Email này đã được đăng ký");
        }

        User user = new User();
        user.setEmail(normalizedEmail);
        user.setPasswordHash(passwordEncoder.encode(request.password()));
        user.setDisplayName(request.displayName().trim());
        user.setRole(UserRole.USER);
        user.setAuthProvider(AuthProvider.LOCAL);
        user.setCreatedAt(Instant.now());
        user.setUpdatedAt(Instant.now());
        user = userRepository.save(user);

        return buildAuthResponse(user);
    }

    @Transactional(readOnly = true)
    public AuthResponse login(LoginRequest request) {
        String normalizedEmail = request.email().trim().toLowerCase();
        User user = userRepository.findByEmailIgnoreCase(normalizedEmail)
                .orElseThrow(() -> new BadCredentialsException("Email hoặc mật khẩu không đúng"));

        if (user.getPasswordHash() == null || user.getPasswordHash().isBlank()) {
            throw new BadCredentialsException("Tài khoản này đăng nhập bằng Google. Vui lòng chọn 'Tiếp tục với Google'.");
        }

        if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
            throw new BadCredentialsException("Email hoặc mật khẩu không đúng");
        }

        return buildAuthResponse(user);
    }

    public AuthProvidersDto getAuthProviders() {
        return new AuthProvidersDto(
                googleTokenVerifier.isEnabled(),
                googleTokenVerifier.getClientId()
        );
    }

    @Transactional
    public AuthResponse loginWithGoogle(GoogleLoginRequest request) {
        GoogleTokenVerifier.GoogleUserInfo info = googleTokenVerifier.verify(request.idToken());
        Instant now = Instant.now();

        User user = userRepository.findByGoogleSub(info.sub())
                .or(() -> userRepository.findByEmailIgnoreCase(info.email()))
                .orElse(null);

        if (user != null) {
            if (user.getGoogleSub() == null) {
                user.setGoogleSub(info.sub());
            }
            if (info.avatarUrl() != null && !info.avatarUrl().isBlank()) {
                user.setAvatarUrl(info.avatarUrl());
            }
            user.setUpdatedAt(now);
            user = userRepository.save(user);
        } else {
            user = new User();
            user.setEmail(info.email());
            user.setPasswordHash(null);
            user.setDisplayName(info.displayName());
            user.setRole(UserRole.USER);
            user.setAuthProvider(AuthProvider.GOOGLE);
            user.setGoogleSub(info.sub());
            user.setAvatarUrl(info.avatarUrl());
            user.setCreatedAt(now);
            user.setUpdatedAt(now);
            user = userRepository.save(user);
        }

        return buildAuthResponse(user);
    }

    @Transactional(readOnly = true)
    public AuthResponse refresh(RefreshRequest request) {
        try {
            Claims claims = jwtService.parseClaims(request.refreshToken().trim()).getPayload();
            if (!jwtService.isTokenType(claims, JwtService.TOKEN_TYPE_REFRESH)) {
                throw new BadCredentialsException("Refresh token không hợp lệ");
            }
            String email = claims.getSubject();
            User user = userRepository.findByEmailIgnoreCase(email)
                    .orElseThrow(() -> new BadCredentialsException("Tài khoản không tồn tại"));
            return buildAuthResponse(user);
        } catch (JwtException | IllegalArgumentException ex) {
            throw new BadCredentialsException("Refresh token đã hết hạn hoặc không hợp lệ");
        }
    }

    @Transactional(readOnly = true)
    public UserProfileDto getProfile(String email) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        return toProfile(user);
    }

    private AuthResponse buildAuthResponse(User user) {
        return new AuthResponse(
                jwtService.generateAccessToken(user),
                jwtService.generateRefreshToken(user),
                toProfile(user)
        );
    }

    private static UserProfileDto toProfile(User user) {
        var skin = SkinCatalog.findByCode(user.getEquippedSkinCode()).orElse(null);
        return new UserProfileDto(
                user.getId(),
                user.getEmail(),
                user.getDisplayName(),
                user.getRole(),
                user.getStreakDays(),
                user.getAvatarUrl(),
                user.getAuthProvider(),
                skin != null ? skin.code() : null,
                skin != null ? skin.imageUrl() : null,
                skin != null ? skin.rarity().name() : null,
                user.getSkinKeys(),
                user.getPremiumBait(),
                user.getAquariumTier() != null ? user.getAquariumTier() : "SMALL"
        );
    }
}
