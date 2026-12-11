package com.hanzimaster.exam;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.exam.dto.ExamDtos.*;
import com.hanzimaster.srs.StudyProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.*;

@Service
@RequiredArgsConstructor
public class MockExamService {

    private final MockExamRepository mockExamRepository;
    private final MockExamQuestionRepository mockExamQuestionRepository;
    private final MockExamAttemptRepository mockExamAttemptRepository;
    private final UserRepository userRepository;
    private final StudyProgressService studyProgressService;

    @Transactional(readOnly = true)
    public List<MockExamSummaryDto> listExams(String optionalEmail) {
        User user = findUserOrNull(optionalEmail);
        List<MockExam> exams = mockExamRepository.findAllByOrderByOrderIndexAsc();

        Map<Long, List<MockExamAttempt>> attemptsByExam = new HashMap<>();
        if (user != null) {
            for (MockExamAttempt attempt : mockExamAttemptRepository.findByUserIdOrderBySubmittedAtDesc(user.getId())) {
                attemptsByExam.computeIfAbsent(attempt.getExam().getId(), k -> new ArrayList<>()).add(attempt);
            }
        }

        return exams.stream().map(exam -> {
            List<MockExamAttempt> userAttempts = attemptsByExam.getOrDefault(exam.getId(), List.of());
            Integer bestScore = userAttempts.stream()
                    .mapToInt(MockExamAttempt::getTotalScore)
                    .max()
                    .stream()
                    .boxed()
                    .findFirst()
                    .orElse(null);
            Boolean everPassed = userAttempts.isEmpty()
                    ? null
                    : userAttempts.stream().anyMatch(MockExamAttempt::isPassed);

            return new MockExamSummaryDto(
                    exam.getId(),
                    exam.getCode(),
                    exam.getTitle(),
                    exam.getHskLevel(),
                    exam.getDescription(),
                    exam.getListeningDurationSec(),
                    exam.getReadingDurationSec(),
                    exam.getTotalQuestions(),
                    exam.getPassScore(),
                    bestScore,
                    everPassed,
                    userAttempts.size()
            );
        }).toList();
    }

