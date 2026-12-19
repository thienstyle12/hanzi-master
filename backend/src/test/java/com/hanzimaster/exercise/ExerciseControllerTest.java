package com.hanzimaster.exercise;

import com.fasterxml.jackson.databind.ObjectMapper;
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

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class ExerciseControllerTest {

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
    private ExerciseRepository exerciseRepository;

    private Lesson lesson;
    private Exercise reorderExercise;

    @BeforeEach
    void setUp() {
        Course course = new Course();
        course.setCode("EX_COURSE");
        course.setTitle("Exercise Course");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(6);
        lesson.setOrderIndex(6);
        lesson.setTitle("我学习汉语");
        lesson.setLessonType(LessonType.STANDARD);
        lesson = lessonRepository.save(lesson);

        HanziCharacter wo = new HanziCharacter();
        wo.setCharValue("我");
        wo.setPinyinDefault("wǒ");
        wo.setMeaningVi("tôi");
        wo.setFirstLesson(lesson);
        hanziCharacterRepository.save(wo);

        Vocabulary v = new Vocabulary();
        v.setLesson(lesson);
        v.setSimplified("学习");
        v.setPinyin("xuéxí");
        v.setMeaningVi("học tập");
        v.setExampleSentenceZh("我学习汉语。");
        v.setExampleSentencePinyin("Wǒ xuéxí Hànyǔ.");
        v.setExampleSentenceVi("Tôi học tiếng Hán.");
        v.setOrderIndex(1);
        vocabularyRepository.save(v);

        reorderExercise = new Exercise();
        reorderExercise.setLesson(lesson);
        reorderExercise.setType(ExerciseType.REORDER);
        reorderExercise.setDifficulty(1);
        reorderExercise.setPrompt(Map.of(
                "instructionVi", "Sắp xếp thành câu đúng",
                "tokens", List.of("老师", "好", "我", "的", "很"),
                "pinyin", "Wǒ de lǎoshī hěn hǎo.",
                "meaningVi", "Thầy giáo của tôi rất tốt."
        ));
        reorderExercise.setAcceptedAnswers(List.of("我的老师很好", "我老师很好"));
        reorderExercise.setMaxLessonOrderIndex(6);
        reorderExercise.setOrderIndex(1);
        reorderExercise = exerciseRepository.save(reorderExercise);
    }

    @Test
    void exerciseCheckAndSentenceWriteItemsFlow() throws Exception {
        // Fetches seeded REORDER plus auto-generated virtual ESSAY for STANDARD lesson
        mockMvc.perform(get("/api/v1/exercises/lessons/{lessonId}", lesson.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(2))
                .andExpect(jsonPath("$.data[0].type").value("REORDER"))
                .andExpect(jsonPath("$.data[1].type").value("ESSAY"));

        // Sentence write items fall back to vocab example sentence
        mockMvc.perform(get("/api/v1/exercises/lessons/{lessonId}/sentence-write", lesson.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(1))
                .andExpect(jsonPath("$.data[0].sentenceZh").value("我学习汉语。"));

        // Accepts alternate answer without 的, ignores Chinese punctuation, and returns rich usage explanation
        mockMvc.perform(post("/api/v1/exercises/{exerciseId}/check", reorderExercise.getId())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("answer", "我老师很好。"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.correct").value(true))
                .andExpect(jsonPath("$.data.usageExplanation.fullSentenceZh").value("我的老师很好"))
                .andExpect(jsonPath("$.data.usageExplanation.structureVi").isNotEmpty())
                .andExpect(jsonPath("$.data.usageExplanation.contextVi").isNotEmpty())
                .andExpect(jsonPath("$.data.usageExplanation.notesVi").isNotEmpty());

        // Generates dialogue shadowing lines for the lesson
        mockMvc.perform(get("/api/v1/exercises/lessons/{lessonId}/dialogue-practice", lesson.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.lessonId").value(lesson.getId()))
                .andExpect(jsonPath("$.data.lines").isArray())
                .andExpect(jsonPath("$.data.lines.length()").value(2))
                .andExpect(jsonPath("$.data.lines[0].sentenceZh").isNotEmpty());

        // Evaluates spoken repetition via transcript fallback
        mockMvc.perform(multipart("/api/v1/exercises/dialogue/evaluate")
                        .param("expectedZh", "我的老师很好")
                        .param("expectedPinyin", "Wǒ de lǎoshī hěn hǎo.")
                        .param("meaningVi", "Thầy giáo của tôi rất tốt.")
                        .param("spokenTranscript", "我的老师很好")
                        .param("lessonId", String.valueOf(lesson.getId())))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.score").value(100))
                .andExpect(jsonPath("$.data.verdict").value("EXCELLENT"))
                .andExpect(jsonPath("$.data.charResults.length()").value(6))
                .andExpect(jsonPath("$.data.pronunciationNoteVi").isNotEmpty())
                .andExpect(jsonPath("$.data.encouragementVi").isNotEmpty());

        // Register user & submit hand-written sentence practice
        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "writer@example.com",
                                "password", "WritePass123",
                                "displayName", "Writer"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        String token = objectMapper.readTree(regRes.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();

        mockMvc.perform(post("/api/v1/exercises/sentence-write/submit")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "lessonId", lesson.getId(),
                                "sentenceZh", "我学习汉语。",
                                "charStats", List.of(
                                        Map.of("charValue", "我", "mistakes", 0, "blindMode", true),
                                        Map.of("charValue", "学", "mistakes", 2, "blindMode", true)
                                )
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.totalChars").value(2))
                .andExpect(jsonPath("$.data.perfectChars").value(1))
                .andExpect(jsonPath("$.data.accuracyPercent").value(50))
                .andExpect(jsonPath("$.data.streakDays").value(1))
                .andExpect(jsonPath("$.data.weakChars[0]").value("学"));

        // Seed cumulative reading passage translation exercise and test grading endpoint
        Exercise passageEx = new Exercise();
        passageEx.setLesson(lesson);
        passageEx.setType(ExerciseType.PASSAGE_TRANSLATION);
        passageEx.setDifficulty(2);
        passageEx.setPrompt(Map.of(
                "titleVi", "Đoạn tổng hợp test",
                "passageZh", "你好！我是越南学生，我学习汉语。",
                "referenceVi", "Xin chào! Tôi là học sinh Việt Nam, tôi học tiếng Hán.",
                "keyPointsVi", List.of("Xin chào", "Tôi là học sinh Việt Nam", "Tôi học tiếng Hán")
        ));
        passageEx.setAcceptedAnswers(List.of());
        passageEx.setMaxLessonOrderIndex(6);
        passageEx.setOrderIndex(30);
        passageEx = exerciseRepository.save(passageEx);

        mockMvc.perform(post("/api/v1/exercises/{exerciseId}/grade-passage", passageEx.getId())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "userTranslationVi", "Xin chào, tôi là học sinh Việt Nam, tôi học tiếng Hán."
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.gradingEngine").value("LOCAL_KEYPOINT_CHECK"))
                .andExpect(jsonPath("$.data.score").value(100))
                .andExpect(jsonPath("$.data.verdict").value("EXCELLENT"))
                .andExpect(jsonPath("$.data.referenceVi").value("Xin chào! Tôi là học sinh Việt Nam, tôi học tiếng Hán."));

        // Calling grade-passage on REORDER exercise -> 400 Bad Request
        mockMvc.perform(post("/api/v1/exercises/{exerciseId}/grade-passage", reorderExercise.getId())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "userTranslationVi", "Thử chấm sai loại bài"
                        ))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }
}
