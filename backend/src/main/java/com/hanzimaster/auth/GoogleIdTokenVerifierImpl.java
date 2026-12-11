package com.hanzimaster.auth;

import com.fasterxml.jackson.databind.JsonNode;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

import java.time.Instant;
import java.util.Set;

@Component
public class GoogleIdTokenVerifierImpl implements GoogleTokenVerifier {

    private static final Set<String> VALID_ISSUERS = Set.of(
            "https://accounts.google.com",
            "accounts.google.com"
    );

    private final RestClient restClient;
    private final String clientId;
    private final String tokenInfoUrl;

    public GoogleIdTokenVerifierImpl(
            @Value("${app.oauth.google.client-id:}") String clientId,
            @Value("${app.oauth.google.token-info-url:https://oauth2.googleapis.com/tokeninfo}") String tokenInfoUrl
    ) {
        this.restClient = RestClient.create();
        this.clientId = clientId != null ? clientId.trim() : "";
        this.tokenInfoUrl = tokenInfoUrl != null ? tokenInfoUrl.trim() : "https://oauth2.googleapis.com/tokeninfo";
    }

    @Override
    public boolean isEnabled() {
        return !clientId.isBlank();
    }

    @Override
    public String getClientId() {
        return isEnabled() ? clientId : "";
    }

    @Override
    public GoogleUserInfo verify(String idToken) {
        if (!isEnabled()) {
            throw new IllegalArgumentException("Đăng nhập Google chưa được cấu hình (thiếu GOOGLE_CLIENT_ID)");
        }
        if (idToken == null || idToken.isBlank()) {
            throw new BadCredentialsException("Google ID token không hợp lệ");
        }

        JsonNode payload;
        try {
            payload = restClient.get()
                    .uri(tokenInfoUrl + "?id_token={idToken}", idToken.trim())
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException ex) {
            throw new BadCredentialsException("Token Google không hợp lệ hoặc đã hết hạn");
        }

        if (payload == null) {
            throw new BadCredentialsException("Không xác minh được token Google");
        }

        String aud = textOrEmpty(payload, "aud");
        if (!clientId.equals(aud)) {
            throw new BadCredentialsException("Google token không thuộc ứng dụng này");
        }

        String iss = textOrEmpty(payload, "iss");
        if (!iss.isEmpty() && !VALID_ISSUERS.contains(iss)) {
            throw new BadCredentialsException("Nguồn phát hành Google token không hợp lệ");
        }

        String emailVerified = textOrEmpty(payload, "email_verified");
        if (!"true".equalsIgnoreCase(emailVerified)) {
            throw new BadCredentialsException("Email Google chưa được xác minh");
        }

        String expRaw = textOrEmpty(payload, "exp");
        try {
            long expSeconds = Long.parseLong(expRaw);
            if (expSeconds <= Instant.now().getEpochSecond()) {
                throw new BadCredentialsException("Phiên đăng nhập Google đã hết hạn");
            }
        } catch (NumberFormatException ex) {
            throw new BadCredentialsException("Token Google không có thời hạn hợp lệ");
        }

        String sub = textOrEmpty(payload, "sub");
        String email = textOrEmpty(payload, "email").toLowerCase();
        if (sub.isEmpty() || email.isEmpty()) {
            throw new BadCredentialsException("Token Google thiếu thông tin định danh tài khoản");
        }

        String displayName = textOrEmpty(payload, "name");
        if (displayName.isEmpty()) {
            int atIndex = email.indexOf('@');
            displayName = atIndex > 0 ? email.substring(0, atIndex) : "Học viên Holyy";
        }
        if (displayName.length() > 120) {
            displayName = displayName.substring(0, 120);
        }

        String picture = textOrEmpty(payload, "picture");
        String avatarUrl = picture.isEmpty()
                ? null
                : (picture.length() > 500 ? picture.substring(0, 500) : picture);

        return new GoogleUserInfo(sub, email, displayName, avatarUrl);
    }

    private static String textOrEmpty(JsonNode node, String field) {
        JsonNode child = node.get(field);
        if (child == null || child.isNull()) {
            return "";
        }
        return child.asText("").trim();
    }
}
