package com.hanzimaster.grading;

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
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class GradingControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private VocabularyRepository vocabularyRepository;

    private Lesson lesson;

    @BeforeEach
    void setUp() {
        Course course = new Course();
        course.setCode("GRADING_COURSE");
        course.setTitle("Grading Course");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(6);
        lesson.setOrderIndex(6);
        lesson.setTitle("我学习汉语");
        lesson.setLessonType(LessonType.STANDARD);
        lesson = lessonRepository.save(lesson);

        Vocabulary v1 = new Vocabulary();
        v1.setLesson(lesson);
        v1.setSimplified("学习");
        v1.setPinyin("xuéxí");
        v1.setMeaningVi("học tập");
        v1.setOrderIndex(1);
        vocabularyRepository.save(v1);

        Vocabulary v2 = new Vocabulary();
        v2.setLesson(lesson);
        v2.setSimplified("名字");
        v2.setPinyin("míngzi");
        v2.setMeaningVi("tên");
        v2.setOrderIndex(2);
        vocabularyRepository.save(v2);
    }

    @Test
    void essaySubmissionGradesLocallyAndPersistsHistory() throws Exception {
        // Anonymous blocked -> 401
        mockMvc.perform(post("/api/v1/grading/essay")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "lessonId", lesson.getId(),
                                "content", "我学习汉语。"
                        ))))
                .andExpect(status().isUnauthorized());

        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "essay_writer@example.com",
                                "password", "EssayPass123",
                                "displayName", "Essay Writer"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        String token = objectMapper.readTree(regRes.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();

        // Includes beginner error: 什么 + 吗, uses 学习, misses 名字
        mockMvc.perform(post("/api/v1/grading/essay")
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "lessonId", lesson.getId(),
                                "content", "我学习汉语。你叫什么吗？",
                                "requiredVocab", List.of("学习", "名字")
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.status").value("COMPLETED"))
                .andExpect(jsonPath("$.data.feedback.gradingEngine").value("RULE_BASED_LOCAL"))
                .andExpect(jsonPath("$.data.feedback.usedRequiredVocab[0]").value("学习"))
                .andExpect(jsonPath("$.data.feedback.missingRequiredVocab[0]").value("名字"))
                .andExpect(jsonPath("$.data.feedback.grammarErrors[0].errorType").value("GRAMMAR"));

        // History endpoint returns the persisted submission
        mockMvc.perform(get("/api/v1/grading/submissions")
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(1))
                .andExpect(jsonPath("$.data[0].rawText").value("我学习汉语。你叫什么吗？"));
    }
}
