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
    private static final Instant JAN_1 = Instant.parse("2026-12-31T17:00:00Z");
    private static final Instant JAN_4 = Instant.parse("2027-01-03T17:00:00Z");
    private static final String SUMMARY = "/api/v1/economy/summary";
    private static final String OWNER = "mail-owner@example.com";

    private String login(String email) throws Exception {
        var response = mvc.perform(googleLogin(email, "Holyy"))
                .andExpect(status().isOk()).andReturn().getResponse();
        return "Bearer " + json.readTree(response.getContentAsString()).path("data").path("accessToken").asText();
    }

    @Test
    void newYearBundleIsPreviewedThenCreditedOnceForTheWholeEvent() throws Exception {
        when(clock.instant()).thenReturn(JAN_1.minusMillis(1));
        String owner = login(OWNER);
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.inbox").isEmpty());
        when(clock.instant()).thenReturn(JAN_1);
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.inbox.length()").value(1))
                .andExpect(jsonPath("$.data.inbox[0].sentDate").value("2027-01-01"))
                .andExpect(jsonPath("$.data.inbox[0].rewardCoins").value(1000))
                .andExpect(jsonPath("$.data.inbox[0].items.fishingBait").value(10))
                .andExpect(jsonPath("$.data.inbox[0].items.premiumBait").value(1))
                .andExpect(jsonPath("$.data.inbox[0].items.luckPotions").value(1))
                .andExpect(jsonPath("$.data.inbox[0].items.dungeonTickets").value(1))
                .andExpect(jsonPath("$.data.inbox[0].items.skinKeys").value(1));

        when(clock.instant()).thenReturn(JAN_4.minusMillis(1));
        owner = login(OWNER);
        var user = users.findByEmailIgnoreCase(OWNER).orElseThrow();
        var inbox = mail.findByUserIdOrderByIdDesc(user.getId());
        assertEquals(1, inbox.size());
        assertEquals(JAN_4, inbox.get(0).getExpiresAt());
        String url = "/api/v1/economy/mail/" + inbox.get(0).getId() + "/claim";
        int coins = user.getCoins(), bait = user.getFishingBait(), premium = user.getPremiumBait();
        int luck = user.getLuckPotions(), tickets = user.getDungeonTickets(), keys = user.getSkinKeys();
        String other = login("other@example.com");
        mvc.perform(post(url).header("Authorization", other)).andExpect(status().isNotFound());
        mvc.perform(post(url).header("Authorization", owner))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.inbox[0].claimedAt").isNotEmpty())
                .andExpect(jsonPath("$.data.coins").value(coins + 1000));
        mvc.perform(post(url).header("Authorization", owner)).andExpect(status().isBadRequest());
        assertEquals(coins + 1000, user.getCoins());
        assertEquals(bait + 10, user.getFishingBait());
        assertEquals(premium + 1, user.getPremiumBait());
        assertEquals(luck + 1, user.getLuckPotions());
        assertEquals(tickets + 1, user.getDungeonTickets());
        assertEquals(keys + 1, user.getSkinKeys());
    }

    @Test
    void newAccountsGetTheSameDeadlineAtVietnamMidnight() throws Exception {
        when(clock.instant()).thenReturn(JAN_4.minusSeconds(60));
        String owner = login(OWNER);
        var user = users.findByEmailIgnoreCase(OWNER).orElseThrow();
        var gift = mail.findByUserIdOrderByIdDesc(user.getId()).get(0);
        assertEquals(JAN_4, gift.getExpiresAt());
        int balance = user.getCoins(), bait = user.getFishingBait();
        when(clock.instant()).thenReturn(JAN_4);
        mvc.perform(post("/api/v1/economy/mail/" + gift.getId() + "/claim").header("Authorization", owner))
                .andExpect(status().isBadRequest());
        mvc.perform(get(SUMMARY).header("Authorization", owner))
                .andExpect(jsonPath("$.data.inbox").isEmpty());
        assertEquals(balance, user.getCoins());
        assertEquals(bait, user.getFishingBait());
        String late = login("late@example.com");
        mvc.perform(get(SUMMARY).header("Authorization", late))
                .andExpect(jsonPath("$.data.inbox").isEmpty());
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
