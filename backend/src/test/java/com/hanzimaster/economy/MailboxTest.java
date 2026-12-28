package com.hanzimaster.economy;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.GoogleLoginSupport;
import com.hanzimaster.auth.UserRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class MailboxTest extends GoogleLoginSupport {
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired UserRepository users;
    @Autowired UserMailRepository mail;
    @Autowired CoinTransactionRepository transactions;
    @MockitoBean Clock clock;

    private static final Instant START = Instant.parse("2026-12-27T17:00:00Z");
    private static final Instant END = Instant.parse("2026-12-28T17:00:00Z");
    private static final String SUMMARY = "/api/v1/economy/summary";
    private static final String OWNER = "mail-owner@example.com";

    private String login(String email) throws Exception {
        var response = mvc.perform(googleLogin(email, "Holyy"))
                .andExpect(status().isOk()).andReturn().getResponse();
        return "Bearer " + json.readTree(response.getContentAsString()).path("data").path("accessToken").asText();
    }

    @Test
    void deliversOnceOnLoginAndOnlyCreditsOwnerOnClaim() throws Exception {
        when(clock.instant()).thenReturn(START);
        String owner = login(OWNER);
        login(OWNER);
        String other = login("mail-other@example.com");
        var user = users.findByEmailIgnoreCase(OWNER).orElseThrow();
        int balance = user.getCoins();
        var inbox = mail.findByUserIdOrderByIdDesc(user.getId());
        assertEquals(1, inbox.size());
        assertEquals(END, inbox.get(0).getExpiresAt());
        var url = "/api/v1/economy/mail/" + inbox.get(0).getId() + "/claim";

        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.inbox.length()").value(1))
                .andExpect(jsonPath("$.data.inbox[0].rewardCoins").value(10000))
                .andExpect(jsonPath("$.data.inbox[0].sentDate").value("2026-12-28"))
                .andExpect(jsonPath("$.data.coins").value(balance));
        mvc.perform(post(url).header("Authorization", other)).andExpect(status().isNotFound());
        when(clock.instant()).thenReturn(END.minusMillis(1));
        mvc.perform(post(url).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.inbox[0].claimedAt").isNotEmpty())
                .andExpect(jsonPath("$.data.coins").value(balance + 10000));
        mvc.perform(post(url).header("Authorization", owner)).andExpect(status().isBadRequest());
        when(clock.instant()).thenReturn(END);
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.coins").value(balance + 10000));
        assertEquals(10000, transactions.sumDeltaByUserIdAndReasonSince(user.getId(), "MAIL_GIFT", Instant.EPOCH));
    }

    @Test
    void activeSessionGetsGiftButCannotClaimAtMidnight() throws Exception {
        when(clock.instant()).thenReturn(START.minusMillis(1));
        String owner = login(OWNER);
        var user = users.findByEmailIgnoreCase(OWNER).orElseThrow();
        int balance = user.getCoins();
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.inbox").isEmpty());
        when(clock.instant()).thenReturn(START);
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.inbox.length()").value(1));
        var id = mail.findByUserIdOrderByIdDesc(user.getId()).get(0).getId();
        when(clock.instant()).thenReturn(END);
        mvc.perform(post("/api/v1/economy/mail/" + id + "/claim").header("Authorization", owner))
                .andExpect(status().isBadRequest());
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.inbox").isEmpty())
                .andExpect(jsonPath("$.data.coins").value(balance));
        String late = login("late@example.com");
        mvc.perform(get(SUMMARY).header("Authorization", late))
                .andExpect(jsonPath("$.data.inbox").isEmpty());
    }
}
