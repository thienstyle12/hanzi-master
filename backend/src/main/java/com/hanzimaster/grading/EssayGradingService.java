package com.hanzimaster.grading;

import com.fasterxml.jackson.core.type.TypeReference;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.exercise.Exercise;
import com.hanzimaster.exercise.ExerciseRepository;
import com.hanzimaster.grading.dto.GradingDtos.*;
import com.hanzimaster.srs.StudyProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class EssayGradingService {

    private final SubmissionRepository submissionRepository;
    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final ExerciseRepository exerciseRepository;
    private final VocabularyRepository vocabularyRepository;
    private final GrammarPointRepository grammarPointRepository;
    private final GeminiEssayGrader geminiEssayGrader;
    private final StudyProgressService studyProgressService;
    private final ObjectMapper objectMapper;

    @Transactional
    public SubmissionDto submitEssay(String email, EssaySubmitRequest request) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Lesson lesson = lessonRepository.findById(request.lessonId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + request.lessonId()));

        Exercise exercise = null;
        if (request.exerciseId() != null) {
            exercise = exerciseRepository.findById(request.exerciseId())
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài tập id=" + request.exerciseId()));
        }

        List<String> requiredVocab = resolveRequiredVocab(request, exercise, lesson);
        List<String> scopedVocabWords = vocabularyRepository
                .findByLessonCourseIdAndLessonOrderIndexLessThanEqual(lesson.getCourse().getId(), lesson.getOrderIndex())
                .stream()
                .map(Vocabulary::getSimplified)
                .distinct()
                .toList();
        List<GrammarPoint> grammarPoints = grammarPointRepository.findByLessonIdOrderByOrderIndexAsc(lesson.getId());

        EssayFeedbackDto feedback = geminiEssayGrader.grade(
                lesson,
                request.content(),
                requiredVocab,
                scopedVocabWords,
                grammarPoints
        );

        Submission submission = new Submission();
        submission.setUser(user);
        submission.setLesson(lesson);
        submission.setExercise(exercise);
        submission.setMode(SubmissionMode.TYPED_ESSAY);
        submission.setRawText(request.content().trim());
        submission.setStatus(SubmissionStatus.COMPLETED);
        submission.setScore(feedback.score());
        submission.setAiFeedback(objectMapper.convertValue(feedback, new TypeReference<>() {}));
        submission.setGradedAt(Instant.now());

        submission = submissionRepository.save(submission);
        studyProgressService.recordStudyActivity(user);

        return toDto(submission, feedback);
    }

    @Transactional(readOnly = true)
    public List<SubmissionDto> getUserSubmissions(String email, Long lessonId) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        List<Submission> list = lessonId != null
                ? submissionRepository.findByUserIdAndLessonIdOrderByCreatedAtDesc(user.getId(), lessonId)
                : submissionRepository.findByUserIdOrderByCreatedAtDesc(user.getId());

        return list.stream()
                .map(sub -> toDto(sub, convertFeedback(sub.getAiFeedback())))
                .toList();
    }

    private List<String> resolveRequiredVocab(EssaySubmitRequest request, Exercise exercise, Lesson lesson) {
        if (request.requiredVocab() != null && !request.requiredVocab().isEmpty()) {
            return request.requiredVocab();
        }
        if (exercise != null && exercise.getPrompt().get("requiredWords") instanceof List<?> list && !list.isEmpty()) {
            return list.stream().map(String::valueOf).toList();
        }
        return vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lesson.getId()).stream()
                .limit(6)
                .map(Vocabulary::getSimplified)
                .toList();
    }

    private EssayFeedbackDto convertFeedback(Map<String, Object> rawMap) {
        if (rawMap == null) {
            return null;
        }
        return objectMapper.convertValue(rawMap, EssayFeedbackDto.class);
    }

    private static SubmissionDto toDto(Submission sub, EssayFeedbackDto feedback) {
        return new SubmissionDto(
                sub.getId(),
                sub.getLesson().getId(),
                sub.getLesson().getTitle(),
                sub.getMode(),
                sub.getStatus(),
                sub.getRawText(),
                sub.getScore(),
                feedback,
                sub.getCreatedAt(),
                sub.getGradedAt()
        );
    }
}
