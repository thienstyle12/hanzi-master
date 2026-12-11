package com.hanzimaster.exercise;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.srs.SrsTargetType;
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

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class DrillControllerTest {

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

    private Lesson lesson1;
    private Lesson lesson2;

    @BeforeEach
    void setUp() {
        Course course = new Course();
        course.setCode("DRILL_COURSE");
        course.setTitle("Drill Course");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson1 = new Lesson();
        lesson1.setCourse(course);
        lesson1.setLessonNumber(1);
        lesson1.setOrderIndex(1);
        lesson1.setTitle("Bài 1");
        lesson1.setLessonType(LessonType.PHONETICS);
        lesson1 = lessonRepository.save(lesson1);

        lesson2 = new Lesson();
        lesson2.setCourse(course);
        lesson2.setLessonNumber(2);
        lesson2.setOrderIndex(2);
        lesson2.setTitle("Bài 2");
        lesson2.setLessonType(LessonType.STANDARD);
        lesson2 = lessonRepository.save(lesson2);

        saveHanzi("大", "dà", "to lớn", List.of("太", "天", "犬"), lesson1);
        saveHanzi("好", "hǎo", "tốt", List.of("如", "妈"), lesson1);
        saveHanzi("学", "xué", "học", List.of("字", "觉"), lesson1);
        saveHanzi("买", "mǎi", "mua", List.of("卖", "读"), lesson1);
        // Lesson 2 character should NOT leak into Lesson 1 drills
        saveHanzi("喝", "hē", "uống", List.of("渴"), lesson2);

        saveVocab(lesson1, "大", "dà", "to lớn", 1);
        saveVocab(lesson1, "好", "hǎo", "tốt", 2);
        saveVocab(lesson1, "学习", "xuéxí", "học tập", 3);
        saveVocab(lesson2, "喝茶", "hē chá", "uống trà", 1);
    }

    private void saveHanzi(String ch, String pinyin, String meaning, List<String> conf, Lesson lesson) {
        HanziCharacter h = new HanziCharacter();
        h.setCharValue(ch);
        h.setPinyinDefault(pinyin);
        h.setMeaningVi(meaning);
        h.setConfusableChars(conf);
        h.setFirstLesson(lesson);
        hanziCharacterRepository.save(h);
    }

    private void saveVocab(Lesson lesson, String zh, String pinyin, String meaning, int order) {
        Vocabulary v = new Vocabulary();
        v.setLesson(lesson);
        v.setSimplified(zh);
        v.setPinyin(pinyin);
        v.setMeaningVi(meaning);
        v.setOrderIndex(order);
        vocabularyRepository.save(v);
    }

    @Test
    void generateScopedDrillsAndSubmitResults() throws Exception {
        // Public GET works for CONFUSABLE, LISTENING, and MIXED within Lesson 1 scope
        MvcResult confRes = mockMvc.perform(get("/api/v1/drills/lessons/{lessonId}", lesson1.getId())
                        .param("mode", "CONFUSABLE")
                        .param("count", "4"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(4))
                .andExpect(jsonPath("$.data[0].drillType").value("CONFUSABLE"))
                .andReturn();

        String confBody = confRes.getResponse().getContentAsString();
        assert !confBody.contains("喝茶") : "Lesson 2 vocabulary leaked into Lesson 1 drill";

        mockMvc.perform(get("/api/v1/drills/lessons/{lessonId}", lesson1.getId())
                        .param("mode", "LISTENING")
                        .param("count", "4"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].drillType").value("LISTENING"));

        // Register user & submit drill results -> updates streak & weakTargets
        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "drill_user@example.com",
                                "password", "DrillPass123",
                                "displayName", "Drill User"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        String token = objectMapper.readTree(regRes.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();

        mockMvc.perform(post("/api/v1/drills/submit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "lessonId", lesson1.getId(),
                                "answers", List.of(
                                        Map.of("targetType", SrsTargetType.HANZI, "targetId", "大", "drillType", "CONFUSABLE", "correct", true),
                                        Map.of("targetType", SrsTargetType.HANZI, "targetId", "买", "drillType", "CONFUSABLE", "correct", false)
                                )
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.correctCount").value(1))
                .andExpect(jsonPath("$.data.totalCount").value(2))
                .andExpect(jsonPath("$.data.scorePercent").value(50))
                .andExpect(jsonPath("$.data.streakDays").value(1))
                .andExpect(jsonPath("$.data.weakTargets[0]").value("买"));
    }
}
