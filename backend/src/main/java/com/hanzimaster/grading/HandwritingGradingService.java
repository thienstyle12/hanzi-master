package com.hanzimaster.grading;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.common.TooManyRequestsException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.grading.dto.GradingDtos.*;
import com.hanzimaster.media.MediaStorageService;
import com.hanzimaster.media.MediaStorageService.StoredMedia;
import com.hanzimaster.srs.SrsService;
import com.hanzimaster.srs.SrsTargetType;
import com.hanzimaster.srs.StudyProgressService;
import com.hanzimaster.srs.dto.SrsDtos.StrokeResultRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.multipart.MultipartFile;

import java.time.Instant;
import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
public class HandwritingGradingService {

    private final SubmissionRepository submissionRepository;
    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final VocabularyRepository vocabularyRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final GrammarPointRepository grammarPointRepository;
    private final MediaStorageService mediaStorageService;
    private final GeminiVisionGrader geminiVisionGrader;
    private final GeminiEssayGrader geminiEssayGrader;
    private final SrsService srsService;
    private final StudyProgressService studyProgressService;
    private final ObjectMapper objectMapper;

    @Value("${app.grading.daily-handwriting-limit:10}")
    private int dailyHandwritingLimit = 10;

    @Transactional
    public QuotaDto getQuota(String email) {
        User user = findUser(email);
        resetQuotaIfNewDay(user);
        int used = user.getDailyAiQuotaUsed();
        return new QuotaDto(used, dailyHandwritingLimit, Math.max(0, dailyHandwritingLimit - used));
    }

    @Transactional
    public HandwritingSubmissionDto submitHandwriting(
            String email,
            Long lessonId,
            SubmissionMode mode,
            MultipartFile image,
            List<String> targetWords
    ) {
        if (mode != SubmissionMode.HANDWRITING_WORD_LIST && mode != SubmissionMode.HANDWRITING_ESSAY) {
            throw new IllegalArgumentException("Chế độ chấm ảnh phải là HANDWRITING_WORD_LIST hoặc HANDWRITING_ESSAY");
        }

        User user = findUser(email);
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        byte[] imageBytes = mediaStorageService.validateAndReadImage(image);
        String mimeType = mediaStorageService.normalizeContentType(image.getContentType());
        String sha256 = mediaStorageService.computeSha256(imageBytes);

        // Cache hit: identical image already graded for this user, lesson, and mode
        Optional<Submission> cachedOpt = submissionRepository
                .findFirstByUserIdAndLessonIdAndModeAndImageSha256AndStatusOrderByCreatedAtDesc(
                        user.getId(), lessonId, mode, sha256, SubmissionStatus.COMPLETED
                );
        if (cachedOpt.isPresent()) {
            Submission cached = cachedOpt.get();
            HandwritingFeedbackDto cachedFeedback = convertFeedback(cached.getAiFeedback());
            HandwritingFeedbackDto markedCached = cachedFeedback != null
                    ? new HandwritingFeedbackDto(
                            cachedFeedback.score(),
                            cachedFeedback.transcribedText(),
                            cachedFeedback.wordResults(),
                            cachedFeedback.wrongChars(),
                            cachedFeedback.essayFeedback(),
                            cachedFeedback.summaryVi(),
                            cachedFeedback.gradingEngine(),
                            true
                    )
                    : null;
            return toDto(cached, markedCached);
        }

        // Check and consume daily AI quota
        resetQuotaIfNewDay(user);
        if (user.getDailyAiQuotaUsed() >= dailyHandwritingLimit) {
            throw new TooManyRequestsException("Bạn đã hết " + dailyHandwritingLimit + " lượt chấm ảnh trong ngày hôm nay. Vui lòng quay lại vào ngày mai.");
        }
        user.setDailyAiQuotaUsed(user.getDailyAiQuotaUsed() + 1);
        userRepository.save(user);

        StoredMedia stored = mediaStorageService.storeHandwritingImage(user.getId(), imageBytes, mimeType);
        List<String> resolvedWords = resolveTargetWords(lessonId, targetWords);

        HandwritingFeedbackDto feedback;
        if (mode == SubmissionMode.HANDWRITING_WORD_LIST) {
            feedback = geminiVisionGrader.gradeWordListImage(lesson, imageBytes, mimeType, resolvedWords);
        } else {
            List<String> scopedVocab = vocabularyRepository
                    .findByLessonCourseIdAndLessonOrderIndexLessThanEqual(lesson.getCourse().getId(), lesson.getOrderIndex())
                    .stream()
                    .map(Vocabulary::getSimplified)
                    .distinct()
                    .toList();
            List<GrammarPoint> grammarPoints = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);
            feedback = geminiVisionGrader.gradeEssayImage(
                    lesson, imageBytes, mimeType, resolvedWords, scopedVocab, grammarPoints
            );
        }