    @Transactional(readOnly = true)
    public MockExamDetailDto getExamForTaking(Long examId) {
        MockExam exam = mockExamRepository.findById(examId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đề thi id=" + examId));
        List<ExamQuestionDto> questions = mockExamQuestionRepository.findByExamIdOrderByQuestionNumberAsc(examId)
                .stream()
                .map(q -> new ExamQuestionDto(
                        q.getId(),
                        q.getQuestionNumber(),
                        q.getSection(),
                        q.getPartNumber(),
                        q.getPartTitle(),
                        q.getQuestionType(),
                        q.getAudioScriptZh(),
                        q.getAudioScriptPinyin(),
                        q.getPromptZh(),
                        q.getPromptPinyin(),
                        q.getVisualScene(),
                        q.getOptions(),
                        q.getPoints()
                ))
                .toList();

        return new MockExamDetailDto(
                exam.getId(),
                exam.getCode(),
                exam.getTitle(),
                exam.getHskLevel(),
                exam.getDescription(),
                exam.getListeningDurationSec(),
                exam.getReadingDurationSec(),
                exam.getTotalQuestions(),
                exam.getPassScore(),
                questions
        );
    }

    @Transactional
    public ExamSubmitResponse submitExam(Long examId, SubmitExamRequest request, String optionalEmail) {
        MockExam exam = mockExamRepository.findById(examId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đề thi id=" + examId));
        List<MockExamQuestion> questions = mockExamQuestionRepository.findByExamIdOrderByQuestionNumberAsc(examId);

        Map<Integer, String> submitted = request.answers() != null ? request.answers() : Map.of();
        Map<String, String> persistedAnswers = new LinkedHashMap<>();

        int listeningScore = 0;
        int readingScore = 0;
        int maxScore = 0;
        int correctCount = 0;

        record PartKey(ExamSection section, int partNumber, String partTitle) {}
        Map<PartKey, int[]> partStats = new LinkedHashMap<>();
        List<QuestionReviewDto> reviews = new ArrayList<>(questions.size());

        for (MockExamQuestion q : questions) {
            String rawUserAnswer = submitted.get(q.getQuestionNumber());
            String userAnswer = rawUserAnswer != null ? rawUserAnswer.trim() : "";
            persistedAnswers.put(String.valueOf(q.getQuestionNumber()), userAnswer);

            boolean isCorrect = !userAnswer.isEmpty() && userAnswer.equalsIgnoreCase(q.getCorrectAnswer().trim());
            maxScore += q.getPoints();

            if (isCorrect) {
                correctCount++;
                if (q.getSection() == ExamSection.LISTENING) {
                    listeningScore += q.getPoints();
                } else {
                    readingScore += q.getPoints();
                }
            }

            PartKey pk = new PartKey(q.getSection(), q.getPartNumber(), q.getPartTitle());
            // [correctCount, totalCount, score, maxScore]
            int[] stats = partStats.computeIfAbsent(pk, k -> new int[4]);
            stats[1]++;
            stats[3] += q.getPoints();
            if (isCorrect) {
                stats[0]++;
                stats[2] += q.getPoints();
            }

            reviews.add(new QuestionReviewDto(
                    q.getQuestionNumber(),
                    q.getSection(),
                    q.getPartNumber(),
                    q.getPartTitle(),
                    q.getQuestionType(),
                    userAnswer,
                    q.getCorrectAnswer(),
                    isCorrect,
                    q.getAudioScriptZh(),
                    q.getAudioScriptPinyin(),
                    q.getPromptZh(),
                    q.getPromptPinyin(),
                    q.getVisualScene(),
                    q.getOptions(),
                    q.getExplanationVi(),
                    q.getPoints()
            ));
        }

        int totalScore = listeningScore + readingScore;
        boolean passed = totalScore >= exam.getPassScore();
        int duration = Math.max(0, request.durationSeconds());

        List<PartBreakdownDto> partBreakdowns = partStats.entrySet().stream()
                .map(e -> new PartBreakdownDto(
                        e.getKey().section(),
                        e.getKey().partNumber(),
                        e.getKey().partTitle(),
                        e.getValue()[0],
                        e.getValue()[1],
                        e.getValue()[2],
                        e.getValue()[3]
                ))
                .toList();

        Long attemptId = null;
        int streakDays = 0;
        User user = findUserOrNull(optionalEmail);
        if (user != null) {
            MockExamAttempt attempt = new MockExamAttempt();
            attempt.setUser(user);
            attempt.setExam(exam);
            attempt.setListeningScore(listeningScore);
            attempt.setReadingScore(readingScore);
            attempt.setTotalScore(totalScore);
            attempt.setPassed(passed);
            attempt.setCorrectCount(correctCount);
            attempt.setTotalQuestions(questions.size());
            attempt.setDurationSeconds(duration);
            attempt.setAnswers(persistedAnswers);
            attempt.setSubmittedAt(Instant.now());
            attempt = mockExamAttemptRepository.save(attempt);
            attemptId = attempt.getId();
            streakDays = studyProgressService.recordStudyActivity(user);
        }

        return new ExamSubmitResponse(
                attemptId,
                exam.getId(),
                exam.getTitle(),
                listeningScore,
                readingScore,
                totalScore,
                maxScore,
                exam.getPassScore(),
                passed,
                correctCount,
                questions.size(),
                duration,
                streakDays,
                partBreakdowns,
                reviews
        );
    }

    @Transactional(readOnly = true)
    public List<ExamAttemptSummaryDto> getMyAttempts(String email) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        return mockExamAttemptRepository.findByUserIdOrderBySubmittedAtDesc(user.getId())
                .stream()
                .limit(20)
                .map(a -> new ExamAttemptSummaryDto(
                        a.getId(),
                        a.getExam().getId(),
                        a.getExam().getTitle(),
                        a.getListeningScore(),
                        a.getReadingScore(),
                        a.getTotalScore(),
                        a.isPassed(),
                        a.getCorrectCount(),
                        a.getTotalQuestions(),
                        a.getDurationSeconds(),
                        a.getSubmittedAt()
                ))
                .toList();
    }

    private User findUserOrNull(String optionalEmail) {
        if (optionalEmail == null || optionalEmail.isBlank()) {
            return null;
        }
        return userRepository.findByEmailIgnoreCase(optionalEmail).orElse(null);
    }
}
