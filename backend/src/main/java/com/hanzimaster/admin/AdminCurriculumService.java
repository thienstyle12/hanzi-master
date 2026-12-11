package com.hanzimaster.admin;

import com.hanzimaster.admin.dto.AdminDtos.*;
import com.hanzimaster.common.DuplicateResourceException;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.curriculum.dto.CurriculumDtos.*;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class AdminCurriculumService {

    private final CourseRepository courseRepository;
    private final LessonRepository lessonRepository;
    private final VocabularyRepository vocabularyRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabHanziMapRepository vocabHanziMapRepository;
    private final GrammarPointRepository grammarPointRepository;

    @Transactional
    public CourseSummaryDto createCourse(CourseUpsertRequest request) {
        String code = request.code().trim().toUpperCase();
        if (courseRepository.findByCode(code).isPresent()) {
            throw new DuplicateResourceException("Mã khóa học đã tồn tại: " + code);
        }
        Course course = new Course();
        course.setCode(code);
        course.setTitle(request.title().trim());
        course.setDescription(trimToNull(request.description()));
        course.setOrderIndex(request.orderIndex());
        course = courseRepository.save(course);
        return toCourseSummary(course);
    }

    @Transactional
    public CourseSummaryDto updateCourse(Long courseId, CourseUpsertRequest request) {
        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học id=" + courseId));
        String code = request.code().trim().toUpperCase();
        courseRepository.findByCode(code)
                .filter(existing -> !existing.getId().equals(courseId))
                .ifPresent(existing -> {
                    throw new DuplicateResourceException("Mã khóa học đã tồn tại: " + code);
                });
        course.setCode(code);
        course.setTitle(request.title().trim());
        course.setDescription(trimToNull(request.description()));
        course.setOrderIndex(request.orderIndex());
        course = courseRepository.save(course);
        return toCourseSummary(course);
    }

    @Transactional
    public LessonSummaryDto createLesson(Long courseId, LessonUpsertRequest request) {
        Course course = courseRepository.findById(courseId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy khóa học id=" + courseId));
        if (lessonRepository.findByCourseIdAndLessonNumber(courseId, request.lessonNumber()).isPresent()) {
            throw new DuplicateResourceException("Bài số " + request.lessonNumber() + " đã tồn tại trong khóa học này");
        }
        Lesson lesson = new Lesson();
        lesson.setCourse(course);
        lesson.setLessonNumber(request.lessonNumber());
        lesson.setOrderIndex(request.orderIndex());
        lesson.setTitle(request.title().trim());
        lesson.setLessonType(request.lessonType());
        lesson.setSummary(trimToNull(request.summary()));
        lesson = lessonRepository.save(lesson);
        return toLessonSummary(lesson);
    }

    @Transactional
    public LessonSummaryDto updateLesson(Long lessonId, LessonUpsertRequest request) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));
        lessonRepository.findByCourseIdAndLessonNumber(lesson.getCourse().getId(), request.lessonNumber())
                .filter(existing -> !existing.getId().equals(lessonId))
                .ifPresent(existing -> {
                    throw new DuplicateResourceException("Bài số " + request.lessonNumber() + " đã tồn tại trong khóa học này");
                });
        lesson.setLessonNumber(request.lessonNumber());
        lesson.setOrderIndex(request.orderIndex());
        lesson.setTitle(request.title().trim());
        lesson.setLessonType(request.lessonType());
        lesson.setSummary(trimToNull(request.summary()));
        lesson = lessonRepository.save(lesson);
        return toLessonSummary(lesson);
    }

    @Transactional
    public void deleteLesson(Long lessonId) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));
        lessonRepository.delete(lesson);
    }

    @Transactional
    public VocabularyDto addVocabulary(Long lessonId, VocabCreateRequest request) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        String simplified = request.simplified().trim();
        Vocabulary vocab = vocabularyRepository.findByLessonIdAndSimplified(lessonId, simplified)
                .orElseGet(Vocabulary::new);

        vocab.setLesson(lesson);
        vocab.setSimplified(simplified);
        vocab.setPinyin(request.pinyin().trim());
        vocab.setPartOfSpeech(trimToNull(request.partOfSpeech()));
        vocab.setMeaningVi(request.meaningVi().trim());
        vocab.setExampleSentenceZh(trimToNull(request.exampleSentenceZh()));
        vocab.setExampleSentencePinyin(trimToNull(request.exampleSentencePinyin()));
        vocab.setExampleSentenceVi(trimToNull(request.exampleSentenceVi()));
        if (request.orderIndex() != null) {
            vocab.setOrderIndex(request.orderIndex());
        } else if (vocab.getId() == null) {
            vocab.setOrderIndex((int) vocabularyRepository.countByLessonId(lessonId) + 1);
        }

        vocab = vocabularyRepository.save(vocab);
        syncVocabHanziLinks(vocab, lesson);
        return toVocabularyDto(vocab);
    }

    @Transactional
    public void deleteVocabulary(Long vocabId) {
        Vocabulary vocab = vocabularyRepository.findById(vocabId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy từ vựng id=" + vocabId));
        vocabHanziMapRepository.deleteByVocabularyId(vocabId);
        vocabHanziMapRepository.flush();
        vocabularyRepository.delete(vocab);
    }

    @Transactional
    public HanziCharacterDto updateHanzi(String charValue, HanziUpdateRequest request) {
        HanziCharacter hanzi = hanziCharacterRepository.findById(charValue.trim())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy chữ Hán: " + charValue));

        hanzi.setPinyinDefault(request.pinyinDefault().trim());
        hanzi.setRadical(trimToNull(request.radical()));
        hanzi.setStrokeCount(request.strokeCount());
        hanzi.setDecomposition(trimToNull(request.decomposition()));
        hanzi.setMeaningVi(request.meaningVi().trim());
        hanzi.setMnemonicVi(trimToNull(request.mnemonicVi()));
        hanzi.setConfusableChars(request.confusableChars() != null
                ? request.confusableChars().stream()
                .map(String::trim)
                .filter(s -> !s.isEmpty())
                .toList()
                : new ArrayList<>());

        hanzi = hanziCharacterRepository.save(hanzi);
        return new HanziCharacterDto(
                hanzi.getCharValue(),
                hanzi.getPinyinDefault(),
                hanzi.getRadical(),
                hanzi.getStrokeCount(),
                hanzi.getDecomposition(),
                hanzi.getMeaningVi(),
                hanzi.getMnemonicVi(),
                hanzi.getConfusableChars()
        );
    }

    @Transactional
    public GrammarPointDto addGrammarPoint(Long lessonId, GrammarCreateRequest request) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        GrammarPoint gp = new GrammarPoint();
        gp.setLesson(lesson);
        gp.setTitle(request.title().trim());
        gp.setPattern(request.pattern().trim());
        gp.setExplanationVi(request.explanationVi().trim());
        gp.setExamples(request.examples() != null ? request.examples() : new ArrayList<>());
        gp.setOrderIndex(request.orderIndex() != null
                ? request.orderIndex()
                : grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lessonId).size() + 1);

        gp = grammarPointRepository.save(gp);
        return new GrammarPointDto(gp.getId(), gp.getTitle(), gp.getPattern(), gp.getExplanationVi(), gp.getExamples());
    }

    @Transactional
    public void deleteGrammarPoint(Long grammarId) {
        GrammarPoint gp = grammarPointRepository.findById(grammarId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy điểm ngữ pháp id=" + grammarId));
        grammarPointRepository.delete(gp);
    }

    @Transactional
    public int syncVocabHanziLinks(Vocabulary vocab, Lesson lesson) {
        vocabHanziMapRepository.deleteByVocabularyId(vocab.getId());
        vocabHanziMapRepository.flush();

        List<String> hanChars = vocab.getSimplified().codePoints()
                .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                .mapToObj(cp -> new String(Character.toChars(cp)))
                .toList();

        int autoCreated = 0;
        for (int i = 0; i < hanChars.size(); i++) {
            String ch = hanChars.get(i);
            HanziCharacter hanzi = hanziCharacterRepository.findById(ch).orElse(null);
            if (hanzi == null) {
                hanzi = new HanziCharacter();
                hanzi.setCharValue(ch);
                hanzi.setPinyinDefault(hanChars.size() == 1 ? vocab.getPinyin() : "?");
                hanzi.setMeaningVi(hanChars.size() == 1 ? vocab.getMeaningVi() : "Trong từ: " + vocab.getSimplified());
                hanzi.setFirstLesson(lesson);
                hanzi = hanziCharacterRepository.save(hanzi);
                autoCreated++;
            }

            VocabHanziMap link = new VocabHanziMap();
            link.setId(new VocabHanziMap.VocabHanziMapId(vocab.getId(), i + 1));
            link.setVocabulary(vocab);
            link.setHanziCharacter(hanzi);
            vocabHanziMapRepository.save(link);
        }
        return autoCreated;
    }

    private CourseSummaryDto toCourseSummary(Course course) {
        return new CourseSummaryDto(
                course.getId(),
                course.getCode(),
                course.getTitle(),
                course.getDescription(),
                course.getOrderIndex(),
                lessonRepository.countByCourseId(course.getId())
        );
    }

    private LessonSummaryDto toLessonSummary(Lesson lesson) {
        return new LessonSummaryDto(
                lesson.getId(),
                lesson.getLessonNumber(),
                lesson.getOrderIndex(),
                lesson.getTitle(),
                lesson.getLessonType(),
                lesson.getSummary(),
                vocabularyRepository.countByLessonId(lesson.getId()),
                hanziCharacterRepository.countByFirstLessonId(lesson.getId())
        );
    }

    private static VocabularyDto toVocabularyDto(Vocabulary v) {
        return new VocabularyDto(
                v.getId(),
                v.getSimplified(),
                v.getPinyin(),
                v.getPartOfSpeech(),
                v.getMeaningVi(),
                v.getAudioUrl(),
                v.getExampleSentenceZh(),
                v.getExampleSentencePinyin(),
                v.getExampleSentenceVi()
        );
    }

    private static String trimToNull(String value) {
        if (value == null) return null;
        String trimmed = value.trim();
        return trimmed.isEmpty() ? null : trimmed;
    }
}