        Submission sub = new Submission();
        sub.setUser(user);
        sub.setLesson(lesson);
        sub.setMode(mode);
        sub.setImageUrl(stored.url());
        sub.setImageSha256(sha256);
        sub.setRawText(feedback.transcribedText());
        sub.setStatus(SubmissionStatus.COMPLETED);
        sub.setScore(feedback.score());
        sub.setAiFeedback(objectMapper.convertValue(feedback, new TypeReference<>() {}));
        sub.setGradedAt(Instant.now());
        sub = submissionRepository.save(sub);

        syncWrongCharsToFSRS(user, feedback.wrongChars());
        studyProgressService.recordStudyActivity(user);

        return toDto(sub, feedback);
    }

    @Transactional
    public HandwritingSubmissionDto applySelfCorrection(
            String email,
            Long submissionId,
            SelfCorrectionRequest request
    ) {
        User user = findUser(email);
        Submission sub = submissionRepository.findById(submissionId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài nộp id=" + submissionId));
        if (!sub.getUser().getId().equals(user.getId())) {
            throw new AccessDeniedException("Bạn không có quyền chỉnh sửa bài nộp này");
        }

        String correctedText = request.correctedText().trim();
        Map<String, Object> selfCorrectionMap = new LinkedHashMap<>();
        selfCorrectionMap.put("correctedText", correctedText);
        if (request.noteVi() != null && !request.noteVi().isBlank()) {
            selfCorrectionMap.put("noteVi", request.noteVi().trim());
        }
        selfCorrectionMap.put("correctedAt", Instant.now().toString());
        sub.setUserSelfCorrection(selfCorrectionMap);
        sub.setRawText(correctedText);

        HandwritingFeedbackDto prevFeedback = convertFeedback(sub.getAiFeedback());
        Lesson lesson = sub.getLesson();

        HandwritingFeedbackDto updatedFeedback;
        if (sub.getMode() == SubmissionMode.HANDWRITING_WORD_LIST) {
            List<String> expectedWords = (prevFeedback != null && prevFeedback.wordResults() != null && !prevFeedback.wordResults().isEmpty())
                    ? prevFeedback.wordResults().stream().map(HandwritingWordResult::expectedWord).toList()
                    : resolveTargetWords(lesson.getId(), null);
            updatedFeedback = geminiVisionGrader.evaluateWordListFromText(correctedText, expectedWords);
        } else {
            List<String> requiredVocab = resolveTargetWords(lesson.getId(), null);
            List<String> scopedVocab = vocabularyRepository
                    .findByLessonCourseIdAndLessonOrderIndexLessThanEqual(lesson.getCourse().getId(), lesson.getOrderIndex())
                    .stream()
                    .map(Vocabulary::getSimplified)
                    .distinct()
                    .toList();
            List<GrammarPoint> grammarPoints = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lesson.getId());
            EssayFeedbackDto essayFeedback = geminiEssayGrader.grade(
                    lesson, correctedText, requiredVocab, scopedVocab, grammarPoints
            );
            updatedFeedback = new HandwritingFeedbackDto(
                    essayFeedback.score(),
                    correctedText,
                    List.of(),
                    prevFeedback != null && prevFeedback.wrongChars() != null ? prevFeedback.wrongChars() : List.of(),
                    essayFeedback,
                    essayFeedback.encouragementVi(),
                    essayFeedback.gradingEngine(),
                    false
            );
        }

        sub.setScore(updatedFeedback.score());
        sub.setAiFeedback(objectMapper.convertValue(updatedFeedback, new TypeReference<>() {}));
        sub.setGradedAt(Instant.now());
        sub = submissionRepository.save(sub);

        syncWrongCharsToFSRS(user, updatedFeedback.wrongChars());
        studyProgressService.recordStudyActivity(user);

        return toDto(sub, updatedFeedback);
    }

    @Transactional
    public SentenceCanvasGradeResponse gradeSentenceCanvas(
            String email,
            Long lessonId,
            String expectedSentence,
            boolean blindMode,
            MultipartFile image
    ) {
        if (expectedSentence == null || expectedSentence.isBlank()) {
            throw new IllegalArgumentException("Câu mẫu không được để trống");
        }

        User user = findUser(email);
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        byte[] imageBytes = mediaStorageService.validateAndReadImage(image);
        String mimeType = mediaStorageService.normalizeContentType(image.getContentType());

        SentenceCanvasGradeResponse graded = geminiVisionGrader.gradeSentenceCanvas(
                expectedSentence.trim(), imageBytes, mimeType, blindMode
        );

        if ("GEMINI_VISION".equals(graded.gradingSource())) {
            syncWrongCharsToFSRS(user, graded.wrongChars());
            if (graded.charResults() != null) {
                graded.charResults().stream()
                        .filter(item -> "CORRECT".equals(item.status()))
                        .map(SentenceCanvasCharResult::expectedChar)
                        .distinct()
                        .filter(ch -> ch != null && hanziCharacterRepository.existsById(ch))
                        .forEach(ch -> srsService.recordStrokePractice(
                                email, new StrokeResultRequest(ch, 0, blindMode)
                        ));
            }
        }

        int streakDays = studyProgressService.recordStudyActivity(user);
        int masteryPercent = studyProgressService.recalculateLessonProgress(user, lesson);

        return new SentenceCanvasGradeResponse(
                graded.score(),
                graded.recognizedSentence(),
                graded.charResults(),
                graded.wrongChars(),
                graded.overallCommentVi(),
                graded.gradingSource(),
                graded.blindMode(),
                masteryPercent,
                streakDays
        );
    }

    @Transactional(readOnly = true)
    public List<HandwritingSubmissionDto> getHandwritingHistory(String email, Long lessonId) {
        User user = findUser(email);
        return submissionRepository.findByUserIdAndLessonIdAndModeInOrderByCreatedAtDesc(
                        user.getId(),
                        lessonId,
                        List.of(SubmissionMode.HANDWRITING_WORD_LIST, SubmissionMode.HANDWRITING_ESSAY)
                )
                .stream()
                .map(sub -> toDto(sub, convertFeedback(sub.getAiFeedback())))
                .toList();
    }

    private void syncWrongCharsToFSRS(User user, List<String> wrongChars) {
        if (wrongChars == null || wrongChars.isEmpty()) return;
        for (String raw : wrongChars) {
            if (raw == null) continue;
            raw.codePoints()
                    .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                    .mapToObj(cp -> new String(Character.toChars(cp)))
                    .forEach(ch -> {
                        if (hanziCharacterRepository.existsById(ch)) {
                            srsService.recordDrillOutcome(user, SrsTargetType.HANZI, ch, false);
                        }
                    });
        }
    }

    private List<String> resolveTargetWords(Long lessonId, List<String> provided) {
        if (provided != null && !provided.isEmpty()) {
            return provided.stream()
                    .map(String::trim)
                    .filter(s -> !s.isEmpty())
                    .toList();
        }
        return vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId).stream()
                .limit(8)
                .map(Vocabulary::getSimplified)
                .toList();
    }

    private void resetQuotaIfNewDay(User user) {
        LocalDate today = LocalDate.now(StudyProgressService.VN_ZONE);
        if (!today.equals(user.getQuotaResetDate())) {
            user.setDailyAiQuotaUsed(0);
            user.setQuotaResetDate(today);
            userRepository.save(user);
        }
    }

    private HandwritingFeedbackDto convertFeedback(Map<String, Object> raw) {
        if (raw == null) return null;
        return objectMapper.convertValue(raw, HandwritingFeedbackDto.class);
    }

    private User findUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }

    private static HandwritingSubmissionDto toDto(Submission sub, HandwritingFeedbackDto feedback) {
        String userCorrectedText = null;
        if (sub.getUserSelfCorrection() != null && sub.getUserSelfCorrection().get("correctedText") != null) {
            userCorrectedText = String.valueOf(sub.getUserSelfCorrection().get("correctedText"));
        }
        return new HandwritingSubmissionDto(
                sub.getId(),
                sub.getLesson().getId(),
                sub.getLesson().getTitle(),
                sub.getMode(),
                sub.getStatus(),
                sub.getImageUrl(),
                sub.getRawText(),
                sub.getScore(),
                feedback,
                userCorrectedText,
                sub.getCreatedAt(),
                sub.getGradedAt()
        );
    }
}
