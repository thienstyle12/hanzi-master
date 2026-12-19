package com.hanzimaster.exercise;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.exercise.dto.ExerciseDtos.*;
import com.hanzimaster.grading.GeminiEssayGrader;
import com.hanzimaster.srs.SrsService;
import com.hanzimaster.srs.StudyProgressService;
import com.hanzimaster.srs.dto.SrsDtos.StrokeResultRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
@RequiredArgsConstructor
public class ExerciseService {

    private static final String PUNCTUATION_REGEX = "[\\s，。？！、,.?!；;：“”\"'‘’（）()]+";

    private final ExerciseRepository exerciseRepository;
    private final LessonRepository lessonRepository;
    private final VocabularyRepository vocabularyRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final GrammarPointRepository grammarPointRepository;
    private final UserRepository userRepository;
    private final SrsService srsService;
    private final StudyProgressService studyProgressService;
    private final GeminiEssayGrader geminiEssayGrader;
    private final DialogueAndUsageAssistant dialogueAndUsageAssistant;

    @Transactional(readOnly = true)
    public List<ExerciseDto> getLessonExercises(Long lessonId) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        List<Exercise> exercises = exerciseRepository.findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                .filter(ex -> ex.getType() != ExerciseType.SENTENCE_WRITE)
                .toList();

        List<ExerciseDto> result = new ArrayList<>();
        boolean hasEssay = false;
        for (Exercise ex : exercises) {
            if (ex.getType() == ExerciseType.ESSAY) {
                hasEssay = true;
            }
            result.add(toDto(ex));
        }

