package com.hanzimaster.srs;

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

import java.time.Instant;
import java.util.List;
import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class SrsControllerTest {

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
    private UserSrsCardRepository userSrsCardRepository;

    private Course course;
    private Lesson lesson;

    @BeforeEach
    void setUp() {
        course = new Course();
        course.setCode("SRS_COURSE");
        course.setTitle("SRS Test Course");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(1);
        lesson.setOrderIndex(1);
        lesson.setTitle("你好");
        lesson.setLessonType(LessonType.PHONETICS);
        lesson = lessonRepository.save(lesson);

        HanziCharacter ni = new HanziCharacter();
        ni.setCharValue("你");
        ni.setPinyinDefault("nǐ");
        ni.setRadical("亻");
        ni.setStrokeCount(7);
        ni.setMeaningVi("bạn");
        ni.setConfusableChars(List.of("您"));
        ni.setFirstLesson(lesson);
        hanziCharacterRepository.save(ni);

        HanziCharacter na = new HanziCharacter();
        na.setCharValue("哪");
        na.setPinyinDefault("nǎ");
        na.setRadical("口");
        na.setStrokeCount(9);
        na.setMeaningVi("nào");
        na.setFirstLesson(lesson);
        hanziCharacterRepository.save(na);

        Vocabulary v = new Vocabulary();
        v.setLesson(lesson);
        v.setSimplified("你好");
        v.setPinyin("nǐ hǎo");
        v.setMeaningVi("xin chào");
        v.setOrderIndex(1);
        vocabularyRepository.save(v);
    }

    private String registerAndGetToken() throws Exception {
        MvcResult res = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "srs_learner@example.com",
                                "password", "Learner123",
                                "displayName", "Learner"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        return objectMapper.readTree(res.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void guidedPracticeDoesNotEnrollOrScheduleCards() throws Exception {
        String bearer = "Bearer " + registerAndGetToken();
        mockMvc.perform(post("/api/v1/srs/stroke-result")
                        .header("Authorization", bearer)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "charValue", "你", "totalMistakes", 0, "blindMode", false))))
                .andExpect(status().isBadRequest());
        mockMvc.perform(get("/api/v1/srs/summary").header("Authorization", bearer))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalCards").value(0));
    }

    @Test
    void enrollDueReviewStrokeAndProgressFlow() throws Exception {
        String token = registerAndGetToken();

        // Enroll lesson idempotently (2 Hanzi + 1 Vocab) * 1 direction (RECOGNIZE only) = 3 cards
        mockMvc.perform(post("/api/v1/srs/lessons/{lessonId}/enroll", lesson.getId())
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.newlyCreatedCards").value(3))
                .andExpect(jsonPath("$.data.totalLessonCards").value(3));

        // Second enroll creates 0 new cards
        mockMvc.perform(post("/api/v1/srs/lessons/{lessonId}/enroll", lesson.getId())
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.newlyCreatedCards").value(0));

        // Fetch due cards
        MvcResult dueRes = mockMvc.perform(get("/api/v1/srs/due")
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(3))
                .andExpect(jsonPath("$.data[0].intervalPreviews.GOOD").isNotEmpty())
                .andReturn();

        JsonNode dueJson = objectMapper.readTree(dueRes.getResponse().getContentAsString());
        long niCardId = -1;
        long naCardId = -1;
        for (JsonNode node : dueJson.path("data")) {
            if ("HANZI".equals(node.path("targetType").asText()) && "你".equals(node.path("targetId").asText()) && niCardId < 0) {
                niCardId = node.path("cardId").asLong();
            }
            if ("HANZI".equals(node.path("targetType").asText()) && "哪".equals(node.path("targetId").asText()) && naCardId < 0) {
                naCardId = node.path("cardId").asLong();
                assert node.path("autoHard").asBoolean();
                assert node.path("totalStrokes").asInt() == 9;
            }
        }
        assert niCardId > 0 && naCardId > 0;

        // Review normal 7-stroke card with GOOD (3) -> graduates to REVIEW
        mockMvc.perform(post("/api/v1/srs/review")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "cardId", niCardId,
                                "rating", 3
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.state").value("REVIEW"))
                .andExpect(jsonPath("$.data.streakDays").value(1));

        // Review 9-stroke auto-hard card with GOOD (3) -> stays LEARNING ("10 phút") for reinforced repetition
        mockMvc.perform(post("/api/v1/srs/review")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "cardId", naCardId,
                                "rating", 3
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.state").value("LEARNING"))
                .andExpect(jsonPath("$.data.intervalLabel").value("10 phút"));

        // Record stroke practice in blind mode with 0 mistakes -> EASY -> REVIEW
        mockMvc.perform(post("/api/v1/srs/stroke-result")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "charValue", "你",
                                "totalMistakes", 0,
                                "blindMode", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.state").value("REVIEW"));

        // Skipping blind-write challenge with AGAIN + dueImmediately=true keeps card immediately due
        mockMvc.perform(post("/api/v1/srs/review")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "cardId", naCardId,
                                "rating", 1,
                                "dueImmediately", true
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.state").value("RELEARNING"));

        mockMvc.perform(get("/api/v1/srs/due")
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[?(@.cardId == " + naCardId + ")]").isNotEmpty());

        // Summary & course progress reflect studied cards
        mockMvc.perform(get("/api/v1/srs/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.streakDays").value(1))
                .andExpect(jsonPath("$.data.studiedToday").value(true))
                .andExpect(jsonPath("$.data.totalCards").value(3));

        mockMvc.perform(get("/api/v1/srs/progress/courses/{courseId}", course.getId())
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].lessonId").value(lesson.getId()))
                .andExpect(jsonPath("$.data[0].masteryPercent").isNumber());

        // Dashboard analytics includes 7-day forecast and auto-hard 9-stroke weak character '哪'
        mockMvc.perform(get("/api/v1/srs/dashboard")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.streakDays").value(1))
                .andExpect(jsonPath("$.data.totalCards").value(3))
                .andExpect(jsonPath("$.data.upcomingForecast.length()").value(7))
                .andExpect(jsonPath("$.data.weakCharacters[0].charValue").value("哪"))
                .andExpect(jsonPath("$.data.weakCharacters[0].autoHard").value(true));

        // Boost weak character makes RECOGNIZE card due immediately
        mockMvc.perform(post("/api/v1/srs/weak-characters/boost-review")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "charValues", List.of("哪")
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.boostedCards").value(1));
    }

    @Test
    void prepOnlyUsesStandaloneWordsAndKeepsLegacyReviews() throws Exception {
        String token = registerAndGetToken();
        String bearer = "Bearer " + token;
        // Simulate an existing deck containing 你, 哪 and 你好.
        mockMvc.perform(post("/api/v1/srs/lessons/{lessonId}/enroll", lesson.getId())
                        .header("Authorization", bearer))
                .andExpect(jsonPath("$.data.totalLessonCards").value(3));

        course.setCode("HANYU_1A");
        courseRepository.save(course);
        Vocabulary word = new Vocabulary();
        word.setLesson(lesson);
        word.setSimplified("你");
        word.setPinyin("nǐ");
        word.setMeaningVi("bạn");
        vocabularyRepository.save(word);

        HanziCharacter component = new HanziCharacter();
        component.setCharValue("谢");
        component.setPinyinDefault("xiè");
        component.setStrokeCount(12);
        component.setRadical("讠");
        component.setMeaningVi("cảm ơn");
        component.setFirstLesson(lesson);
        hanziCharacterRepository.save(component);
        Vocabulary thanks = new Vocabulary();
        thanks.setLesson(lesson);
        thanks.setSimplified("谢谢");
        thanks.setPinyin("xièxie");
        thanks.setMeaningVi("cảm ơn");
        vocabularyRepository.save(thanks);

        org.assertj.core.api.Assertions.assertThat(hanziCharacterRepository.findByFirstLessonIdOrderByCharValueAsc(lesson.getId()))
                .extracting(HanziCharacter::getCharValue).containsExactly("你");
        org.assertj.core.api.Assertions.assertThat(hanziCharacterRepository.countByFirstLessonId(lesson.getId())).isEqualTo(1);
        mockMvc.perform(post("/api/v1/srs/lessons/{lessonId}/enroll", lesson.getId())
                        .header("Authorization", bearer))
                .andExpect(jsonPath("$.data.newlyCreatedCards").value(1))
                .andExpect(jsonPath("$.data.totalLessonCards").value(3));
        mockMvc.perform(get("/api/v1/srs/due").header("Authorization", bearer))
                .andExpect(jsonPath("$.data.length()").value(3))
                .andExpect(jsonPath("$.data[*].hanzi", org.hamcrest.Matchers.containsInAnyOrder("你", "你好", "谢谢")));
        mockMvc.perform(get("/api/v1/srs/dashboard").header("Authorization", bearer))
                .andExpect(jsonPath("$.data.totalCards").value(3));
        User user = userRepository.findByEmailIgnoreCase("srs_learner@example.com").orElseThrow();
        org.assertj.core.api.Assertions.assertThat(userSrsCardRepository.findByUserId(user.getId())).hasSize(4);
    }

    @Test
    void singleCharVocabDeduplicatesAcrossEnrollSummaryDueAndDashboard() throws Exception {
        // Add a single-char vocabulary "你" matching HanziCharacter("你")
        Vocabulary singleCharVocab = new Vocabulary();
        singleCharVocab.setLesson(lesson);
        singleCharVocab.setSimplified("你");
        singleCharVocab.setPinyin("nǐ");
        singleCharVocab.setMeaningVi("bạn");
        singleCharVocab.setOrderIndex(2);
        singleCharVocab = vocabularyRepository.save(singleCharVocab);

        String token = registerAndGetToken();

        // Enroll must only produce 3 unique cards ("你", "哪", "你好"), never 4
        mockMvc.perform(post("/api/v1/srs/lessons/{lessonId}/enroll", lesson.getId())
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.newlyCreatedCards").value(3))
                .andExpect(jsonPath("$.data.totalLessonCards").value(3));

        // Simulate a legacy duplicate VOCAB card for "你" already existing in DB
        User user = userRepository.findByEmailIgnoreCase("srs_learner@example.com").orElseThrow();
        UserSrsCard legacyDuplicate = new UserSrsCard();
        legacyDuplicate.setUser(user);
        legacyDuplicate.setTargetType(SrsTargetType.VOCAB);
        legacyDuplicate.setTargetId(String.valueOf(singleCharVocab.getId()));
        legacyDuplicate.setDirection(SrsDirection.RECOGNIZE);
        legacyDuplicate.setState(SrsState.NEW);
        legacyDuplicate.setNextReviewAt(Instant.now());
        userSrsCardRepository.save(legacyDuplicate);

        // Summary, Dashboard, and Due endpoint must all agree on exact unique count = 3
        mockMvc.perform(get("/api/v1/srs/summary")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.dueCount").value(3))
                .andExpect(jsonPath("$.data.totalCards").value(3));

        mockMvc.perform(get("/api/v1/srs/dashboard")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.dueCount").value(3))
                .andExpect(jsonPath("$.data.totalCards").value(3));

        mockMvc.perform(get("/api/v1/srs/due")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(3));
    }
}
