package com.hanzimaster.grading;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class HandwritingGradingControllerTest {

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

    private Lesson lesson;

    @BeforeEach
    void setUp() {
        Course course = new Course();
        course.setCode("HW_COURSE");
        course.setTitle("Handwriting Test Course");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(6);
        lesson.setOrderIndex(6);
        lesson.setTitle("我学习汉语");
        lesson.setLessonType(LessonType.STANDARD);
        lesson = lessonRepository.save(lesson);

        saveHanzi("学", "xué", "học", lesson);
        saveHanzi("习", "xí", "tập", lesson);
        saveHanzi("汉", "hàn", "Hán", lesson);
        saveHanzi("语", "yǔ", "ngữ", lesson);

        saveVocab(lesson, "学习", "xuéxí", "học tập", 1);
        saveVocab(lesson, "汉语", "Hànyǔ", "tiếng Hán", 2);
    }

    private void saveHanzi(String ch, String pinyin, String meaning, Lesson firstLesson) {
        HanziCharacter h = new HanziCharacter();
        h.setCharValue(ch);
        h.setPinyinDefault(pinyin);
        h.setMeaningVi(meaning);
        h.setFirstLesson(firstLesson);
        hanziCharacterRepository.save(h);
    }

    private void saveVocab(Lesson l, String zh, String pinyin, String meaning, int order) {
        Vocabulary v = new Vocabulary();
        v.setLesson(l);
        v.setSimplified(zh);
        v.setPinyin(pinyin);
        v.setMeaningVi(meaning);
        v.setOrderIndex(order);
        vocabularyRepository.save(v);
    }

    private String registerUser(String email) throws Exception {
        MvcResult regRes = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", email,
                                "password", "HandPass123",
                                "displayName", "Paper Writer"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        return objectMapper.readTree(regRes.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void uploadServeCacheSelfCorrectAndValidationFlow() throws Exception {
        String token = registerUser("paper_writer@example.com");
        byte[] fakeJpeg = new byte[]{(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, 0x01, 0x02, 0x03, 0x04};
        MockMultipartFile jpgFile = new MockMultipartFile("file", "note.jpg", "image/jpeg", fakeJpeg);

        // 1. Upload word-list photo -> stores image, increments quota to 1
        MvcResult uploadRes = mockMvc.perform(multipart("/api/v1/grading/handwriting")
                        .file(jpgFile)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("mode", "HANDWRITING_WORD_LIST")
                        .param("targetWords", "学习")
                        .param("targetWords", "汉语")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.feedback.fromCache").value(false))
                .andExpect(jsonPath("$.data.feedback.gradingEngine").value("VISION_DEMO_FALLBACK"))
                .andReturn();

        JsonNode uploadJson = objectMapper.readTree(uploadRes.getResponse().getContentAsString());
        long submissionId = uploadJson.path("data").path("id").asLong();
        String imageUrl = uploadJson.path("data").path("imageUrl").asText();
        assert imageUrl.startsWith("/api/v1/media/handwriting/");

        // Serve uploaded image bytes via MediaController
        mockMvc.perform(get(imageUrl))
                .andExpect(status().isOk())
                .andExpect(content().contentType(MediaType.IMAGE_JPEG));

        mockMvc.perform(get("/api/v1/grading/quota")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.usedToday").value(1));

        // 2. Re-uploading identical bytes hits SHA-256 cache without consuming quota
        mockMvc.perform(multipart("/api/v1/grading/handwriting")
                        .file(jpgFile)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("mode", "HANDWRITING_WORD_LIST")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.feedback.fromCache").value(true));

        mockMvc.perform(get("/api/v1/grading/quota")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.usedToday").value(1));

        // 3. Self-correction re-grades deterministically (1 of 2 words matched -> 50 score, missing chars synced to FSRS)
        mockMvc.perform(post("/api/v1/grading/submissions/{id}/self-correct", submissionId)
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("correctedText", "学习"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.score").value(50))
                .andExpect(jsonPath("$.data.userCorrectedText").value("学习"))
                .andExpect(jsonPath("$.data.feedback.wordResults[0].status").value("CORRECT"))
                .andExpect(jsonPath("$.data.feedback.wordResults[1].status").value("MISSING"));

        // 4. Essay mode upload + self-correction detects beginner grammar error
        byte[] fakePng = new byte[]{(byte) 0x89, 0x50, 0x4E, 0x47, 0x0A, 0x0B};
        MockMultipartFile pngFile = new MockMultipartFile("file", "essay.png", "image/png", fakePng);

        MvcResult essayRes = mockMvc.perform(multipart("/api/v1/grading/handwriting")
                        .file(pngFile)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("mode", "HANDWRITING_ESSAY")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andReturn();
        long essaySubId = objectMapper.readTree(essayRes.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        mockMvc.perform(post("/api/v1/grading/submissions/{id}/self-correct", essaySubId)
                        .header("Authorization", "Bearer " + token)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("correctedText", "我学习汉语。你叫什么吗？"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.feedback.essayFeedback.grammarErrors[0].errorType").value("GRAMMAR"));

        // History returns both submissions
        mockMvc.perform(get("/api/v1/grading/handwriting/history")
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(2));

        // 5. Unsupported MIME type -> 400 Bad Request
        MockMultipartFile txtFile = new MockMultipartFile(
                "file", "bad.txt", "text/plain", "not-an-image".getBytes(StandardCharsets.UTF_8)
        );
        mockMvc.perform(multipart("/api/v1/grading/handwriting")
                        .file(txtFile)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("mode", "HANDWRITING_WORD_LIST")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));

        // 6. Full-sentence handwriting canvas grading -> 200 OK (CANVAS_SELF_CHECK without API key)
        MockMultipartFile canvasJpg = new MockMultipartFile(
                "file",
                "sentence-canvas.jpg",
                "image/jpeg",
                new byte[]{(byte) 0xFF, (byte) 0xD8, (byte) 0xFF, (byte) 0xE0, 0x00, 0x10}
        );
        mockMvc.perform(multipart("/api/v1/grading/sentence-canvas")
                        .file(canvasJpg)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("expectedSentence", "你好吗？")
                        .param("blindMode", "true")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.gradingSource").value("CANVAS_SELF_CHECK"))
                .andExpect(jsonPath("$.data.blindMode").value(true))
                .andExpect(jsonPath("$.data.charResults.length()").value(3))
                .andExpect(jsonPath("$.data.charResults[0].expectedChar").value("你"))
                .andExpect(jsonPath("$.data.charResults[2].expectedChar").value("吗"))
                .andExpect(jsonPath("$.data.streakDays").value(1));

        // 7. Blank expectedSentence on sentence-canvas -> 400 Bad Request
        mockMvc.perform(multipart("/api/v1/grading/sentence-canvas")
                        .file(canvasJpg)
                        .param("lessonId", String.valueOf(lesson.getId()))
                        .param("expectedSentence", "   ")
                        .param("blindMode", "true")
                        .header("Authorization", "Bearer " + token))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }
}