        // Auto-provide an Essay exercise for any STANDARD lesson even if imported via CSV without seeded exercises
        if (!hasEssay && lesson.getLessonType() == LessonType.STANDARD) {
            List<String> reqWords = vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                    .limit(6)
                    .map(Vocabulary::getSimplified)
                    .toList();
            List<String> grammarHints = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                    .map(gp -> gp.getTitle() + " (" + gp.getPattern() + ")")
                    .toList();
            if (!reqWords.isEmpty()) {
                Map<String, Object> prompt = new LinkedHashMap<>();
                prompt.put("topicVi", "Viết một đoạn văn ngắn (3–5 câu) sử dụng từ vựng và mẫu câu của Bài " + lesson.getLessonNumber() + ".");
                prompt.put("requiredWords", reqWords);
                prompt.put("grammarHints", grammarHints);
                result.add(new ExerciseDto(
                        null,
                        lessonId,
                        ExerciseType.ESSAY,
                        2,
                        prompt,
                        reqWords,
                        lesson.getOrderIndex(),
                        99
                ));
            }
        }
        return result;
    }

    @Transactional(readOnly = true)
    public List<SentenceWriteItemDto> getSentenceWriteItems(Long lessonId) {
        if (!lessonRepository.existsById(lessonId)) {
            throw new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId);
        }

        List<SentenceWriteItemDto> items = new ArrayList<>();
        Set<String> seenNormalized = new HashSet<>();

        for (Exercise ex : exerciseRepository.findByLessonIdAndTypeOrderByOrderIndexAsc(lessonId, ExerciseType.SENTENCE_WRITE)) {
            Map<String, Object> p = ex.getPrompt();
            String zh = stringVal(p.get("sentenceZh"));
            if (zh == null || zh.isBlank()) continue;
            if (seenNormalized.add(normalizeZh(zh))) {
                items.add(new SentenceWriteItemDto(
                        "EX-" + ex.getId(),
                        zh,
                        stringVal(p.get("pinyin")),
                        stringVal(p.get("meaningVi")),
                        stringList(p.get("highlightVocab"))
                ));
            }
        }

        for (Vocabulary v : vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId)) {
            String zh = v.getExampleSentenceZh();
            if (zh == null || zh.isBlank()) continue;
            if (seenNormalized.add(normalizeZh(zh))) {
                items.add(new SentenceWriteItemDto(
                        "VOCAB-" + v.getId(),
                        zh.trim(),
                        v.getExampleSentencePinyin(),
                        v.getExampleSentenceVi(),
                        List.of(v.getSimplified())
                ));
            }
        }
        return items;
    }

    @Transactional
    public CheckAnswerResponse checkAnswer(Long exerciseId, CheckAnswerRequest request, String optionalEmail) {
        Exercise exercise = exerciseRepository.findById(exerciseId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài tập id=" + exerciseId));

        String normalizedUser = normalizeZh(request.answer());
        List<String> accepted = exercise.getAcceptedAnswers().stream()
                .map(String::valueOf)
                .toList();

        boolean correct = !normalizedUser.isEmpty() && accepted.stream()
                .map(ExerciseService::normalizeZh)
                .anyMatch(normalizedUser::equals);

        int streakDays = 0;
        if (optionalEmail != null && !optionalEmail.isBlank()) {
            User user = userRepository.findByEmailIgnoreCase(optionalEmail).orElse(null);
            if (user != null) {
                streakDays = studyProgressService.recordStudyActivity(user);
            }
        }

        Map<String, Object> prompt = exercise.getPrompt();
        Lesson lesson = exercise.getLesson();
        String acceptedPrimary = accepted.isEmpty() ? "" : accepted.get(0);
        String fullSentenceZh = resolveFullSentenceZh(exercise.getType(), prompt, acceptedPrimary);

        List<GrammarPoint> lessonGrammar = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lesson.getId());
        List<Vocabulary> scopedVocab = vocabularyRepository.findByLessonCourseIdAndLessonOrderIndexLessThanEqual(
                lesson.getCourse().getId(),
                lesson.getOrderIndex()
        );
        SentenceUsageExplanationDto usageExplanation = dialogueAndUsageAssistant.explainSentenceUsage(
                exercise.getId(),
                exercise.getType(),
                fullSentenceZh,
                acceptedPrimary,
                stringVal(prompt.get("pinyin")),
                stringVal(prompt.get("meaningVi")),
                lessonGrammar,
                scopedVocab
        );

        return new CheckAnswerResponse(
                correct,
                normalizedUser,
                accepted,
                stringVal(prompt.get("pinyin")),
                stringVal(prompt.get("meaningVi")),
                streakDays,
                usageExplanation
        );
    }

    @Transactional(readOnly = true)
    public DialoguePracticeDto getDialoguePractice(Long lessonId) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));
        List<Vocabulary> lessonVocab = vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);
        List<GrammarPoint> lessonGrammar = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);
        List<Exercise> lessonExercises = exerciseRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);
        return dialogueAndUsageAssistant.buildLessonDialogue(lesson, lessonVocab, lessonGrammar, lessonExercises);
    }

    @Transactional
    public DialogueEvaluateResponse evaluateDialogueLine(
            Long lessonId,
            String expectedZh,
            String expectedPinyin,
            String meaningVi,
            byte[] audioBytes,
            String audioMimeType,
            String spokenTranscript,
            String optionalEmail
    ) {
        if (expectedZh == null || expectedZh.isBlank()) {
            throw new IllegalArgumentException("Câu hội thoại mẫu không được để trống");
        }
        if (audioBytes != null && audioBytes.length > 5 * 1024 * 1024) {
            throw new IllegalArgumentException("File ghi âm vượt quá giới hạn 5MB");
        }

        DialogueEvaluateResponse eval = dialogueAndUsageAssistant.evaluateSpokenLine(
                expectedZh,
                expectedPinyin,
                meaningVi,
                audioBytes,
                audioMimeType,
                spokenTranscript
        );

        int streakDays = 0;
        if (optionalEmail != null && !optionalEmail.isBlank()) {
            User user = userRepository.findByEmailIgnoreCase(optionalEmail).orElse(null);
            if (user != null) {
                streakDays = studyProgressService.recordStudyActivity(user);
            }
        }

        return new DialogueEvaluateResponse(
                eval.score(),
                eval.verdict(),
                eval.recognizedZh(),
                eval.pronunciationNoteVi(),
                eval.intonationNoteVi(),
                eval.encouragementVi(),
                eval.charResults(),
                eval.evaluationEngine(),
                streakDays
        );
    }

    private static String resolveFullSentenceZh(ExerciseType type, Map<String, Object> prompt, String acceptedPrimary) {
        if (type == ExerciseType.CLOZE) {
            String template = stringVal(prompt.get("sentenceTemplate"));
            if (template != null && !template.isBlank()) {
                if (acceptedPrimary != null && !acceptedPrimary.isBlank()) {
                    return template.replaceAll("[_＿]{2,}", acceptedPrimary);
                }
                return template;
            }
        }
        return acceptedPrimary != null ? acceptedPrimary : "";
    }

    @Transactional
    public PassageTranslationGradeResponse gradePassageTranslation(
            Long exerciseId,
            PassageTranslationRequest request,
            String optionalEmail
    ) {
        Exercise exercise = exerciseRepository.findById(exerciseId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài tập id=" + exerciseId));
        if (exercise.getType() != ExerciseType.PASSAGE_TRANSLATION) {
            throw new IllegalArgumentException("Bài tập này không phải dạng đọc dịch đoạn văn");
        }

        Map<String, Object> prompt = exercise.getPrompt();
        String passageZh = stringVal(prompt.get("passageZh"));
        String referenceVi = stringVal(prompt.get("referenceVi"));
        List<String> keyPointsVi = stringList(prompt.get("keyPointsVi"));

        PassageTranslationGradeResponse graded = geminiEssayGrader.gradePassageTranslation(
                passageZh != null ? passageZh : "",
                referenceVi != null ? referenceVi : "",
                keyPointsVi,
                request.userTranslationVi().trim()
        );

        int streakDays = 0;
        if (optionalEmail != null && !optionalEmail.isBlank()) {
            User user = userRepository.findByEmailIgnoreCase(optionalEmail).orElse(null);
            if (user != null) {
                streakDays = studyProgressService.recordStudyActivity(user);
            }
        }

        return new PassageTranslationGradeResponse(
                graded.score(),
                graded.verdict(),
                graded.feedbackVi(),
                graded.missingPointsVi(),
                graded.mistranslationsVi(),
                graded.referenceVi(),
                graded.gradingEngine(),
                streakDays
        );
    }

    @Transactional
    public SentenceWriteSubmitResponse submitSentenceWrite(String email, SentenceWriteSubmitRequest request) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Lesson lesson = lessonRepository.findById(request.lessonId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + request.lessonId()));

        int totalChars = request.charStats().size();
        int perfectChars = 0;
        int totalMistakes = 0;
        List<String> weakChars = new ArrayList<>();

        for (CharacterStrokeStat stat : request.charStats()) {
            String ch = stat.charValue().trim();
            if (stat.mistakes() == 0) {
                perfectChars++;
            } else {
                totalMistakes += stat.mistakes();
                if (stat.mistakes() > 1) {
                    weakChars.add(ch);
                }
            }
            if (hanziCharacterRepository.existsById(ch)) {
                srsService.recordStrokePractice(email, new StrokeResultRequest(ch, stat.mistakes(), stat.blindMode()));
            }
        }

        int streakDays = studyProgressService.recordStudyActivity(user);
        int masteryPercent = studyProgressService.recalculateLessonProgress(user, lesson);
        int accuracyPercent = totalChars == 0 ? 100 : (int) Math.round((perfectChars * 100.0) / totalChars);

        return new SentenceWriteSubmitResponse(
                totalChars,
                perfectChars,
                totalMistakes,
                accuracyPercent,
                streakDays,
                masteryPercent,
                weakChars.stream().distinct().toList()
        );
    }

    public static String normalizeZh(String text) {
        if (text == null) return "";
        return text.trim().replaceAll(PUNCTUATION_REGEX, "");
    }

    private ExerciseDto toDto(Exercise ex) {
        List<String> requiredWords = stringList(ex.getPrompt().get("requiredWords"));
        if (requiredWords.isEmpty() && ex.getRequiredVocabIds() != null && !ex.getRequiredVocabIds().isEmpty()) {
            requiredWords = vocabularyRepository.findAllById(ex.getRequiredVocabIds()).stream()
                    .map(Vocabulary::getSimplified)
                    .toList();
        }
        return new ExerciseDto(
                ex.getId(),
                ex.getLesson().getId(),
                ex.getType(),
                ex.getDifficulty(),
                ex.getPrompt(),
                requiredWords,
                ex.getMaxLessonOrderIndex(),
                ex.getOrderIndex()
        );
    }

    private static String stringVal(Object obj) {
        return obj == null ? null : String.valueOf(obj);
    }

    private static List<String> stringList(Object obj) {
        if (obj instanceof List<?> list) {
            return list.stream().map(String::valueOf).toList();
        }
        return List.of();
    }
}
