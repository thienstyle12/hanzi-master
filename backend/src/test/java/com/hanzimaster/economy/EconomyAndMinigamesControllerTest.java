package com.hanzimaster.economy;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.curriculum.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

import static org.hamcrest.Matchers.greaterThan;
import static org.hamcrest.Matchers.hasItem;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class EconomyAndMinigamesControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private HanziCharacterRepository hanziCharacterRepository;

    @Autowired
    private VocabularyRepository vocabularyRepository;

    @Autowired
    private UserRepository userRepository;

    private Lesson lesson1;
    private Lesson lesson6;
    private Lesson lesson7;
    private Lesson hsk2Lesson6;
    private Lesson hsk2Lesson7;

    @BeforeEach
    void setUp() {
        Course course = new Course();
        course.setCode("HANYU_1A");
        course.setTitle("HSK 1 Chuẩn 3.0 Test");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson1 = new Lesson();
        lesson1.setCourse(course);
        lesson1.setLessonNumber(1);
        lesson1.setOrderIndex(1);
        lesson1.setTitle("Bài 1");
        lesson1.setLessonType(LessonType.PHONETICS);
        lesson1 = lessonRepository.save(lesson1);

        lesson6 = new Lesson();
        lesson6.setCourse(course);
        lesson6.setLessonNumber(6);
        lesson6.setOrderIndex(6);
        lesson6.setTitle("Bài 6");
        lesson6.setLessonType(LessonType.STANDARD);
        lesson6 = lessonRepository.save(lesson6);

        lesson7 = new Lesson();
        lesson7.setCourse(course);
        lesson7.setLessonNumber(7);
        lesson7.setOrderIndex(7);
        lesson7.setTitle("Bài 7");
        lesson7.setLessonType(LessonType.STANDARD);
        lesson7 = lessonRepository.save(lesson7);

        Course hsk2 = new Course();
        hsk2.setCode("HSK2_V3");
        hsk2.setTitle("HSK 2 Chuẩn 3.0 Test");
        hsk2.setOrderIndex(2);
        hsk2 = courseRepository.save(hsk2);

        hsk2Lesson6 = new Lesson();
        hsk2Lesson6.setCourse(hsk2);
        hsk2Lesson6.setLessonNumber(6);
        hsk2Lesson6.setOrderIndex(6);
        hsk2Lesson6.setTitle("HSK 2 Bài 6");
        hsk2Lesson6.setLessonType(LessonType.STANDARD);
        hsk2Lesson6 = lessonRepository.save(hsk2Lesson6);

        hsk2Lesson7 = new Lesson();
        hsk2Lesson7.setCourse(hsk2);
        hsk2Lesson7.setLessonNumber(7);
        hsk2Lesson7.setOrderIndex(7);
        hsk2Lesson7.setTitle("HSK 2 Bài 7");
        hsk2Lesson7.setLessonType(LessonType.STANDARD);
        hsk2Lesson7 = lessonRepository.save(hsk2Lesson7);

        String[] chars = {"你", "好", "我", "是", "人"};
        String[] pinyins = {"nǐ", "hǎo", "wǒ", "shì", "rén"};
        String[] meanings = {"bạn", "tốt", "tôi", "là", "người"};

        for (int i = 0; i < chars.length; i++) {
            HanziCharacter hz = new HanziCharacter();
            hz.setCharValue(chars[i]);
            hz.setPinyinDefault(pinyins[i]);
            hz.setRadical("亻");
            hz.setStrokeCount(5 + i);
            hz.setMeaningVi(meanings[i]);
            hz.setConfusableChars(List.of());
            hz.setFirstLesson(lesson1);
            hanziCharacterRepository.save(hz);

            Vocabulary vocab = new Vocabulary();
            vocab.setLesson(lesson1);
            vocab.setSimplified(chars[i]);
            vocab.setPinyin(pinyins[i]);
            vocab.setMeaningVi(meanings[i]);
            vocab.setOrderIndex(i + 1);
            vocabularyRepository.save(vocab);
        }
    }

    private String registerUserAndGetToken(String email) throws Exception {
        MvcResult res = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", email,
                                "password", "HolyyTest123",
                                "displayName", "Holyy Player"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        return objectMapper.readTree(res.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void walletSummaryDailyLoginAndLessonUnlockRules() throws Exception {
        String email = "economy_user@example.com";
        String token = registerUserAndGetToken(email);

        // Initial summary: 60 Xu, 3 bait, daily login claimable
        mockMvc.perform(get("/api/v1/economy/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(60))
                .andExpect(jsonPath("$.data.fishingBait").value(3))
                .andExpect(jsonPath("$.data.freeLessonLimit").value(5))
                .andExpect(jsonPath("$.data.lessonUnlockCost").value(100));

        // Claim DAILY_LOGIN -> +30 Xu = 90 Xu
        mockMvc.perform(post("/api/v1/economy/quests/DAILY_LOGIN/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(90))
                .andExpect(jsonPath("$.data.completedQuestCount").value(1))
                .andExpect(jsonPath("$.data.totalQuestCount").value(5));

        // Claim MILESTONE_1 (unlocked by DAILY_LOGIN) -> +10 Xu = 100 Xu, duplicate fails
        mockMvc.perform(post("/api/v1/economy/milestones/MILESTONE_1/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(100));

        mockMvc.perform(post("/api/v1/economy/milestones/MILESTONE_1/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Claim weekly check-in Day 1 -> +10 Xu = 110 Xu, duplicate fails
        mockMvc.perform(post("/api/v1/economy/weekly-checkin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(110))
                .andExpect(jsonPath("$.data.weeklyCheckin.checkedInToday").value(true))
                .andExpect(jsonPath("$.data.weeklyCheckin.currentDay").value(1));

        mockMvc.perform(post("/api/v1/economy/weekly-checkin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Free lesson (lesson 1) costs 0 Xu
        mockMvc.perform(post("/api/v1/economy/lessons/" + lesson1.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(0))
                .andExpect(jsonPath("$.data.remainingCoins").value(110));

        // Lesson 6 costs 100 Xu -> reset coins to 90 to assert insufficient-coin 400 error
        User lowBalance = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        lowBalance.setCoins(90);
        userRepository.save(lowBalance);

        // Lesson 6 costs 100 Xu -> fails with 400 when user has 90 Xu
        mockMvc.perform(post("/api/v1/economy/lessons/" + lesson6.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));

        // Credit user coins to 700 and unlock HSK1 Lesson 6 (100), HSK1 Lesson 7 (110), HSK2 Lesson 6 (200), HSK2 Lesson 7 (220)
        User user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        user.setCoins(150);
        userRepository.save(user);

        // HSK2 Lesson 6 needs 200 Xu -> fails with 400 when user has 150 Xu
        mockMvc.perform(post("/api/v1/economy/lessons/" + hsk2Lesson6.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));

        user.setCoins(700);
        userRepository.save(user);

        mockMvc.perform(post("/api/v1/economy/lessons/" + lesson6.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(100))
                .andExpect(jsonPath("$.data.remainingCoins").value(600));

        mockMvc.perform(post("/api/v1/economy/lessons/" + lesson7.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(110))
                .andExpect(jsonPath("$.data.remainingCoins").value(490));

        mockMvc.perform(post("/api/v1/economy/lessons/" + hsk2Lesson6.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(200))
                .andExpect(jsonPath("$.data.remainingCoins").value(290));

        mockMvc.perform(post("/api/v1/economy/lessons/" + hsk2Lesson7.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(220))
                .andExpect(jsonPath("$.data.remainingCoins").value(70));

        mockMvc.perform(get("/api/v1/economy/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlockedLessonIds", hasItem(lesson6.getId().intValue())))
                .andExpect(jsonPath("$.data.unlockedLessonIds", hasItem(hsk2Lesson7.getId().intValue())));
    }

    @Test
    void fishingBaitProtectionCatchSellAndArcheryFlow() throws Exception {
        String token = registerUserAndGetToken("fisher_archer@example.com");

        // Buy 2 baits -> costs 20 Xu (60 -> 40 coins, 3 -> 5 bait)
        mockMvc.perform(post("/api/v1/games/fishing/buy-bait")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("quantity", 2))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.quantityBought").value(2))
                .andExpect(jsonPath("$.data.totalCost").value(20))
                .andExpect(jsonPath("$.data.coins").value(40))
                .andExpect(jsonPath("$.data.fishingBait").value(5));

        // Start challenge then fail/cancel -> must NOT deduct bait (stays 5)
        MvcResult failStartRes = mockMvc.perform(post("/api/v1/games/fishing/challenge?hskLevel=HSK1")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.challengeId").isNotEmpty())
                .andReturn();
        JsonNode challengeData = objectMapper.readTree(failStartRes.getResponse().getContentAsString()).path("data");
        String failedChallengeId = challengeData.path("challengeId").asText();
        String challengeType = challengeData.path("type").asText();
        int timeLimitSeconds = challengeData.path("timeLimitSeconds").asInt();
        int expectedTimeLimit = switch (challengeType) {
            case "TRANSLATE_ZH_VI", "TRANSLATE_VI_ZH" -> 10;
            case "CLOZE" -> 15;
            case "REORDER" -> challengeData.path("reorderTokens").size() >= 6 ? 25 : 20;
            case "BLIND_WRITE" -> {
                String targetChar = challengeData.path("targetChar").asText("");
                yield Math.max(1, targetChar.codePointCount(0, targetChar.length())) * 20;
            }
            default -> throw new AssertionError("Unexpected challenge type: " + challengeType);
        };
        assertEquals(expectedTimeLimit, timeLimitSeconds);

        mockMvc.perform(post("/api/v1/games/fishing/catch")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "challengeId", failedChallengeId,
                                "success", false
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(false))
                .andExpect(jsonPath("$.data.baitRemaining").value(5));

        // Start another challenge and succeed -> deducts 1 bait (5 -> 4), catches a fish
        MvcResult winStartRes = mockMvc.perform(post("/api/v1/games/fishing/challenge?hskLevel=HSK1")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        String winChallengeId = objectMapper.readTree(winStartRes.getResponse().getContentAsString())
                .path("data").path("challengeId").asText();

        MvcResult catchRes = mockMvc.perform(post("/api/v1/games/fishing/catch")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "challengeId", winChallengeId,
                                "success", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(true))
                .andExpect(jsonPath("$.data.baitRemaining").value(4))
                .andExpect(jsonPath("$.data.newDiscovery").value(true))
                .andExpect(jsonPath("$.data.fish.sellPrice", greaterThan(0)))
                .andReturn();

        JsonNode caughtFish = objectMapper.readTree(catchRes.getResponse().getContentAsString())
                .path("data").path("fish");
        int expectedSellPrice = caughtFish.path("sellPrice").asInt();

        // Sell all fish -> earns exact sellPrice
        mockMvc.perform(post("/api/v1/games/fishing/sell")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("sellAll", true))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.soldCount").value(1))
                .andExpect(jsonPath("$.data.coinsEarned").value(expectedSellPrice))
                .andExpect(jsonPath("$.data.coins").value(40 + expectedSellPrice));

        // Archery hit tier 0 (+3 Xu) and tier 4 (+7 Xu)
        mockMvc.perform(post("/api/v1/games/archery/hit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("tierIndex", 0))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coinsEarned").value(3))
                .andExpect(jsonPath("$.data.coins").value(40 + expectedSellPrice + 3));

        mockMvc.perform(post("/api/v1/games/archery/hit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("tierIndex", 4))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coinsEarned").value(7))
                .andExpect(jsonPath("$.data.coins").value(40 + expectedSellPrice + 10));
    }
}
