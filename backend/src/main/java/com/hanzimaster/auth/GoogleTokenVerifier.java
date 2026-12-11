package com.hanzimaster.auth;

public interface GoogleTokenVerifier {

    GoogleUserInfo verify(String idToken);

    boolean isEnabled();

    String getClientId();

    record GoogleUserInfo(
            String sub,
            String email,
            String displayName,
            String avatarUrl
    ) {
    }
}
