package com.hanzimaster.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import jakarta.servlet.FilterChain;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockHttpServletRequest;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.util.ReflectionTestUtils;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;

class RateLimitFilterTest {

    @Test
    void blocksExcessiveLoginRequestsFromSameIp() throws Exception {
        RateLimitFilter filter = new RateLimitFilter(new ObjectMapper());
        ReflectionTestUtils.setField(filter, "enabled", true);
        ReflectionTestUtils.setField(filter, "authPerMin", 15);
        ReflectionTestUtils.setField(filter, "aiPerMin", 20);
        ReflectionTestUtils.setField(filter, "gamesPerMin", 35);

        FilterChain passThrough = (req, res) -> {
        };

        for (int i = 0; i < 15; i++) {
            MockHttpServletRequest req = new MockHttpServletRequest("POST", "/api/v1/auth/google");
            req.addHeader("CF-Connecting-IP", "203.0.113.42");
            MockHttpServletResponse res = new MockHttpServletResponse();
            filter.doFilter(req, res, passThrough);
            assertEquals(200, res.getStatus());
        }

        MockHttpServletRequest blockedReq = new MockHttpServletRequest("POST", "/api/v1/auth/google");
        blockedReq.addHeader("CF-Connecting-IP", "203.0.113.42");
        MockHttpServletResponse blockedRes = new MockHttpServletResponse();
        filter.doFilter(blockedReq, blockedRes, passThrough);

        assertEquals(429, blockedRes.getStatus());
        assertTrue(blockedRes.getContentAsString().contains("quá nhanh"));
    }
}
