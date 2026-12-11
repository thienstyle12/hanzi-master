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

    @Test
    void registerLoginRefreshAndProfileFlow() throws Exception {
        String registerBody = objectMapper.writeValueAsString(Map.of(
                "email", "hocvien@example.com",
                "password", "Secret123",
                "displayName", "Minh Anh"
        ));

        MvcResult regResult = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.user.email").value("hocvien@example.com"))
                .andExpect(jsonPath("$.data.user.role").value("USER"))
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andReturn();

        // Duplicate registration -> 409
        mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(registerBody))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.success").value(false));

        // Login with wrong password -> 401
        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "hocvien@example.com",
                                "password", "WrongPass"
                        ))))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.success").value(false));

        // Login with valid credentials -> 200
        MvcResult loginResult = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "hocvien@example.com",
                                "password", "Secret123"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty())
                .andReturn();

        JsonNode loginJson = objectMapper.readTree(loginResult.getResponse().getContentAsString());
        String accessToken = loginJson.path("data").path("accessToken").asText();
        String refreshToken = objectMapper.readTree(regResult.getResponse().getContentAsString())
                .path("data").path("refreshToken").asText();

        // /me without token -> 401
        mockMvc.perform(get("/api/v1/auth/me"))
                .andExpect(status().isUnauthorized());

        // /me with valid access token -> 200
        mockMvc.perform(get("/api/v1/auth/me")
                        .header("Authorization", "Bearer " + accessToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.displayName").value("Minh Anh"));

        // Refresh token -> 200
        mockMvc.perform(post("/api/v1/auth/refresh")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("refreshToken", refreshToken))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.accessToken").isNotEmpty());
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

        // 4. Existing LOCAL user links safely by verified Google email
        MvcResult localReg = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "localuser@gmail.com",
                                "password", "Secret123",
                                "displayName", "Local User"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        long localUserId = objectMapper.readTree(localReg.getResponse().getContentAsString())
                .path("data").path("user").path("id").asLong();

        when(googleTokenVerifier.verify("valid-google-token-local"))
                .thenReturn(new GoogleTokenVerifier.GoogleUserInfo(
                        "google-sub-999",
                        "localuser@gmail.com",
                        "Local User Google",
                        "https://lh3.googleusercontent.com/a/avatar2"
                ));

        mockMvc.perform(post("/api/v1/auth/google")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("idToken", "valid-google-token-local"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.id").value(localUserId))
                .andExpect(jsonPath("$.data.user.avatarUrl").value("https://lh3.googleusercontent.com/a/avatar2"));

        // Local password still works after Google link
        mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "localuser@gmail.com",
                                "password", "Secret123"
                        ))))
                .andExpect(status().isOk());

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
