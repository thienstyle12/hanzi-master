package com.hanzimaster.admin;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.curriculum.LessonType;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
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

import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.List;
import java.util.Map;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Transactional
class AdminCurriculumControllerTest {

    @Autowired
    private MockMvc mockMvc;

    @Autowired
    private ObjectMapper objectMapper;

    private String loginAsAdmin() throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/auth/login")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "admin@hanzimaster.local",
                                "password", "Admin123!"
                        ))))
                .andExpect(status().isOk())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    private String registerRegularUser() throws Exception {
        MvcResult result = mockMvc.perform(post("/api/v1/auth/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "email", "regular@example.com",
                                "password", "UserPass123",
                                "displayName", "Regular User"
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        return objectMapper.readTree(result.getResponse().getContentAsString())
                .path("data").path("accessToken").asText();
    }

    @Test
    void rbacBlocksAnonymousAndRegularUsers() throws Exception {
        String courseBody = objectMapper.writeValueAsString(Map.of(
                "code", "HANYU_TEST",
                "title", "Test Course",
                "orderIndex", 1
        ));

        mockMvc.perform(post("/api/v1/admin/courses")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(courseBody))
                .andExpect(status().isUnauthorized());

        String userToken = registerRegularUser();
        mockMvc.perform(post("/api/v1/admin/courses")
                        .header("Authorization", "Bearer " + userToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(courseBody))
                .andExpect(status().isForbidden());
    }

    @Test
    void adminCrudAndHanziUpdateFlow() throws Exception {
        String adminToken = loginAsAdmin();

        MvcResult courseRes = mockMvc.perform(post("/api/v1/admin/courses")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "code", "HANYU_1B",
                                "title", "Hán ngữ 1B",
                                "orderIndex", 2
                        ))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.code").value("HANYU_1B"))
                .andReturn();
        long courseId = objectMapper.readTree(courseRes.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        MvcResult lessonRes = mockMvc.perform(post("/api/v1/admin/courses/{courseId}/lessons", courseId)
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "lessonNumber", 1,
                                "orderIndex", 1,
                                "title", "喝茶",
                                "lessonType", LessonType.STANDARD.name()
                        ))))
                .andExpect(status().isCreated())
                .andReturn();
        long lessonId = objectMapper.readTree(lessonRes.getResponse().getContentAsString())
                .path("data").path("id").asLong();

        mockMvc.perform(post("/api/v1/admin/lessons/{lessonId}/vocabularies", lessonId)
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "simplified", "喝茶",
                                "pinyin", "hē chá",
                                "meaningVi", "uống trà"
                        ))))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.data.simplified").value("喝茶"));

        mockMvc.perform(put("/api/v1/admin/hanzi/{charValue}", "茶")
                        .header("Authorization", "Bearer " + adminToken)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(Map.of(
                                "pinyinDefault", "chá",
                                "radical", "艹",
                                "strokeCount", 9,
                                "meaningVi", "trà",
                                "mnemonicVi", "Trên là bộ Thảo (艹) chỉ cây cỏ, dưới là người và cây.",
                                "confusableChars", List.of("余")
                        ))))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.radical").value("艹"))
                .andExpect(jsonPath("$.data.strokeCount").value(9));
    }

    @Test
    void adminCsvImportIsIdempotentAndXlsxImportWorks() throws Exception {
        String adminToken = loginAsAdmin();

        String csv = "\uFEFFcourse_code,lesson_number,lesson_title,lesson_type,simplified,pinyin,part_of_speech,meaning_vi,example_sentence_zh,example_sentence_pinyin,example_sentence_vi\n"
                + "HANYU_CSV,7,你吃什么,STANDARD,吃,chī,Động từ,ăn,你吃什么？,Nǐ chī shénme?,Bạn ăn gì?\n"
                + "HANYU_CSV,7,你吃什么,STANDARD,米饭,mǐfàn,Danh từ,cơm,我吃米饭。,Wǒ chī mǐfàn.,Tôi ăn cơm.\n";

        MockMultipartFile csvFile = new MockMultipartFile(
                "file",
                "lessons.csv",
                "text/csv",
                csv.getBytes(StandardCharsets.UTF_8)
        );

        mockMvc.perform(multipart("/api/v1/admin/import/curriculum")
                        .file(csvFile)
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coursesCreated").value(1))
                .andExpect(jsonPath("$.data.lessonsCreated").value(1))
                .andExpect(jsonPath("$.data.vocabCreated").value(2))
                .andExpect(jsonPath("$.data.hanziAutoCreated").value(3))
                .andExpect(jsonPath("$.data.errors.length()").value(0));

        // Second identical upload updates instead of duplicating
        mockMvc.perform(multipart("/api/v1/admin/import/curriculum")
                        .file(csvFile)
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.coursesCreated").value(0))
                .andExpect(jsonPath("$.data.lessonsCreated").value(0))
                .andExpect(jsonPath("$.data.lessonsUpdated").value(1))
                .andExpect(jsonPath("$.data.vocabCreated").value(0))
                .andExpect(jsonPath("$.data.vocabUpdated").value(2));

        // Excel (.xlsx) upload
        byte[] xlsxBytes;
        try (XSSFWorkbook wb = new XSSFWorkbook(); ByteArrayOutputStream out = new ByteArrayOutputStream()) {
            Sheet sheet = wb.createSheet("Lessons");
            Row header = sheet.createRow(0);
            header.createCell(0).setCellValue("course_code");
            header.createCell(1).setCellValue("lesson_number");
            header.createCell(2).setCellValue("lesson_title");
            header.createCell(3).setCellValue("lesson_type");
            header.createCell(4).setCellValue("simplified");
            header.createCell(5).setCellValue("pinyin");
            header.createCell(6).setCellValue("meaning_vi");

            Row row = sheet.createRow(1);
            row.createCell(0).setCellValue("HANYU_CSV");
            row.createCell(1).setCellValue(8);
            row.createCell(2).setCellValue("苹果多少钱一斤");
            row.createCell(3).setCellValue("STANDARD");
            row.createCell(4).setCellValue("苹果");
            row.createCell(5).setCellValue("píngguǒ");
            row.createCell(6).setCellValue("quả táo");

            wb.write(out);
            xlsxBytes = out.toByteArray();
        }

        MockMultipartFile xlsxFile = new MockMultipartFile(
                "file",
                "lessons.xlsx",
                "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
                xlsxBytes
        );

        MvcResult xlsxRes = mockMvc.perform(multipart("/api/v1/admin/import/curriculum")
                        .file(xlsxFile)
                        .header("Authorization", "Bearer " + adminToken))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.data.lessonsCreated").value(1))
                .andExpect(jsonPath("$.data.vocabCreated").value(1))
                .andExpect(jsonPath("$.data.hanziAutoCreated").value(2))
                .andReturn();

        JsonNode xlsxJson = objectMapper.readTree(xlsxRes.getResponse().getContentAsString());
        assert xlsxJson.path("data").path("errors").isEmpty();
    }
}
