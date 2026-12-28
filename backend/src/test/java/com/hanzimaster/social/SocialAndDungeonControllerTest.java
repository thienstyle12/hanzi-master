package com.hanzimaster.social;

import com.hanzimaster.auth.GoogleLoginSupport;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.economy.FishCatalog;
import com.hanzimaster.economy.UserFishingInventory;
import com.hanzimaster.economy.UserFishingInventoryRepository;
import com.hanzimaster.economy.UserFishingCatch;
import com.hanzimaster.economy.UserFishingCatchRepository;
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

import java.time.Instant;
import java.util.Map;

import static org.hamcrest.Matchers.greaterThan;
import static org.junit.jupiter.api.Assertions.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class SocialAndDungeonControllerTest extends GoogleLoginSupport {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private com.hanzimaster.dungeon.DungeonSessionRepository dungeonSessions;

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private UserFishingInventoryRepository fishingInventoryRepository;

    @Autowired
    private UserFishingCatchRepository fishingCatchRepository;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private HanziCharacterRepository hanziCharacterRepository;

    @Autowired
    private VocabularyRepository vocabularyRepository;

    @BeforeEach
    void setUp() {
        if (courseRepository.findByCode("HANYU_1A").isEmpty()) {
            Course course = new Course();
            course.setCode("HANYU_1A");
            course.setTitle("HSK 1 Test");
            course.setOrderIndex(1);
            course = courseRepository.save(course);

            Lesson lesson = new Lesson();
            lesson.setCourse(course);
            lesson.setLessonNumber(1);
            lesson.setOrderIndex(1);
            lesson.setTitle("Bài 1");
            lesson.setLessonType(LessonType.PHONETICS);
            lesson = lessonRepository.save(lesson);

            String[] chars = {"你", "好", "我", "是", "人"};
            String[] pinyins = {"nǐ", "hǎo", "wǒ", "shì", "rén"};
            String[] meanings = {"bạn", "tốt", "tôi", "là", "người"};
            for (int i = 0; i < chars.length; i++) {
                HanziCharacter h = new HanziCharacter();
                h.setCharValue(chars[i]);
                h.setPinyinDefault(pinyins[i]);
                h.setMeaningVi(meanings[i]);
                h.setStrokeCount(3 + i);
                h.setRadical("亻");
                h.setFirstLesson(lesson);
                hanziCharacterRepository.save(h);

                Vocabulary v = new Vocabulary();
                v.setLesson(lesson);
                v.setSimplified(chars[i]);
                v.setPinyin(pinyins[i]);
                v.setMeaningVi(meanings[i]);
                vocabularyRepository.save(v);
            }
        }
    }

    private String registerUser(String email, String displayName) throws Exception {
        MvcResult res = mockMvc.perform(googleLogin(email, displayName))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(res.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void skinRouletteCsgoEquipAndDynamicAquariumUpgradeFlow() throws Exception {
        String token = registerUser("skin_aqua@example.com", "Holyy Fan");
        User user = userRepository.findByEmailIgnoreCase("skin_aqua@example.com").orElseThrow();
        user.setSkinKeys(2);
        user.setCoins(16000);
        userRepository.save(user);

        // 1. Spin CS:GO roulette
        MvcResult spinRes = mockMvc.perform(post("/api/v1/social/skins/spin")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.remainingKeys").value(1))
                .andExpect(jsonPath("$.data.reelItems.length()").value(45))
                .andExpect(jsonPath("$.data.coins").value(16050))
                .andExpect(jsonPath("$.data.wonSkin.code").isNotEmpty())
                .andReturn();

        String wonCode = objectMapper.readTree(spinRes.getResponse().getContentAsString())
                .path("data").path("wonSkin").path("code").asText();

        // 2. Equip won skin as Avatar and verify /api/v1/auth/me reflects it
        mockMvc.perform(post("/api/v1/social/skins/equip")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("skinCode", wonCode))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.equippedSkinCode").value(wonCode));

        mockMvc.perform(get("/api/v1/auth/me")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.equippedSkinImageUrl").value(org.hamcrest.Matchers.endsWith(".svg")))
                .andExpect(jsonPath("$.data.equippedSkinCode").value(wonCode))
                .andExpect(jsonPath("$.data.skinKeys").value(1));

        // 2b. Rename display name via PATCH /api/v1/social/profile/name
        mockMvc.perform(patch("/api/v1/social/profile/name")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("displayName", "Tiểu Hồ Ly"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.user.displayName").value("Tiểu Hồ Ly"));

        // 3. Seed 1 large creature (220cm) and 4 items in inventory
        UserFishingInventory longFish = new UserFishingInventory();
        longFish.setUser(user);
        longFish.setFishCode("RIVER_CARP");
        longFish.setQuantity(1);
        longFish.setTotalCaught(1);
        longFish.setMinLengthCm(220);
        longFish.setMaxLengthCm(220);
        longFish.setFirstCaughtAt(Instant.now());
        longFish.setLastCaughtAt(Instant.now());
        fishingInventoryRepository.save(longFish);

        UserFishingInventory coralItem = new UserFishingInventory();
        coralItem.setUser(user);
        coralItem.setFishCode("EMPTY_SHELL");
        coralItem.setQuantity(4);
        coralItem.setTotalCaught(4);
        coralItem.setMinLengthCm(30);
        coralItem.setMaxLengthCm(30);
        coralItem.setFirstCaughtAt(Instant.now());
        coralItem.setLastCaughtAt(Instant.now());
        fishingInventoryRepository.save(coralItem);

        // 220cm fish cannot fit into SMALL (1m = 100cm) aquarium -> 400 Bad Request
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "CREATURE",
                                "slotIndex", 0,
                                "fishCode", "RIVER_CARP"
                        ))))
                .andExpect(status().isBadRequest());

        // Place owned decorative items in SMALL tank and move them via PATCH position
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "ITEM",
                                "slotIndex", 0,
                                "fishCode", "EMPTY_SHELL",
                                "posX", 25.0,
                                "posY", 76.0
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.maxItems").value(999))
                .andExpect(jsonPath("$.data.aquarium.slots[0].fishCode").value("EMPTY_SHELL"));

        for (int extraSlot = 1; extraSlot <= 3; extraSlot++) {
            mockMvc.perform(post("/api/v1/social/aquarium/place")
                            .header("Authorization", "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of(
                                    "slotType", "ITEM",
                                    "slotIndex", extraSlot,
                                    "fishCode", "EMPTY_SHELL"
                            ))))
                    .andExpect(status().isOk());
        }
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "ITEM", "slotIndex", 4, "fishCode", "EMPTY_SHELL"))))
                .andExpect(status().isBadRequest());

        mockMvc.perform(patch("/api/v1/social/aquarium/items/position")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotIndex", 0,
                                "posX", 73.5,
                                "posY", 42.0
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.slots[?(@.slotIndex==0 && @.slotType=='ITEM')].posX").value(org.hamcrest.Matchers.hasItem(73.5)))
                .andExpect(jsonPath("$.data.aquarium.slots[?(@.slotIndex==0 && @.slotType=='ITEM')].posY").value(org.hamcrest.Matchers.hasItem(42.0)));

        // Upgrade SMALL -> MEDIUM (5,000 Xu, 3m = 300cm)
        mockMvc.perform(post("/api/v1/social/aquarium/upgrade")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.tier").value("MEDIUM"))
                .andExpect(jsonPath("$.data.aquarium.maxLengthCm").value(300))
                .andExpect(jsonPath("$.data.user.coins").value(11050));

        // Now 220cm fish fits cleanly!
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "CREATURE",
                                "slotIndex", 0,
                                "fishCode", "RIVER_CARP"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.slots.length()").value(5));

        // Upgrade MEDIUM -> LARGE (10,000 Xu, 5m = 500cm)
        mockMvc.perform(post("/api/v1/social/aquarium/upgrade")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.tier").value("LARGE"))
                .andExpect(jsonPath("$.data.aquarium.maxLengthCm").value(500))
                .andExpect(jsonPath("$.data.aquarium.maxCreatures").value(3))
                .andExpect(jsonPath("$.data.aquarium.maxItems").value(999))
                .andExpect(jsonPath("$.data.user.coins").value(1050));

        // Placing Shiny RIVER_CARP fails when shinyTotalCaught == 0
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "CREATURE",
                                "slotIndex", 1,
                                "fishCode", "RIVER_CARP",
                                "shiny", true
                        ))))
                .andExpect(status().isBadRequest());

        // Unlock Shiny variant and place alongside Normal variant in slot 1
        longFish.setShinyQuantity(1);
        longFish.setShinyTotalCaught(1);
        fishingInventoryRepository.save(longFish);

        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "CREATURE",
                                "slotIndex", 1,
                                "fishCode", "RIVER_CARP",
                                "shiny", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.slots.length()").value(6))
                .andExpect(jsonPath("$.data.aquarium.slots[?(@.slotType=='CREATURE' && @.slotIndex==1)].shiny").value(org.hamcrest.Matchers.hasItem(true)))
                .andExpect(jsonPath("$.data.catchOptions[?(@.code=='RIVER_CARP')].shinyDiscovered").value(org.hamcrest.Matchers.hasItem(true)));

        // Selling placed items removes only the excess slots; normal and shiny are separate.
        MvcResult shellCatches = mockMvc.perform(get("/api/v1/games/fishing/catches/EMPTY_SHELL")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andReturn();
        var shellList = objectMapper.readTree(shellCatches.getResponse().getContentAsString()).path("data");
        for (int i = 0; i < 2; i++) {
            mockMvc.perform(post("/api/v1/games/fishing/sell")
                            .header("Authorization", "Bearer " + token)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of("fishCode", "EMPTY_SHELL", "catchId", shellList.get(i).path("id").asLong()))))
                    .andExpect(status().isOk());
        }
        mockMvc.perform(post("/api/v1/games/fishing/sell")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("fishCode", "RIVER_CARP", "quantity", 1))))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/social/profile").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.slots.length()").value(3))
                .andExpect(jsonPath("$.data.aquarium.slots[?(@.fishCode=='RIVER_CARP')].shiny")
                        .value(org.hamcrest.Matchers.contains(true)));
        mockMvc.perform(post("/api/v1/social/aquarium/place")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "slotType", "CREATURE", "slotIndex", 0, "fishCode", "RIVER_CARP"))))
                .andExpect(status().isBadRequest());
    }

    @Test
    void sellingSelectedCatchKeepsOtherSizesAndRemovesItsAquariumSlot() throws Exception {
        String token = registerUser("fish_sizes@example.com", "Fish Sizes");
        User user = userRepository.findByEmailIgnoreCase("fish_sizes@example.com").orElseThrow();
        UserFishingInventory inventory = new UserFishingInventory();
        inventory.setUser(user);
        inventory.setFishCode("RIVER_CARP");
        inventory.setQuantity(2);
        inventory.setShinyQuantity(1);
        inventory.setTotalCaught(3);
        inventory.setShinyTotalCaught(1);
        inventory.setMinLengthCm(55);
        inventory.setMaxLengthCm(90);
        fishingInventoryRepository.save(inventory);
        UserFishingCatch small = new UserFishingCatch();
        small.setInventory(inventory);
        small.setLengthCm(55);
        fishingCatchRepository.save(small);
        UserFishingCatch large = new UserFishingCatch();
        large.setInventory(inventory);
        large.setLengthCm(90);
        fishingCatchRepository.save(large);
        UserFishingCatch shiny = new UserFishingCatch();
        shiny.setInventory(inventory);
        shiny.setLengthCm(75);
        shiny.setShiny(true);
        fishingCatchRepository.save(shiny);

        mockMvc.perform(post("/api/v1/social/aquarium/place").header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("slotType", "CREATURE", "slotIndex", 0, "fishCode", "RIVER_CARP"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.aquarium.slots[0].lengthCm").value(90));
        mockMvc.perform(post("/api/v1/games/fishing/sell").header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("fishCode", "RIVER_CARP", "catchId", small.getId()))))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/social/profile").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.aquarium.slots[0].lengthCm").value(90));
        mockMvc.perform(post("/api/v1/games/fishing/sell").header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("fishCode", "RIVER_CARP", "catchId", large.getId()))))
                .andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/social/profile").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.aquarium.slots.length()").value(0));
        mockMvc.perform(get("/api/v1/games/fishing/catches/RIVER_CARP").header("Authorization", "Bearer " + token))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.length()").value(1))
                .andExpect(jsonPath("$.data[0].lengthCm").value(75)).andExpect(jsonPath("$.data[0].shiny").value(true));
    }

    @Test
    void fourthMapHasReaperAsFinalBoss() throws Exception {
        String email = "reaper_explorer@example.com";
        String token = registerUser(email, "Explorer");
        User player = userRepository.findByEmailIgnoreCase(email).orElseThrow();
        player.setDungeonTickets(1);
        userRepository.save(player);
        mockMvc.perform(post("/api/v1/dungeon/start").header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("mode", "SOLO", "hskLevel", "HSK4"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.finalBoss").value("reaper"));
    }

    @Test
    void friendsAndDungeonSoloAndCoopGameplay() throws Exception {
        String hostToken = registerUser("host_explorer@example.com", "Alice Holyy");
        String friendToken = registerUser("friend_explorer@example.com", "Bob Co-op");
        User friend = userRepository.findByEmailIgnoreCase("friend_explorer@example.com").orElseThrow();

        // 1. Search & add friend
        mockMvc.perform(get("/api/v1/social/users/search?q=Bob")
                        .header("Authorization", "Bearer " + hostToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].userId").value(friend.getId()));

        MvcResult reqRes = mockMvc.perform(post("/api/v1/social/friends/request")
                        .header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("targetUserId", friend.getId()))))
                .andExpect(status().isOk())
                .andReturn();
        long friendshipId = objectMapper.readTree(reqRes.getResponse().getContentAsString())
                .path("data").path("outgoingRequests").get(0).path("friendshipId").asLong();

        mockMvc.perform(post("/api/v1/social/friends/" + friendshipId + "/accept")
                        .header("Authorization", "Bearer " + friendToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.friends.length()").value(1));

        // Verify viewing friend's public profile exposes aquarium but hides skins (privacy)
        mockMvc.perform(get("/api/v1/social/profile/" + friend.getId())
                        .header("Authorization", "Bearer " + hostToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.isSelf").value(false))
                .andExpect(jsonPath("$.data.skins.length()").value(0));

        mockMvc.perform(post("/api/v1/dungeon/start").header("Authorization", "Bearer " + hostToken)
                .contentType(MediaType.APPLICATION_JSON).content(objectMapper.writeValueAsString(Map.of("mode","SOLO","hskLevel","HSK1"))))
                .andExpect(status().isBadRequest());
        User hostPlayer = userRepository.findByEmailIgnoreCase("host_explorer@example.com").orElseThrow();
        hostPlayer.setEquippedSkinCode("HOLYY_CHOI_TET");
        hostPlayer.setCoins(300);
        userRepository.save(hostPlayer);
        mockMvc.perform(post("/api/v1/dungeon/tickets").header("Authorization", "Bearer " + hostToken)
                .contentType(MediaType.APPLICATION_JSON).content(objectMapper.writeValueAsString(Map.of("quantity", 2))))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.coins").value(0))
                .andExpect(jsonPath("$.data.ticketPrice").value(150))
                .andExpect(jsonPath("$.data.tickets").value(2));
        mockMvc.perform(post("/api/v1/dungeon/tickets").header("Authorization", "Bearer " + hostToken)
                .contentType(MediaType.APPLICATION_JSON).content(objectMapper.writeValueAsString(Map.of("quantity", 1))))
                .andExpect(status().isBadRequest());

        for (int invalid : new int[]{0, -1, 100}) {
            mockMvc.perform(post("/api/v1/dungeon/tickets").header("Authorization", "Bearer " + hostToken)
                    .contentType(MediaType.APPLICATION_JSON)
                    .content(objectMapper.writeValueAsString(Map.of("quantity", invalid))))
                    .andExpect(status().isBadRequest());
        }

        // 2. Start Solo Dungeon (portrait 12x6): spawn and orthogonal neighbors revealed, hidden cells masked as HIDDEN
        MvcResult soloStartRes = mockMvc.perform(post("/api/v1/dungeon/start")
                        .header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "mode", "SOLO",
                                "hskLevel", "HSK1"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.finalBoss").value(org.hamcrest.Matchers.isIn(java.util.List.of("leopard", "tiger", "lion"))))
                .andExpect(jsonPath("$.data.host.equippedSkinImageUrl").value("/skins/holyy-choi-tet.svg"))
                .andExpect(jsonPath("$.data.host.hearts").value(3))
                .andExpect(jsonPath("$.data.host.energy").value(300))
                .andExpect(jsonPath("$.data.rowsCount").value(12))
                .andExpect(jsonPath("$.data.colsCount").value(6))
                .andExpect(jsonPath("$.data.hearts").value(3))
                .andExpect(jsonPath("$.data.grid[0][0].revealed").value(true))
                .andExpect(jsonPath("$.data.grid[0][1].revealed").value(true))
                .andExpect(jsonPath("$.data.grid[1][0].revealed").value(true))
                .andExpect(jsonPath("$.data.grid[1][1].type").value("HIDDEN"))
                .andExpect(jsonPath("$.data.grid[0][2].type").value("HIDDEN"))
                .andExpect(jsonPath("$.data.grid[11][5].type").value("HIDDEN"))
                .andReturn();
        long soloId = objectMapper.readTree(soloStartRes.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        // The map is random. A revealed rock is not a legal step.
        boolean down = "ROCK".equals(objectMapper.readTree(soloStartRes.getResponse().getContentAsString())
                .at("/data/grid/0/1/type").asText());
        mockMvc.perform(post("/api/v1/dungeon/sessions/" + soloId + "/move")
                        .header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", down ? 1 : 0, "col", down ? 0 : 1))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.grid[0][1].revealed").value(true))
                .andExpect(jsonPath("$.data.host.energy").value(295))
                .andExpect(jsonPath(down ? "$.data.grid[2][0].revealed" : "$.data.grid[0][2].revealed").value(true))
                .andExpect(jsonPath("$.data.grid[1][1].revealed").value(true));

        // 3. Start Co-op Dungeon (portrait 16x8) and test join + mana rules
        MvcResult coopStart = mockMvc.perform(post("/api/v1/dungeon/start")
                        .header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "mode", "COOP",
                                "hskLevel", "HSK2",
                                "invitedFriendId", friend.getId()
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("WAITING"))
                .andExpect(jsonPath("$.data.finalBoss").value("spider"))
                .andExpect(jsonPath("$.data.rowsCount").value(16))
                .andExpect(jsonPath("$.data.colsCount").value(8))
                .andExpect(jsonPath("$.data.host.energy").value(450))
                .andReturn();
        JsonNode coopData = objectMapper.readTree(coopStart.getResponse().getContentAsString()).path("data");
        long coopId = coopData.path("id").asLong();
        String roomCode = coopData.path("roomCode").asText();
        String invite = "/api/v1/dungeon/invites/" + coopId;
        mockMvc.perform(get("/api/v1/dungeon/lobby").header("Authorization", "Bearer " + friendToken))
                .andExpect(jsonPath("$.data.incomingCoopRooms[0].id").value(coopId));
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete(invite)
                        .header("Authorization", "Bearer " + hostToken)).andExpect(status().isBadRequest());
        mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete(invite)
                        .header("Authorization", "Bearer " + friendToken)).andExpect(status().isOk());
        mockMvc.perform(get("/api/v1/dungeon/lobby").header("Authorization", "Bearer " + friendToken))
                .andExpect(jsonPath("$.data.incomingCoopRooms").isEmpty());
        mockMvc.perform(post("/api/v1/dungeon/join").header("Authorization", "Bearer " + friendToken)
                .contentType(MediaType.APPLICATION_JSON).content(objectMapper.writeValueAsString(Map.of("roomCode",roomCode))))
                .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/dungeon/lobby").header("Authorization", "Bearer " + hostToken))
                .andExpect(jsonPath("$.data.balance.tickets").value(1));
        User guestPlayer = userRepository.findById(friend.getId()).orElseThrow();
        guestPlayer.setDungeonTickets(1);
        userRepository.save(guestPlayer);

        mockMvc.perform(post("/api/v1/dungeon/join")
                        .header("Authorization", "Bearer " + friendToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("roomCode", roomCode))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("IN_PROGRESS"))
                .andExpect(jsonPath("$.data.guest.energy").value(450));

        mockMvc.perform(post("/api/v1/dungeon/join").header("Authorization", "Bearer " + friendToken)
                .contentType(MediaType.APPLICATION_JSON).content(objectMapper.writeValueAsString(Map.of("roomCode",roomCode))))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.host.hearts").value(3))
                .andExpect(jsonPath("$.data.guest.hearts").value(3));
        for (String token : java.util.List.of(hostToken, friendToken)) {
            mockMvc.perform(get("/api/v1/dungeon/lobby").header("Authorization", "Bearer " + token))
                    .andExpect(jsonPath("$.data.balance.tickets").value(0));
        }
        assertEquals(true, coopData.at("/grid/0/1/revealed").asBoolean());
        assertEquals(true, coopData.at("/grid/1/0/revealed").asBoolean());
        assertEquals("HIDDEN", coopData.at("/grid/1/1/type").asText());
        boolean right = "ROCK".equals(coopData.at("/grid/1/0/type").asText());
        MvcResult guestMove1 = mockMvc.perform(post("/api/v1/dungeon/sessions/" + coopId + "/move")
                        .header("Authorization", "Bearer " + friendToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", right ? 0 : 1, "col", right ? 1 : 0))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.guest.energy").value(445))
                .andReturn();

        // Guest moves back to already visited (0,0) -> 0 energy cost (stays 445)
        mockMvc.perform(post("/api/v1/dungeon/sessions/" + coopId + "/move")
                        .header("Authorization", "Bearer " + friendToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", 0, "col", 0))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.guest.energy").value(445));

        // If (1,0) happened to reveal a MINIBOSS, verify boss HP is 6 (double of 3)
        JsonNode afterMove1 = objectMapper.readTree(guestMove1.getResponse().getContentAsString()).path("data");
        String cell10Type = afterMove1.path("grid").get(1).get(0).path("type").asText();
        if ("MINIBOSS".equals(cell10Type)) {
            assertEquals(6, afterMove1.path("grid").get(1).get(0).path("bossMaxHp").asInt());
        }

        var room = dungeonSessions.findById(coopId).orElseThrow();
        var map = objectMapper.readTree(room.getStateJson());
        var mini = (com.fasterxml.jackson.databind.node.ObjectNode) map.path("grid").get(0).get(1);
        mini.put("revealed", true).put("cleared", false).put("type", "MINIBOSS")
                .put("bossHp", 6).put("bossMaxHp", 6);
        var besideBoss = (com.fasterxml.jackson.databind.node.ObjectNode) map.path("grid").get(0).get(2);
        besideBoss.put("type", "EMPTY").put("visited", false).put("revealed", true);
        room.setStateJson(objectMapper.writeValueAsString(map));
        dungeonSessions.save(room);

        String moveUrl = "/api/v1/dungeon/sessions/" + coopId + "/move";
        mockMvc.perform(post(moveUrl).header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", 4, "col", 4))))
                .andExpect(status().isBadRequest());
        mockMvc.perform(post(moveUrl).header("Authorization", "Bearer " + hostToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", 0, "col", 2))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.host.col").value(2))
                .andExpect(jsonPath("$.data.host.energy").value(445));
        String bossUrl = "/api/v1/dungeon/sessions/" + coopId + "/boss/";
        for (boolean correct : java.util.List.of(false, true)) {
            var fight = mockMvc.perform(post(bossUrl + "challenge")
                            .header("Authorization", "Bearer " + friendToken)
                            .contentType(MediaType.APPLICATION_JSON).content("{\"row\":0,\"col\":1}"))
                    .andExpect(status().isOk()).andReturn();
            var challengeId = objectMapper.readTree(fight.getResponse().getContentAsString())
                    .at("/data/challenge/challengeId").asText();
            mockMvc.perform(post(bossUrl + "resolve").header("Authorization", "Bearer " + friendToken)
                            .contentType(MediaType.APPLICATION_JSON)
                            .content(objectMapper.writeValueAsString(Map.of("challengeId", challengeId, "success", correct))))
                    .andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.host.hearts").value(3))
                    .andExpect(jsonPath("$.data.guest.hearts").value(2))
                    .andExpect(jsonPath("$.data.guest.energy").value(correct ? 435 : 440))
                    .andExpect(jsonPath("$.data.grid[0][1].bossHp").value(correct ? 5 : 6));
        }

        // Abandon Co-op session -> status becomes ABANDONED and further moves are rejected
        mockMvc.perform(post("/api/v1/dungeon/sessions/" + coopId + "/abandon")
                        .header("Authorization", "Bearer " + hostToken))
                .andExpect(status().isOk());
        mockMvc.perform(post("/api/v1/dungeon/sessions/" + coopId + "/move")
                        .header("Authorization", "Bearer " + friendToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("row", 0, "col", 1))))
                .andExpect(status().isBadRequest());
    }

    @Test
    void fishingCatchReturnsLengthAndConsumesPremiumBait() throws Exception {
        String token = registerUser("premium_angler@example.com", "Angler Pro");
        User user = userRepository.findByEmailIgnoreCase("premium_angler@example.com").orElseThrow();
        user.setPremiumBait(2);
        userRepository.save(user);

        MvcResult challengeRes = mockMvc.perform(post("/api/v1/games/fishing/challenge?hskLevel=HSK1")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        String challengeId = objectMapper.readTree(challengeRes.getResponse().getContentAsString())
                .path("data").path("challengeId").asText();

        MvcResult catchResult = mockMvc.perform(post("/api/v1/games/fishing/catch")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "challengeId", challengeId,
                                "success", true,
                                "usePremiumBait", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.caught").value(true))
                .andExpect(jsonPath("$.data.premiumBaitRemaining").value(1))
                .andReturn();
        JsonNode caught = objectMapper.readTree(catchResult.getResponse().getContentAsString()).path("data");
        assertEquals(!FishCatalog.isItem(caught.at("/fish/code").asText()), caught.path("caughtLengthCm").isNumber());

        // Also check FishCatalog premium probability helper runs cleanly across multiple rolls
        for (int i = 0; i < 20; i++) {
            var spec = FishCatalog.rollRandomFish("HSK2", true);
            assertNotNull(spec);
            if (!FishCatalog.isItem(spec.code())) assertTrue(FishCatalog.rollLengthCm(spec) >= 15);
        }
    }
}
