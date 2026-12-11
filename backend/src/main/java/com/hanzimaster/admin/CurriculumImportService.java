package com.hanzimaster.admin;

import com.hanzimaster.admin.dto.AdminDtos.ImportResultDto;
import com.hanzimaster.admin.dto.AdminDtos.ImportRowError;
import com.hanzimaster.curriculum.*;
import lombok.RequiredArgsConstructor;
import org.apache.commons.csv.CSVFormat;
import org.apache.commons.csv.CSVParser;
import org.apache.commons.csv.CSVRecord;
import org.apache.poi.ss.usermodel.DataFormatter;
import org.apache.poi.ss.usermodel.Row;
import org.apache.poi.ss.usermodel.Sheet;
import org.apache.poi.xssf.usermodel.XSSFWorkbook;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.io.InputStream;
import java.io.StringReader;
import java.nio.charset.StandardCharsets;
import java.util.*;

@Service
@RequiredArgsConstructor
public class CurriculumImportService {

    private static final List<String> REQUIRED_HEADERS = List.of(
            "course_code",
            "lesson_number",
            "lesson_title",
            "lesson_type",
            "simplified",
            "pinyin",
            "meaning_vi"
    );

    private final CourseRepository courseRepository;
    private final LessonRepository lessonRepository;
    private final VocabularyRepository vocabularyRepository;
    private final AdminCurriculumService adminCurriculumService;

    private record ParsedRow(int rowNumber, Map<String, String> values) {
    }

