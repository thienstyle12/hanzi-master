package com.hanzimaster.auth;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class AuthControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @MockitoBean
    private GoogleTokenVerifier googleTokenVerifier;

    @Autowired
    private UserRepository users;

    @Test
    void passwordEndpointsAreDisabled() throws Exception {
        for (String path : new String[]{"register", "login"}) {
            mockMvc.perform(post("/api/v1/auth/" + path)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of(
                                    "email", "former@example.com", "password", "Secret123", "displayName", "Learner"))))
                    .andExpect(status().isUnauthorized());
        }
    }

    @Test
    void googleLinksExistingAccountAndRejectsOtherSubjects() throws Exception {
        User local = new User();
        local.setEmail("learner@gmail.com");
        local.setDisplayName("Learner");
        local.setCoins(123);
        local.setPasswordHash("legacy");
        long id = users.save(local).getId();
        when(googleTokenVerifier.verify("verified")).thenReturn(
                new GoogleTokenVerifier.GoogleUserInfo("sub1", local.getEmail(), "Google Name", null));
        mockMvc.perform(post("/api/v1/auth/google").contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "verified"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.id").value(id))
                .andExpect(jsonPath("$.data.user.authProvider").value("GOOGLE"))
                .andExpect(jsonPath("$.data.user.displayName").value("Learner"));
        org.junit.jupiter.api.Assertions.assertEquals(123, users.findById(id).orElseThrow().getCoins());
        when(googleTokenVerifier.verify("other")).thenReturn(
                new GoogleTokenVerifier.GoogleUserInfo("sub2", local.getEmail(), "Other", null));
        mockMvc.perform(post("/api/v1/auth/google").contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "other"))))
                .andExpect(status().isUnauthorized());
    }

    @Test
    void googleProvidersEndpointIsPublic() throws Exception {
        when(googleTokenVerifier.isEnabled()).thenReturn(true);
        when(googleTokenVerifier.getClientId()).thenReturn("test-google-client-id.apps.googleusercontent.com");

        mockMvc.perform(get("/api/v1/auth/providers"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.googleEnabled").value(true))
                .andExpect(jsonPath("$.data.googleClientId").value("test-google-client-id.apps.googleusercontent.com"));
    }

    @Test
    void googleSignInCreatesAccountLinksExistingAndBlocksPasswordLoginForGoogleOnlyUser() throws Exception {
        // 1. New Google user signs in
        when(googleTokenVerifier.verify("valid-google-token-1"))
                .thenReturn(new GoogleTokenVerifier.GoogleUserInfo(
                        "google-sub-123",
                        "foxlearner@gmail.com",
                        "Fox Learner",
                        "https://lh3.googleusercontent.com/a/avatar1"
                ));

        MvcResult firstLogin = mockMvc.perform(post("/api/v1/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "valid-google-token-1"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.user.email").value("foxlearner@gmail.com"))
                .andExpect(jsonPath("$.data.user.displayName").value("Fox Learner"))
                .andExpect(jsonPath("$.data.user.role").value("USER"))
                .andExpect(jsonPath("$.data.user.authProvider").value("GOOGLE"))
                .andExpect(jsonPath("$.data.user.avatarUrl").value("https://lh3.googleusercontent.com/a/avatar1"))
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andReturn();

        JsonNode firstJson = objectMapper.readTree(firstLogin.getResponse().getContentAsString());
        long createdUserId = firstJson.path("data").path("user").path("id").asLong();
        String googleJwt = firstJson.path("data").path("accessToken").asText();

        // /me works with JWT issued from Google login
        mockMvc.perform(get("/api/v1/auth/me")
                        .header("Authorization", "Bearer " + googleJwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.authProvider").value("GOOGLE"))
                .andExpect(jsonPath("$.data.avatarUrl").value("https://lh3.googleusercontent.com/a/avatar1"));

        // 2. Google-only user attempting password login gets 401 with helpful message
        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "foxlearner@gmail.com",
                                "password", "AnyPass123"
                        ))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // 3. Returning Google user does not create duplicate account
        mockMvc.perform(post("/api/v1/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "valid-google-token-1"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.id").value(createdUserId));

        String refresh = firstJson.path("data").path("refreshToken").asText();
        mockMvc.perform(post("/api/v1/auth/refresh").contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("refreshToken", refresh))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.id").value(createdUserId));

        // 5. Invalid Google token -> 401
        when(googleTokenVerifier.verify("bad-token"))
                .thenThrow(new BadCredentialsException("Token Google không hợp lệ"));

        mockMvc.perform(post("/api/v1/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "bad-token"))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));
    }
}
