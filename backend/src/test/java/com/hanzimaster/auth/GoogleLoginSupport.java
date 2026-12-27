package com.hanzimaster.auth;

import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.util.Map;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;

public abstract class GoogleLoginSupport {
    @MockitoBean
    protected GoogleTokenVerifier googleTokenVerifier;

    protected MockHttpServletRequestBuilder googleLogin(String email, String name) throws Exception {
        String token = "test-" + email;
        when(googleTokenVerifier.verify(token)).thenReturn(
                new GoogleTokenVerifier.GoogleUserInfo("sub-" + email, email, name, null));
        return post("/api/v1/auth/google").contentType(MediaType.APPLICATION_JSON)
                .content(new ObjectMapper().writeValueAsString(Map.of("idToken", token)));
    }
}
