package com.hanzimaster.exam;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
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

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class MockExamControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    @Autowired
    private MockExamRepository mockExamRepository;

    @Autowired
    private MockExamQuestionRepository mockExamQuestionRepository;

    private MockExam exam;

    @BeforeEach
    void setUp() {
        exam = new MockExam();
        exam.setCode("HSK1_TEST_01");
        exam.setTitle("Đề thi thử HSK 1 Test");
        exam.setHskLevel("HSK1_V3");
        exam.setDescription("Đề kiểm tra tự động");
        exam.setListeningDurationSec(900);
        exam.setReadingDurationSec(1500);
        exam.setTotalQuestions(3);
        exam.setPassScore(10);
        exam.setOrderIndex(1);
        exam = mockExamRepository.save(exam);

        MockExamQuestion q1 = new MockExamQuestion();
        q1.setExam(exam);
        q1.setQuestionNumber(1);
        q1.setSection(ExamSection.LISTENING);
        q1.setPartNumber(1);
        q1.setPartTitle("Nghe Phần 1");
        q1.setQuestionType("TRUE_FALSE");
        q1.setAudioScriptZh("哥哥早上起床。");
        q1.setAudioScriptPinyin("Gēge zǎoshang qǐchuáng.");
        q1.setVisualScene(Map.of("emoji", "🛏️", "captionVi", "Thức dậy"));
        q1.setOptions(List.of(Map.of("key", "TRUE", "labelVi", "Đúng"), Map.of("key", "FALSE", "labelVi", "Sai")));
        q1.setCorrectAnswer("TRUE");
        q1.setExplanationVi("Khớp nội dung thức dậy.");
        q1.setPoints(5);
        mockExamQuestionRepository.save(q1);

        MockExamQuestion q2 = new MockExamQuestion();
        q2.setExam(exam);
        q2.setQuestionNumber(2);
        q2.setSection(ExamSection.READING);
        q2.setPartNumber(4);
        q2.setPartTitle("Đọc Phần 4 ★");
        q2.setQuestionType("STAR_QA");
        q2.setPromptZh("我去超市买苹果。\n★ 他去哪儿？");
        q2.setPromptPinyin("Wǒ qù chāoshì mǎi píngguǒ.");
        q2.setOptions(List.of(
                Map.of("key", "A", "labelZh", "超市"),
                Map.of("key", "B", "labelZh", "医院")
        ));
        q2.setCorrectAnswer("A");
        q2.setExplanationVi("Câu văn ghi rõ đi 超市.");
        q2.setPoints(5);
        mockExamQuestionRepository.save(q2);

        MockExamQuestion q3 = new MockExamQuestion();
        q3.setExam(exam);
        q3.setQuestionNumber(3);
        q3.setSection(ExamSection.READING);
        q3.setPartNumber(4);
        q3.setPartTitle("Đọc Phần 4 ★");
        q3.setQuestionType("CLOZE");
        q3.setPromptZh("老师，____好！");
        q3.setOptions(List.of(
                Map.of("key", "A", "labelZh", "您"),
                Map.of("key", "B", "labelZh", "它")
        ));
        q3.setCorrectAnswer("A");
        q3.setExplanationVi("Dùng kính ngữ 您.");
        q3.setPoints(5);
        mockExamQuestionRepository.save(q3);
    }

    @Test
    void listAndGetExamDoesNotLeakCorrectAnswers() throws Exception {
        mockMvc.perform(get("/api/v1/exams"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data[0].code").value("HSK1_TEST_01"))
                .andExpect(jsonPath("$.data[0].totalQuestions").value(3))
                .andExpect(jsonPath("$.data[0].listeningDurationSec").value(900))
                .andExpect(jsonPath("$.data[0].readingDurationSec").value(1500));

        mockMvc.perform(get("/api/v1/exams/{examId}", exam.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.questions", hasSize(3)))
                .andExpect(jsonPath("$.data.questions[0].correctAnswer").doesNotExist())
                .andExpect(jsonPath("$.data.questions[0].explanationVi").doesNotExist())
                .andExpect(jsonPath("$.data.questions[0].audioScriptZh").value("哥哥早上起床。"));
    }

    @Test
    void submitExamGradesScoresBuildsPartBreakdownAndSavesAttempt() throws Exception {
        // Register user to obtain JWT
        MvcResult regResult = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "examtaker@example.com",
                                "password", "Secret123",
                                "displayName", "Exam Taker"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        JsonNode regJson = objectMapper.readTree(regResult.getResponse().getContentAsString());
        String jwt = regJson.path("data").path("accessToken").asText();

        // Submit 2 right (Q1 TRUE, Q2 A) and 1 wrong (Q3 B) -> 10/15, passScore=10 -> passed=true
        String submitBody = objectMapper.writeValueAsString(Map.of(
                "answers", Map.of(1, "TRUE", 2, "A", 3, "B"),
                "durationSeconds", 185
        ));

        mockMvc.perform(post("/api/v1/exams/{examId}/submit", exam.getId())
                        .header("Authorization", "Bearer " + jwt)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(submitBody))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.attemptId").isNumber())
                .andExpect(jsonPath("$.data.listeningScore").value(5))
                .andExpect(jsonPath("$.data.readingScore").value(5))
                .andExpect(jsonPath("$.data.totalScore").value(10))
                .andExpect(jsonPath("$.data.maxScore").value(15))
                .andExpect(jsonPath("$.data.passed").value(true))
                .andExpect(jsonPath("$.data.correctCount").value(2))
                .andExpect(jsonPath("$.data.partBreakdowns", hasSize(2)))
                .andExpect(jsonPath("$.data.reviews[0].correct").value(true))
                .andExpect(jsonPath("$.data.reviews[2].correct").value(false))
                .andExpect(jsonPath("$.data.reviews[2].correctAnswer").value("A"))
                .andExpect(jsonPath("$.data.reviews[2].explanationVi").value("Dùng kính ngữ 您."));

        mockMvc.perform(get("/api/v1/exams/attempts/me")
                        .header("Authorization", "Bearer " + jwt))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data", hasSize(1)))
                .andExpect(jsonPath("$.data[0].totalScore").value(10))
                .andExpect(jsonPath("$.data[0].passed").value(true));
    }

    @Test
    void attemptsEndpointRequiresAuthentication() throws Exception {
        mockMvc.perform(get("/api/v1/exams/attempts/me"))
                .andExpect(status().isUnauthorized());
    }
}
