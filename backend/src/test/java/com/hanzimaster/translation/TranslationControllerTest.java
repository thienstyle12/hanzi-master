package com.hanzimaster.translation;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationDirection;
import com.hanzimaster.translation.dto.TranslationDtos.TranslationResultDto;
import com.hanzimaster.translation.dto.TranslationDtos.VocabBreakdownItem;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class TranslationControllerTest {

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

    @MockitoBean
    private TranslationEngine translationEngine;

    @Test
    void statusEndpointReturnsAiAvailability() throws Exception {
        when(translationEngine.isAiEnabled()).thenReturn(true);
        when(translationEngine.getModel()).thenReturn("gemini-3.5-flash-lite");

        mockMvc.perform(get("/api/v1/translate/status"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.aiEnabled").value(true))
                .andExpect(jsonPath("$.data.model").value("gemini-3.5-flash-lite"));
    }

    @Test
    void translateTextUsesAiWhenAvailableAndFallsBackToLocalDictionary() throws Exception {
        TranslationResultDto aiDto = new TranslationResultDto(
                "TEXT",
                "今天天气很好",
                "zh",
                "vi",
                "Hôm nay thời tiết rất đẹp",
                "Jīntiān tiānqì hěn hǎo",
                List.of(new VocabBreakdownItem("天气", "tiānqì", "thời tiết", "Danh từ HSK 1")),
                "Tính từ 很好 dùng trực tiếp làm vị ngữ.",
                List.of("Thời tiết hôm nay thật dễ chịu"),
                "GEMINI_AI"
        );
        when(translationEngine.translateText(eq("今天天气很好"), eq(TranslationDirection.AUTO)))
                .thenReturn(Optional.of(aiDto));

        mockMvc.perform(post("/api/v1/translate/text")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "text", "今天天气很好",
                                "direction", "AUTO"
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.engine").value("GEMINI_AI"))
                .andExpect(jsonPath("$.data.translatedText").value("Hôm nay thời tiết rất đẹp"))
                .andExpect(jsonPath("$.data.pinyin").value("Jīntiān tiānqì hěn hǎo"))
                .andExpect(jsonPath("$.data.vocabBreakdown[0].hanzi").value("天气"));

        // Local dictionary fallback when AI is unavailable
        Course course = new Course();
        course.setCode("TRANS_TEST");
        course.setTitle("Translate Test");
        course.setOrderIndex(99);
        course = courseRepository.save(course);

        Lesson lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(1);
        lesson.setOrderIndex(1);
        lesson.setTitle("你好");
        lesson.setLessonType(LessonType.PHONETICS);
        lesson = lessonRepository.save(lesson);

        Vocabulary v1 = new Vocabulary();
        v1.setLesson(lesson);
        v1.setSimplified("你好");
        v1.setPinyin("nǐ hǎo");
        v1.setMeaningVi("xin chào");
        v1.setOrderIndex(1);
        vocabularyRepository.save(v1);

        when(translationEngine.translateText(eq("你好"), any()))
                .thenReturn(Optional.empty());

        mockMvc.perform(post("/api/v1/translate/text")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("text", "你好"))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.engine").value("LOCAL_DICTIONARY"))
                .andExpect(jsonPath("$.data.translatedText").value("xin chào"))
                .andExpect(jsonPath("$.data.pinyin").value("nǐ hǎo"));

        // Blank text validation -> 400
        mockMvc.perform(post("/api/v1/translate/text")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of("text", "   "))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void translateImageValidatesFileAndReturnsVisionTranslation() throws Exception {
        MockMultipartFile image = new MockMultipartFile(
                "file",
                "sign.jpg",
                "image/jpeg",
                new byte[]{1, 2, 3, 4}
        );

        when(translationEngine.translateImage(any(), eq("image/jpeg"), eq(TranslationDirection.ZH_TO_VI)))
                .thenReturn(Optional.of(new TranslationResultDto(
                        "IMAGE",
                        "欢迎光临",
                        "zh",
                        "vi",
                        "Chào mừng quý khách",
                        "Huānyíng guānglín",
                        List.of(new VocabBreakdownItem("欢迎", "huānyíng", "chào mừng", "Từ lịch sự ở cửa hàng")),
                        "Biển chào trước cửa hàng Trung Quốc.",
                        List.of("Hân hạnh đón tiếp"),
                        "GEMINI_VISION"
                )));

        mockMvc.perform(multipart("/api/v1/translate/image")
                        .file(image)
                        .param("direction", "ZH_TO_VI"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.mode").value("IMAGE"))
                .andExpect(jsonPath("$.data.engine").value("GEMINI_VISION"))
                .andExpect(jsonPath("$.data.sourceText").value("欢迎光临"))
                .andExpect(jsonPath("$.data.translatedText").value("Chào mừng quý khách"));

        // Invalid MIME type -> 400
        MockMultipartFile invalidFile = new MockMultipartFile(
                "file",
                "notes.txt",
                "text/plain",
                "hello".getBytes()
        );
        mockMvc.perform(multipart("/api/v1/translate/image").file(invalidFile))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }

    @Test
    void translateVoiceNormalizesCodecMimeAndReturnsAudioTranslation() throws Exception {
        MockMultipartFile audio = new MockMultipartFile(
                "file",
                "recording.webm",
                "audio/webm;codecs=opus",
                new byte[]{10, 20, 30}
        );

        when(translationEngine.translateAudio(any(), eq("audio/webm"), eq(TranslationDirection.AUTO)))
                .thenReturn(Optional.of(new TranslationResultDto(
                        "VOICE",
                        "请问，洗手间在哪里？",
                        "zh",
                        "vi",
                        "Xin hỏi, nhà vệ sinh ở đâu ạ?",
                        "Qǐngwèn, xǐshǒujiān zài nǎlǐ?",
                        List.of(new VocabBreakdownItem("请问", "qǐngwèn", "xin hỏi", "Cụm mở đầu câu hỏi lịch sự")),
                        "Câu hỏi vị trí với 在哪里.",
                        List.of(),
                        "GEMINI_AUDIO"
                )));

        mockMvc.perform(multipart("/api/v1/translate/voice")
                        .file(audio)
                        .param("direction", "AUTO"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.mode").value("VOICE"))
                .andExpect(jsonPath("$.data.engine").value("GEMINI_AUDIO"))
                .andExpect(jsonPath("$.data.sourceText").value("请问，洗手间在哪里？"))
                .andExpect(jsonPath("$.data.translatedText").value("Xin hỏi, nhà vệ sinh ở đâu ạ?"));

        // Empty audio -> 400
        MockMultipartFile emptyAudio = new MockMultipartFile(
                "file",
                "empty.webm",
                "audio/webm",
                new byte[0]
        );
        mockMvc.perform(multipart("/api/v1/translate/voice").file(emptyAudio))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.success").value(false));
    }
}
