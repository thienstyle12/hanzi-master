package com.hanzimaster.config;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.common.ApiResponse;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.atomic.AtomicInteger;

@Component
@RequiredArgsConstructor
public class RateLimitFilter extends OncePerRequestFilter {

    private static final long WINDOW_MS = 60_000L;
    private static final int MAX_BUCKETS = 2000;

    private record Bucket(long windowStartMs, AtomicInteger count) {
    }

    private final ObjectMapper objectMapper;
    private final Map<String, Bucket> buckets = new ConcurrentHashMap<>();

    @Value("${app.security.rate-limit-enabled:true}")
    private boolean enabled;

    @Value("${app.security.rate-limit.auth-per-min:15}")
    private int authPerMin;

    @Value("${app.security.rate-limit.ai-per-min:20}")
    private int aiPerMin;

    @Value("${app.security.rate-limit.games-per-min:35}")
    private int gamesPerMin;

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {
        if (!enabled || !"POST".equalsIgnoreCase(request.getMethod())) {
            filterChain.doFilter(request, response);
            return;
        }

        String path = request.getRequestURI();
        String tier = null;
        int limit = 0;

        if (path.startsWith("/api/v1/auth/login")
                || path.startsWith("/api/v1/auth/register")
                || path.startsWith("/api/v1/auth/google")) {
            tier = "AUTH";
            limit = authPerMin;
        } else if (path.startsWith("/api/v1/translate")
                || path.startsWith("/api/v1/grading")
                || (path.startsWith("/api/v1/exercises") && path.endsWith("/grade-passage"))
                || path.equals("/api/v1/exercises/dialogue/evaluate")) {
            tier = "AI";
            limit = aiPerMin;
        } else if (path.startsWith("/api/v1/games/archery/hit")
                || path.startsWith("/api/v1/games/fishing/catch")
                || path.startsWith("/api/v1/games/fishing/miss")
                || path.startsWith("/api/v1/games/fishing/sell")
                || path.startsWith("/api/v1/economy/wheel/spin")) {
            tier = "GAMES";
            limit = gamesPerMin;
        }

        if (tier == null || limit <= 0) {
            filterChain.doFilter(request, response);
            return;
        }

        String ip = extractClientIp(request);
        if (!allow(tier + ":" + ip, limit)) {
            response.setStatus(429);
            response.setCharacterEncoding(StandardCharsets.UTF_8.name());
            response.setContentType(MediaType.APPLICATION_JSON_VALUE);
            response.getWriter().write(objectMapper.writeValueAsString(
                    ApiResponse.error("Bạn thao tác quá nhanh, vui lòng thử lại sau ít giây.")
            ));
            return;
        }

        filterChain.doFilter(request, response);
    }

    boolean allow(String bucketKey, int limit) {
        long now = System.currentTimeMillis();
        if (buckets.size() > MAX_BUCKETS) {
            buckets.entrySet().removeIf(e -> now - e.getValue().windowStartMs() > WINDOW_MS);
        }

        Bucket updated = buckets.compute(bucketKey, (k, current) -> {
            if (current == null || now - current.windowStartMs() >= WINDOW_MS) {
                return new Bucket(now, new AtomicInteger(1));
            }
            current.count().incrementAndGet();
            return current;
        });

        return updated.count().get() <= limit;
    }

    void clearBuckets() {
        buckets.clear();
    }

    private String extractClientIp(HttpServletRequest request) {
        String cfIp = request.getHeader("CF-Connecting-IP");
        if (cfIp != null && !cfIp.isBlank()) {
            return cfIp.trim();
        }
        String xff = request.getHeader("X-Forwarded-For");
        if (xff != null && !xff.isBlank()) {
            int comma = xff.indexOf(',');
            return (comma > 0 ? xff.substring(0, comma) : xff).trim();
        }
        String remote = request.getRemoteAddr();
        return remote != null ? remote : "unknown";
    }
}
