package com.hanzimaster.curriculum;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class CurriculumControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private CourseRepository courseRepository;

    @Autowired
    private LessonRepository lessonRepository;

    @Autowired
    private HanziCharacterRepository hanziCharacterRepository;

    @Autowired
    private VocabularyRepository vocabularyRepository;

    @Autowired
    private GrammarPointRepository grammarPointRepository;

    private Course course;
    private Lesson lesson1;
    private Lesson lesson6;

    @BeforeEach
    void setUp() {
        course = new Course();
        course.setCode("HANYU_1A_TEST");
        course.setTitle("Hán ngữ 1A Test");
        course.setOrderIndex(1);
        course = courseRepository.save(course);

        lesson1 = new Lesson();
        lesson1.setCourse(course);
        lesson1.setLessonNumber(1);
        lesson1.setOrderIndex(1);
        lesson1.setTitle("你好");
        lesson1.setLessonType(LessonType.PHONETICS);
        lesson1 = lessonRepository.save(lesson1);

        lesson6 = new Lesson();
        lesson6.setCourse(course);
        lesson6.setLessonNumber(6);
        lesson6.setOrderIndex(6);
        lesson6.setTitle("我学习汉语");
        lesson6.setLessonType(LessonType.STANDARD);
        lesson6 = lessonRepository.save(lesson6);

        HanziCharacter ni = new HanziCharacter();
        ni.setCharValue("你");
        ni.setPinyinDefault("nǐ");
        ni.setRadical("亻");
        ni.setStrokeCount(7);
        ni.setMeaningVi("bạn");
        ni.setConfusableChars(List.of("您"));
        ni.setFirstLesson(lesson1);
        hanziCharacterRepository.save(ni);

        HanziCharacter xue = new HanziCharacter();
        xue.setCharValue("学");
        xue.setPinyinDefault("xué");
        xue.setRadical("子");
        xue.setStrokeCount(8);
        xue.setMeaningVi("học");
        xue.setConfusableChars(List.of("字", "觉"));
        xue.setFirstLesson(lesson6);
        hanziCharacterRepository.save(xue);

        Vocabulary v1 = new Vocabulary();
        v1.setLesson(lesson1);
        v1.setSimplified("你");
        v1.setPinyin("nǐ");
        v1.setMeaningVi("bạn");
        v1.setOrderIndex(1);
        vocabularyRepository.save(v1);

        Vocabulary v2 = new Vocabulary();
        v2.setLesson(lesson6);
        v2.setSimplified("学习");
        v2.setPinyin("xuéxí");
        v2.setMeaningVi("học tập");
        v2.setOrderIndex(1);
        vocabularyRepository.save(v2);

        Vocabulary retired = new Vocabulary();
        retired.setLesson(lesson6);
        retired.setSimplified("旧");
        retired.setPinyin("jiù");
        retired.setMeaningVi("cũ");
        retired.setInCurriculum(false);
        vocabularyRepository.save(retired);

        GrammarPoint gp = new GrammarPoint();
        gp.setLesson(lesson6);
        gp.setTitle("Câu hỏi với 什么");
        gp.setPattern("S + V + 什么?");
        gp.setExplanationVi("Dùng để hỏi cái gì.");
        gp.setExamples(List.of(Map.of("zh", "你学习什么？", "pinyin", "Nǐ xuéxí shénme?", "vi", "Bạn học gì?")));
        gp.setOrderIndex(1);
        grammarPointRepository.save(gp);
    }

    @Test
    void healthEndpointReturnsUp() throws Exception {
        mockMvc.perform(get("/api/v1/health"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data.status").value("UP"));
    }

    @Test
    void curriculumEndpointsReturnCoursesLessonsAndCumulativeScope() throws Exception {
        mockMvc.perform(get("/api/v1/curriculum/courses"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.success").value(true))
                .andExpect(jsonPath("$.data[0].code").value("HANYU_1A_TEST"))
                .andExpect(jsonPath("$.data[0].lessonCount").value(2));

        mockMvc.perform(get("/api/v1/curriculum/courses/{courseId}/lessons", course.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.length()").value(2))
                .andExpect(jsonPath("$.data[0].lessonType").value("PHONETICS"))
                .andExpect(jsonPath("$.data[1].lessonType").value("STANDARD"));

        mockMvc.perform(get("/api/v1/curriculum/lessons/{lessonId}", lesson6.getId()))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.title").value("我学习汉语"))
                .andExpect(jsonPath("$.data.newHanziCharacters[0].charValue").value("学"))
                .andExpect(jsonPath("$.data.vocabularies.length()").value(1))
                .andExpect(jsonPath("$.data.vocabularies[0].simplified").value("学习"))
                .andExpect(jsonPath("$.data.grammarPoints[0].pattern").value("S + V + 什么?"))
                .andExpect(jsonPath("$.data.cumulativeStats.totalVocabUpToLesson").value(2))
                .andExpect(jsonPath("$.data.cumulativeStats.totalHanziUpToLesson").value(2));
    }

    @Test
    void missingLessonReturnsNotFound() throws Exception {
        mockMvc.perform(get("/api/v1/curriculum/lessons/999999"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.success").value(false));
    }
}
