package com.hanzimaster.economy;

import com.hanzimaster.auth.GoogleLoginSupport;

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
class EconomyAndMinigamesControllerTest extends GoogleLoginSupport {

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

    @Autowired
    private EconomyService economy;

    @Test
    void dailyChestsAndWheelProgress() throws Exception {
        String email = "chests@example.com";
        registerUserAndGetToken(email);
        User user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        user.setCoins(500);
        var single = economy.spinLuckyWheel(email);
        assertEquals(1, single.summary().dailyQuests().stream()
                .filter(q -> q.questCode().equals(EconomyService.QUEST_WHEEL_10)).findFirst().orElseThrow().progress());
        assertEquals(2, economy.spinLuckyWheelTen(email).summary().completedQuestCount());
        economy.incrementQuestProgress(user, EconomyService.QUEST_FINAL_BOSS, 1);
        int bait = user.getFishingBait();
        assertEquals(bait + 2, economy.claimMilestone(email, "MILESTONE_3").fishingBait());
        org.junit.jupiter.api.Assertions.assertThrows(IllegalArgumentException.class,
                () -> economy.claimMilestone(email, "MILESTONE_5"));
        economy.incrementQuestProgress(user, EconomyService.QUEST_ARCHERY_HIT_10, 10);
        economy.incrementQuestProgress(user, EconomyService.QUEST_FISHING_CATCH_3, 3);
        int tickets = user.getDungeonTickets();
        economy.claimMilestone(email, "MILESTONE_5");
        assertEquals(tickets + 1, user.getDungeonTickets());
        economy.incrementQuestProgress(user, EconomyService.QUEST_STUDY_REVIEW_5, 5);
        economy.incrementQuestProgress(user, EconomyService.QUEST_STUDY_VOCAB_5, 5);
        int keys = user.getSkinKeys();
        assertEquals(keys + 1, economy.claimMilestone(email, "MILESTONE_7").skinKeys());
        org.junit.jupiter.api.Assertions.assertThrows(IllegalArgumentException.class,
                () -> economy.claimMilestone(email, "MILESTONE_7"));
    }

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
        MvcResult res = mockMvc.perform(googleLogin(email, "Holyy Player"))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(res.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void walletSummaryDailyLoginAndLessonUnlockRules() throws Exception {
        String email = "economy_user@example.com";
        String token = registerUserAndGetToken(email);

        // Initial summary: 60 Xu, 3 bait, baitPrice=20, luckyWheel unspun, archery cap=100
        mockMvc.perform(get("/api/v1/economy/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(60))
                .andExpect(jsonPath("$.data.fishingBait").value(3))
                .andExpect(jsonPath("$.data.baitPrice").value(20))
                .andExpect(jsonPath("$.data.freeLessonLimit").value(5))
                .andExpect(jsonPath("$.data.lessonUnlockCost").value(100))
                .andExpect(jsonPath("$.data.luckyWheel.spunToday").value(false))
                .andExpect(jsonPath("$.data.luckyWheel.extraSpinCost").value(30))
                .andExpect(jsonPath("$.data.luckyWheel.slices.length()").value(11))
                .andExpect(jsonPath("$.data.archeryDailyEarned").value(0))
                .andExpect(jsonPath("$.data.archeryDailyCap").value(100));

        // Claim DAILY_LOGIN -> +10 Xu = 70 Xu
        mockMvc.perform(post("/api/v1/economy/quests/DAILY_LOGIN/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(70))
                .andExpect(jsonPath("$.data.completedQuestCount").value(1))
                .andExpect(jsonPath("$.data.totalQuestCount").value(7));

        // Claim MILESTONE_1 (unlocked by DAILY_LOGIN) -> +10 Xu = 80 Xu, duplicate fails
        mockMvc.perform(post("/api/v1/economy/milestones/MILESTONE_1/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(80));

        mockMvc.perform(post("/api/v1/economy/milestones/MILESTONE_1/claim")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Claim weekly check-in Day 1 -> +5 Xu = 85 Xu, duplicate fails
        mockMvc.perform(post("/api/v1/economy/weekly-checkin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(85))
                .andExpect(jsonPath("$.data.weeklyCheckin.checkedInToday").value(true))
                .andExpect(jsonPath("$.data.weeklyCheckin.currentDay").value(1));

        mockMvc.perform(post("/api/v1/economy/weekly-checkin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Spin Lucky Wheel 1st time free -> costPaid=0; 2nd time costs 30 Xu; fails when coins < 30
        MvcResult wheelRes = mockMvc.perform(post("/api/v1/economy/wheel/spin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.freeSpin").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(0))
                .andExpect(jsonPath("$.data.summary.luckyWheel.spunToday").value(true))
                .andReturn();
        JsonNode wheelData = objectMapper.readTree(wheelRes.getResponse().getContentAsString()).path("data");
        String rewardType = wheelData.path("rewardType").asText();
        int rewardAmount = wheelData.path("amount").asInt();
        int coinsAfterSpin1 = wheelData.path("coins").asInt();
        int baitAfterSpin1 = wheelData.path("fishingBait").asInt();
        int potionsAfterSpin1 = wheelData.path("luckPotions").asInt();
        if ("COIN".equals(rewardType)) {
            assertEquals(85 + rewardAmount, coinsAfterSpin1);
        } else if ("CHALKBOARD".equals(rewardType)) {
            assertEquals(true, wheelData.at("/summary/chalkboardOwned").asBoolean());
        } else if ("LUCK_POTION".equals(rewardType)) {
            assertEquals(rewardAmount, potionsAfterSpin1);
        } else {
            assertEquals("BAIT", rewardType);
            assertEquals(3 + rewardAmount, baitAfterSpin1);
        }

        MvcResult wheelRes2 = mockMvc.perform(post("/api/v1/economy/wheel/spin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.freeSpin").value(false))
                .andExpect(jsonPath("$.data.costPaid").value(30))
                .andReturn();
        JsonNode wheelData2 = objectMapper.readTree(wheelRes2.getResponse().getContentAsString()).path("data");
        String rewardType2 = wheelData2.path("rewardType").asText();
        int rewardAmount2 = wheelData2.path("amount").asInt();
        if ("COIN".equals(rewardType2)) {
            assertEquals(coinsAfterSpin1 - 30 + rewardAmount2, wheelData2.path("coins").asInt());
        } else if ("CHALKBOARD".equals(rewardType2)) {
            assertEquals(true, wheelData2.at("/summary/chalkboardOwned").asBoolean());
        } else if ("LUCK_POTION".equals(rewardType2)) {
            assertEquals(coinsAfterSpin1 - 30, wheelData2.path("coins").asInt());
            assertEquals(potionsAfterSpin1 + rewardAmount2, wheelData2.path("luckPotions").asInt());
        } else {
            assertEquals("BAIT", rewardType2);
            assertEquals(coinsAfterSpin1 - 30, wheelData2.path("coins").asInt());
            assertEquals(baitAfterSpin1 + rewardAmount2, wheelData2.path("fishingBait").asInt());
        }

        User wheelBrokeUser = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        wheelBrokeUser.setCoins(20);
        userRepository.save(wheelBrokeUser);

        mockMvc.perform(post("/api/v1/economy/wheel/spin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Free lesson (lesson 1) costs 0 Xu
        mockMvc.perform(post("/api/v1/economy/lessons/" + lesson1.getId() + "/unlock")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.unlocked").value(true))
                .andExpect(jsonPath("$.data.costPaid").value(0));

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
    void premiumBaitHasItsOwnStockPriceAndLimit() throws Exception {
        String auth = "Bearer " + registerUserAndGetToken("bait_shop@example.com");
        String url = "/api/v1/games/fishing/buy-bait";
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"quantity\":1,\"premium\":true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalCost").value(50))
                .andExpect(jsonPath("$.data.coins").value(10))
                .andExpect(jsonPath("$.data.fishingBait").value(3))
                .andExpect(jsonPath("$.data.premiumBait").value(1));
        for (int quantity : new int[]{0, 1, 100}) {
            mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of("quantity", quantity, "premium", true))))
                    .andExpect(status().isBadRequest());
        }
        mockMvc.perform(get("/api/v1/games/fishing/state").header("Authorization", auth))
                .andExpect(jsonPath("$.data.coins").value(10))
                .andExpect(jsonPath("$.data.premiumBait").value(1))
                .andExpect(jsonPath("$.data.premiumBaitPrice").value(50))
                .andExpect(jsonPath("$.data.luckyPremiumRates.mythic").value(75));

        User user = userRepository.findByEmailIgnoreCase("bait_shop@example.com").orElseThrow();
        user.setCoins(5000);
        userRepository.save(user);
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"quantity\":100,\"premium\":true}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"quantity\":99,\"premium\":true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coins").value(50))
                .andExpect(jsonPath("$.data.premiumBait").value(100));
    }

    @Test
    void onlyCreaturesHaveLengthAndShinyVariants() {
        for (var spec : FishCatalog.all()) {
            if (FishCatalog.isItem(spec.code())) {
                assertEquals(null, FishCatalog.rollLengthCm(spec));
                assertEquals(false, FishCatalog.rollShiny(spec));
                assertEquals(0, FishCatalog.shinySellPrice(spec));
            } else {
                assertEquals(true, FishCatalog.rollLengthCm(spec) > 0);
                assertEquals(spec.sellPrice() * 3, FishCatalog.shinySellPrice(spec));
            }
        }
    }

    @Test
    void tenSpinsChargeUpfrontAndApplyAllRewards() throws Exception {
        String email = "wheel10@example.com";
        String auth = "Bearer " + registerUserAndGetToken(email);
        var user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        String url = "/api/v1/economy/wheel/spin-ten";
        user.setCoins(269);
        userRepository.save(user);
        mockMvc.perform(post(url).header("Authorization", auth)).andExpect(status().isBadRequest());
        assertEquals(269, user.getCoins());
        for (int cost : List.of(270, 300)) {
            int bait = user.getFishingBait();
            int potions = user.getLuckPotions();
            user.setCoins(cost);
            userRepository.save(user);
            var result = mockMvc.perform(post(url).header("Authorization", auth))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.rewards.length()").value(10))
                    .andExpect(jsonPath("$.data.freeSpin").value(cost == 270))
                    .andExpect(jsonPath("$.data.costPaid").value(cost)).andReturn();
            var data = objectMapper.readTree(result.getResponse().getContentAsString()).path("data");
            int coins = 0;
            for (var prize : data.path("rewards")) {
                int amount = prize.path("amount").asInt();
                switch (prize.path("rewardType").asText()) {
                    case "COIN" -> coins += amount;
                    case "BAIT" -> bait += amount;
                    case "LUCK_POTION" -> potions += amount;
                    case "CHALKBOARD" -> assertEquals(true, data.at("/summary/chalkboardOwned").asBoolean());
                    default -> throw new AssertionError(prize);
                }
            }
            assertEquals(coins, data.at("/summary/coins").asInt());
            assertEquals(bait, data.at("/summary/fishingBait").asInt());
            assertEquals(potions, data.at("/summary/luckPotions").asInt());
        }
    }

    @Test
    void chalkboardRequiresUnlockAndCanBeToggled(@Autowired EconomyService service) throws Exception {
        String email = "chalkboard@example.com";
        String auth = "Bearer " + registerUserAndGetToken(email);
        String url = "/api/v1/economy/chalkboard";
        mockMvc.perform(post(url).param("active", "true").header("Authorization", auth))
                .andExpect(status().isBadRequest());
        User user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        service.grantWheelPrize(user, EconomyService.wheelPrize(999, false));
        assertEquals(false, user.isChalkboardActive());
        for (boolean active : List.of(true, false)) {
            mockMvc.perform(post(url).param("active", String.valueOf(active)).header("Authorization", auth))
                    .andExpect(status().isOk());
            mockMvc.perform(get("/api/v1/economy/summary").header("Authorization", auth))
                    .andExpect(jsonPath("$.data.chalkboardOwned").value(true))
                    .andExpect(jsonPath("$.data.chalkboardActive").value(active))
                    .andExpect(jsonPath("$.data.luckyWheel.slices.length()").value(10));
        }
    }

    @Test
    void wheelTicketsMatchAllPrizes() {
        int[] counts = new int[11];
        int[] ownedCounts = new int[10];
        for (int ticket = 0; ticket < 1000; ticket++) {
            counts[EconomyService.wheelPrize(ticket, false).index()]++;
            ownedCounts[EconomyService.wheelPrize(ticket, true).index()]++;
        }
        org.junit.jupiter.api.Assertions.assertArrayEquals(new int[]{300, 220, 160, 110, 80, 50, 50, 24, 5, 1}, ownedCounts);
        org.junit.jupiter.api.Assertions.assertArrayEquals(new int[]{295, 220, 160, 110, 80, 50, 50, 24, 5, 1, 5}, counts);
        assertEquals(300, EconomyService.wheelPrize(993, false).amount());
        assertEquals(999, EconomyService.wheelPrize(994, false).amount());
        assertEquals(999, EconomyService.wheelPrize(999, true).amount());
    }

    @Test
    void quickSaleOnlySellsSelectedRaritiesAndProtectsShinyByDefault() throws Exception {
        String email = "quick_sale@example.com";
        String auth = "Bearer " + registerUserAndGetToken(email);
        User user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        for (String code : List.of("RUBBER_DUCK", "SQUID_MINI", "KOI_LOTUS")) {
            UserFishingInventory row = new UserFishingInventory();
            row.setUser(user);
            row.setFishCode(code);
            row.setQuantity(2);
            row.setTotalCaught(2);
            if (code.equals("SQUID_MINI")) {
                row.setShinyQuantity(1);
                row.setShinyTotalCaught(1);
            }
            fishingInventoryRepository.save(row);
        }
        String url = "/api/v1/games/fishing/sell";
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"rarities\":[],\"sellAll\":true}"))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"rarities\":[\"JUNK\",\"COMMON\"]}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.soldCount").value(4))
                .andExpect(jsonPath("$.data.coinsEarned").value(72))
                .andExpect(jsonPath("$.data.coins").value(132));
        mockMvc.perform(post(url).header("Authorization", auth).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"rarities\":[\"COMMON\"],\"includeShiny\":true}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.soldCount").value(1))
                .andExpect(jsonPath("$.data.coins").value(210));
        assertEquals(2, fishingInventoryRepository.findByUserIdAndFishCode(user.getId(), "KOI_LOTUS").orElseThrow().getQuantity());
    }

    @Test
    void allFishingRollsMatchTheFourDistributions() {
        verifyRates(false, false, 5500, 3000, 1000, 490, 10);
        verifyRates(true, false, 5015, 2735, 1500, 700, 50);
        verifyRates(false, true, 5015, 2735, 1500, 735, 15);
        verifyRates(true, true, 4287, 2338, 2250, 1050, 75);
    }

    private void verifyRates(boolean premium, boolean lucky, int... expected) {
        FishCatalog.Rates rates = FishCatalog.rates(premium, lucky);
        int[] counts = new int[FishCatalog.FishRarity.values().length];
        for (int roll = 0; roll < FishCatalog.ROLL_SIZE; roll++) {
            counts[rates.pick(roll).ordinal()]++;
        }
        org.junit.jupiter.api.Assertions.assertArrayEquals(expected, counts);
    }

    @Test
    void fishingBaitProtectionCatchSellAndArcheryFlow() throws Exception {
        String token = registerUserAndGetToken("fisher_archer@example.com");

        // Buy 2 baits -> costs 40 Xu (20 Xu/bait: 60 -> 20 coins, 3 -> 5 bait)
        mockMvc.perform(post("/api/v1/games/fishing/buy-bait")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("quantity", 2))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.quantityBought").value(2))
                .andExpect(jsonPath("$.data.totalCost").value(40))
                .andExpect(jsonPath("$.data.coins").value(20))
                .andExpect(jsonPath("$.data.fishingBait").value(5));

        // Verify 144 catches (36 per zone)
        MvcResult stateRes = mockMvc.perform(get("/api/v1/games/fishing/state")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.catalog.length()").value(144))
                .andReturn();
        JsonNode catalogNode = objectMapper.readTree(stateRes.getResponse().getContentAsString()).path("data").path("catalog");
        long hsk1Count = java.util.stream.StreamSupport.stream(catalogNode.spliterator(), false)
                .filter(n -> "HSK1".equals(n.path("zoneCode").asText())).count();
        long hsk2Count = java.util.stream.StreamSupport.stream(catalogNode.spliterator(), false)
                .filter(n -> "HSK2".equals(n.path("zoneCode").asText())).count();
        long hsk3Count = java.util.stream.StreamSupport.stream(catalogNode.spliterator(), false)
                .filter(n -> "HSK3".equals(n.path("zoneCode").asText())).count();
        assertEquals(36, hsk1Count);
        assertEquals(36, hsk2Count);
        assertEquals(36, hsk3Count);

        // Start challenge then fail/cancel -> MUST deduct 1 bait (5 -> 4)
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
                .andExpect(jsonPath("$.data.baitRemaining").value(4));

        // Miss timing / fish steals bait -> deducts 1 bait (4 -> 3)
        mockMvc.perform(post("/api/v1/games/fishing/miss")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(false))
                .andExpect(jsonPath("$.data.baitRemaining").value(3));

        // Start another challenge in HSK1 and succeed -> deducts 1 bait (3 -> 2), catches HSK1 fish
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
                .andExpect(jsonPath("$.data.baitRemaining").value(2))
                .andExpect(jsonPath("$.data.newDiscovery").value(true))
                .andExpect(jsonPath("$.data.catchId").isNumber())
                .andExpect(jsonPath("$.data.fish.zoneCode").value("HSK1"))
                .andExpect(jsonPath("$.data.fish.sellPrice", greaterThan(0)))
                .andReturn();

        JsonNode caughtFish = objectMapper.readTree(catchRes.getResponse().getContentAsString())
                .path("data").path("fish");
        JsonNode caught = objectMapper.readTree(catchRes.getResponse().getContentAsString()).path("data");
        boolean isItem = FishCatalog.isItem(caughtFish.path("code").asText());
        assertEquals(!isItem, caught.path("caughtLengthCm").isNumber());
        if (isItem) assertEquals(false, caught.path("shiny").asBoolean());
        mockMvc.perform(get("/api/v1/games/fishing/catches/" + caughtFish.path("code").asText())
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].id").value(caught.path("catchId").asLong()))
                .andExpect(jsonPath("$.data[0].lengthCm").value(isItem ? (Object) null : caught.path("caughtLengthCm").asInt()));
        int expectedSellPrice = caughtFish.path("sellPrice").asInt();

        // Catch in HSK2 zone (2 -> 1) and HSK3 zone (1 -> 0) and verify zone-specific fish
        MvcResult hsk2StartRes = mockMvc.perform(post("/api/v1/games/fishing/challenge?hskLevel=HSK2")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        String hsk2ChallengeId = objectMapper.readTree(hsk2StartRes.getResponse().getContentAsString())
                .path("data").path("challengeId").asText();
        MvcResult hsk2CatchRes = mockMvc.perform(post("/api/v1/games/fishing/catch")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "challengeId", hsk2ChallengeId,
                                "success", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(true))
                .andExpect(jsonPath("$.data.baitRemaining").value(1))
                .andExpect(jsonPath("$.data.fish.zoneCode").value("HSK2"))
                .andReturn();
        int hsk2Price = objectMapper.readTree(hsk2CatchRes.getResponse().getContentAsString())
                .path("data").path("fish").path("sellPrice").asInt();

        MvcResult hsk3StartRes = mockMvc.perform(post("/api/v1/games/fishing/challenge?hskLevel=HSK3")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        String hsk3ChallengeId = objectMapper.readTree(hsk3StartRes.getResponse().getContentAsString())
                .path("data").path("challengeId").asText();
        MvcResult hsk3CatchRes = mockMvc.perform(post("/api/v1/games/fishing/catch")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "challengeId", hsk3ChallengeId,
                                "success", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(true))
                .andExpect(jsonPath("$.data.baitRemaining").value(0))
                .andExpect(jsonPath("$.data.fish.zoneCode").value("HSK3"))
                .andReturn();
        int hsk3Price = objectMapper.readTree(hsk3CatchRes.getResponse().getContentAsString())
                .path("data").path("fish").path("sellPrice").asInt();

        int totalFishCoins = expectedSellPrice + hsk2Price + hsk3Price;

        // Sell all fish -> earns exact total sellPrice
        mockMvc.perform(post("/api/v1/games/fishing/sell")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("sellAll", true))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.soldCount").value(3))
                .andExpect(jsonPath("$.data.coinsEarned").value(totalFishCoins))
                .andExpect(jsonPath("$.data.coins").value(20 + 3 * 30 + totalFishCoins));

        // Archery hit tier 0 (+3 Xu) and tier 4 (+7 Xu), total 10/100 Xu today
        mockMvc.perform(post("/api/v1/games/archery/hit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("tierIndex", 0))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coinsEarned").value(3))
                .andExpect(jsonPath("$.data.dailyCoinsEarned").value(3))
                .andExpect(jsonPath("$.data.dailyCoinCap").value(100))
                .andExpect(jsonPath("$.data.coins").value(20 + 3 * 30 + totalFishCoins + 3));

        mockMvc.perform(post("/api/v1/games/archery/hit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("tierIndex", 4))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coinsEarned").value(7))
                .andExpect(jsonPath("$.data.dailyCoinsEarned").value(10))
                .andExpect(jsonPath("$.data.coins").value(20 + 3 * 30 + totalFishCoins + 10));

        // 9 more hits at tier 7 (+10 Xu each) reach 100 Xu/day cap; subsequent hits still allowed with 0 Xu earned
        for (int i = 0; i < 9; i++) {
            mockMvc.perform(post("/api/v1/games/archery/hit")
                            .header("Authorization", "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of("tierIndex", 7))))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.coinsEarned").value(10));
        }

        mockMvc.perform(post("/api/v1/games/archery/hit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("tierIndex", 7))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coinsEarned").value(0))
                .andExpect(jsonPath("$.data.dailyCoinsEarned").value(100))
                .andExpect(jsonPath("$.data.dailyCoinCap").value(100))
                .andExpect(jsonPath("$.data.coins").value(20 + 3 * 30 + totalFishCoins + 100));
    }

    @Autowired
    private UserFishingInventoryRepository fishingInventoryRepository;

    @Test
    void luckPotionActivationAndShinyFishSellFlow() throws Exception {
        String email = "shiny_potion@example.com";
        String token = registerUserAndGetToken(email);

        // Cannot use potion with 0 potions
        mockMvc.perform(post("/api/v1/games/fishing/use-luck-potion")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest());

        // Each potion lasts 15 minutes. Allow for elapsed time between requests.
        int duration = 15 * 60;
        User user = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        user.setLuckPotions(2);
        userRepository.save(user);

        MvcResult use1 = mockMvc.perform(post("/api/v1/games/fishing/use-luck-potion")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.luckPotions").value(1))
                .andReturn();
        long rem1 = objectMapper.readTree(use1.getResponse().getContentAsString())
                .path("data").path("luckBuffRemainingSeconds").asLong();
        org.junit.jupiter.api.Assertions.assertTrue(rem1 > duration - 10 && rem1 <= duration);

        // Reflected in summary and fishing state
        mockMvc.perform(get("/api/v1/economy/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.luckPotions").value(1))
                .andExpect(jsonPath("$.data.luckBuffRemainingSeconds", greaterThan(duration - 10)));

        mockMvc.perform(get("/api/v1/games/fishing/state")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.luckPotions").value(1))
                .andExpect(jsonPath("$.data.luckBuffRemainingSeconds", greaterThan(duration - 10)));

        // The second potion extends the active effect by another full duration.
        MvcResult use2 = mockMvc.perform(post("/api/v1/games/fishing/use-luck-potion")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.luckPotions").value(0))
                .andReturn();
        long rem2 = objectMapper.readTree(use2.getResponse().getContentAsString())
                .path("data").path("luckBuffRemainingSeconds").asLong();
        org.junit.jupiter.api.Assertions.assertTrue(rem2 > rem1 + duration - 10 && rem2 <= 2L * duration);

        // Seed 1 Shiny KOI_LOTUS (sellPrice=55 -> Shiny=165) and verify Shiny sell flow
        UserFishingInventory inv = new UserFishingInventory();
        inv.setUser(user);
        inv.setFishCode("KOI_LOTUS");
        inv.setQuantity(0);
        inv.setTotalCaught(1);
        inv.setShinyQuantity(1);
        inv.setShinyTotalCaught(1);
        inv.setMinLengthCm(90);
        inv.setMaxLengthCm(90);
        fishingInventoryRepository.save(inv);

        mockMvc.perform(post("/api/v1/games/fishing/sell")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "fishCode", "KOI_LOTUS",
                                "quantity", 1,
                                "shiny", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.soldCount").value(1))
                .andExpect(jsonPath("$.data.coinsEarned").value(165))
                .andExpect(jsonPath("$.data.coins").value(60 + 165));

        // Verify boosted roll helper returns valid zone species
        FishCatalog.FishSpec boostedRoll = FishCatalog.rollRandomFish("HSK1", false, true);
        assertEquals("HSK1", boostedRoll.zoneCode());
    }
}