    @Transactional
    public ImportResultDto importFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new IllegalArgumentException("Vui lòng chọn file CSV hoặc Excel (.xlsx) không rỗng");
        }

        String filename = Optional.ofNullable(file.getOriginalFilename()).orElse("").toLowerCase(Locale.ROOT);
        List<ParsedRow> rows;
        try {
            if (filename.endsWith(".csv")) {
                rows = parseCsv(file.getBytes());
            } else if (filename.endsWith(".xlsx")) {
                try (InputStream is = file.getInputStream()) {
                    rows = parseXlsx(is);
                }
            } else {
                throw new IllegalArgumentException("Chỉ hỗ trợ định dạng .csv hoặc .xlsx");
            }
        } catch (IOException ex) {
            throw new IllegalArgumentException("Không thể đọc file upload: " + ex.getMessage());
        }

        int coursesCreated = 0;
        Set<Long> createdLessonIds = new HashSet<>();
        Set<Long> updatedLessonIds = new HashSet<>();
        int vocabCreated = 0;
        int vocabUpdated = 0;
        int hanziAutoCreated = 0;
        List<ImportRowError> errors = new ArrayList<>();

        for (ParsedRow row : rows) {
            try {
                Map<String, String> v = row.values();
                String courseCode = requireText(v, "course_code").toUpperCase(Locale.ROOT);
                int lessonNumber = parsePositiveInt(requireText(v, "lesson_number"), "lesson_number");
                String lessonTitle = requireText(v, "lesson_title");
                LessonType lessonType = parseLessonType(requireText(v, "lesson_type"));
                String simplified = requireText(v, "simplified");
                String pinyin = requireText(v, "pinyin");
                String meaningVi = requireText(v, "meaning_vi");

                Course course = courseRepository.findByCode(courseCode).orElse(null);
                if (course == null) {
                    course = new Course();
                    course.setCode(courseCode);
                    String customCourseTitle = optionalText(v, "course_title");
                    course.setTitle(customCourseTitle != null ? customCourseTitle : courseCode);
                    course.setOrderIndex((int) courseRepository.count() + 1);
                    course = courseRepository.save(course);
                    coursesCreated++;
                }

                Lesson lesson = lessonRepository.findByCourseIdAndLessonNumber(course.getId(), lessonNumber).orElse(null);
                if (lesson == null) {
                    lesson = new Lesson();
                    lesson.setCourse(course);
                    lesson.setLessonNumber(lessonNumber);
                    lesson.setOrderIndex(lessonNumber);
                    lesson.setTitle(lessonTitle);
                    lesson.setLessonType(lessonType);
                    lesson = lessonRepository.save(lesson);
                    createdLessonIds.add(lesson.getId());
                } else {
                    lesson.setTitle(lessonTitle);
                    lesson.setLessonType(lessonType);
                    lesson = lessonRepository.save(lesson);
                    if (!createdLessonIds.contains(lesson.getId())) {
                        updatedLessonIds.add(lesson.getId());
                    }
                }

                Vocabulary vocab = vocabularyRepository.findByLessonIdAndSimplified(lesson.getId(), simplified).orElse(null);
                boolean isNewVocab = (vocab == null);
                if (vocab == null) {
                    vocab = new Vocabulary();
                    vocab.setLesson(lesson);
                    vocab.setSimplified(simplified);
                    vocab.setOrderIndex((int) vocabularyRepository.countByLessonId(lesson.getId()) + 1);
                }
                vocab.setPinyin(pinyin);
                vocab.setPartOfSpeech(optionalText(v, "part_of_speech"));
                vocab.setMeaningVi(meaningVi);
                vocab.setExampleSentenceZh(optionalText(v, "example_sentence_zh"));
                vocab.setExampleSentencePinyin(optionalText(v, "example_sentence_pinyin"));
                vocab.setExampleSentenceVi(optionalText(v, "example_sentence_vi"));

                vocab = vocabularyRepository.save(vocab);
                if (isNewVocab) {
                    vocabCreated++;
                } else {
                    vocabUpdated++;
                }

                hanziAutoCreated += adminCurriculumService.syncVocabHanziLinks(vocab, lesson);
            } catch (IllegalArgumentException ex) {
                errors.add(new ImportRowError(row.rowNumber(), ex.getMessage()));
            }
        }

        return new ImportResultDto(
                rows.size(),
                coursesCreated,
                createdLessonIds.size(),
                updatedLessonIds.size(),
                vocabCreated,
                vocabUpdated,
                hanziAutoCreated,
                errors
        );
    }

    public byte[] generateCsvTemplate() {
        String csv = """
                \uFEFFcourse_code,lesson_number,lesson_title,lesson_type,simplified,pinyin,part_of_speech,meaning_vi,example_sentence_zh,example_sentence_pinyin,example_sentence_vi
                HANYU_1A,7,你吃什么,STANDARD,吃,chī,Động từ,ăn,你吃什么？,Nǐ chī shénme?,Bạn ăn gì?
                HANYU_1A,7,你吃什么,STANDARD,米饭,mǐfàn,Danh từ,cơm,我吃米饭。,Wǒ chī mǐfàn.,Tôi ăn cơm.
                HANYU_1A,7,你吃什么,STANDARD,面条,miàntiáo,Danh từ,mì sợi,他吃面条。,Tā chī miàntiáo.,Anh ấy ăn mì.
                HANYU_1A,7,你吃什么,STANDARD,喝,hē,Động từ,uống,你喝茶吗？,Nǐ hē chá ma?,Bạn uống trà không?
                """;
        return csv.getBytes(StandardCharsets.UTF_8);
    }

    private List<ParsedRow> parseCsv(byte[] rawBytes) throws IOException {
        String content = new String(rawBytes, StandardCharsets.UTF_8);
        if (content.startsWith("\uFEFF")) {
            content = content.substring(1);
        }

        CSVFormat format = CSVFormat.DEFAULT.builder()
                .setHeader()
                .setSkipHeaderRecord(true)
                .setIgnoreEmptyLines(true)
                .setTrim(true)
                .get();

        try (CSVParser parser = CSVParser.parse(new StringReader(content), format)) {
            Map<String, String> headerAlias = new LinkedHashMap<>();
            for (String h : parser.getHeaderNames()) {
                headerAlias.put(h.trim().toLowerCase(Locale.ROOT), h);
            }
            validateHeaders(headerAlias.keySet());

            List<ParsedRow> result = new ArrayList<>();
            for (CSVRecord record : parser) {
                Map<String, String> values = new LinkedHashMap<>();
                for (Map.Entry<String, String> entry : headerAlias.entrySet()) {
                    String val = record.isMapped(entry.getValue()) ? record.get(entry.getValue()) : "";
                    values.put(entry.getKey(), val != null ? val.trim() : "");
                }
                if (values.values().stream().allMatch(String::isEmpty)) {
                    continue;
                }
                result.add(new ParsedRow((int) record.getRecordNumber() + 1, values));
            }
            return result;
        }
    }

    private List<ParsedRow> parseXlsx(InputStream inputStream) throws IOException {
        try (XSSFWorkbook workbook = new XSSFWorkbook(inputStream)) {
            if (workbook.getNumberOfSheets() == 0) {
                throw new IllegalArgumentException("File Excel không có sheet nào");
            }
            Sheet sheet = workbook.getSheetAt(0);
            Row headerRow = sheet.getRow(0);
            if (headerRow == null) {
                throw new IllegalArgumentException("File Excel thiếu dòng tiêu đề (row 1)");
            }

            DataFormatter formatter = new DataFormatter();
            Map<Integer, String> headersByCol = new LinkedHashMap<>();
            for (int c = 0; c < headerRow.getLastCellNum(); c++) {
                String name = formatter.formatCellValue(headerRow.getCell(c)).trim().toLowerCase(Locale.ROOT);
                if (!name.isEmpty()) {
                    headersByCol.put(c, name);
                }
            }
            validateHeaders(new HashSet<>(headersByCol.values()));

            List<ParsedRow> result = new ArrayList<>();
            for (int r = 1; r <= sheet.getLastRowNum(); r++) {
                Row row = sheet.getRow(r);
                if (row == null) {
                    continue;
                }
                Map<String, String> values = new LinkedHashMap<>();
                boolean hasAnyValue = false;
                for (Map.Entry<Integer, String> entry : headersByCol.entrySet()) {
                    String cellVal = formatter.formatCellValue(row.getCell(entry.getKey())).trim();
                    if (!cellVal.isEmpty()) {
                        hasAnyValue = true;
                    }
                    values.put(entry.getValue(), cellVal);
                }
                if (hasAnyValue) {
                    result.add(new ParsedRow(r + 1, values));
                }
            }
            return result;
        }
    }

    private static void validateHeaders(Set<String> presentHeaders) {
        List<String> missing = REQUIRED_HEADERS.stream()
                .filter(req -> !presentHeaders.contains(req))
                .toList();
        if (!missing.isEmpty()) {
            throw new IllegalArgumentException("Thiếu cột bắt buộc: " + String.join(", ", missing));
        }
    }

    private static String requireText(Map<String, String> values, String key) {
        String val = values.get(key);
        if (val == null || val.isBlank()) {
            throw new IllegalArgumentException("Thiếu giá trị cột '" + key + "'");
        }
        return val.trim();
    }

    private static String optionalText(Map<String, String> values, String key) {
        String val = values.get(key);
        if (val == null) return null;
        String trimmed = val.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }

    private static int parsePositiveInt(String raw, String field) {
        try {
            int val = Integer.parseInt(raw);
            if (val < 1) {
                throw new IllegalArgumentException("Cột '" + field + "' phải >= 1");
            }
            return val;
        } catch (NumberFormatException ex) {
            throw new IllegalArgumentException("Cột '" + field + "' phải là số nguyên: " + raw);
        }
    }

    private static LessonType parseLessonType(String raw) {
        try {
            return LessonType.valueOf(raw.trim().toUpperCase(Locale.ROOT));
        } catch (IllegalArgumentException ex) {
            throw new IllegalArgumentException("lesson_type không hợp lệ (chỉ nhận PHONETICS hoặc STANDARD): " + raw);
        }
    }
}
