package com.hanzimaster.srs;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.srs.dto.SrsDtos.LessonProgressDto;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.*;

@Service
@RequiredArgsConstructor
public class StudyProgressService {

    public static final ZoneId VN_ZONE = ZoneId.of("Asia/Ho_Chi_Minh");

    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabularyRepository vocabularyRepository;
    private final UserSrsCardRepository userSrsCardRepository;
    private final UserLessonProgressRepository userLessonProgressRepository;

    @Transactional
    public int recordStudyActivity(User user) {
        LocalDate today = LocalDate.now(VN_ZONE);
        LocalDate lastDate = user.getLastStudyDate();
        if (lastDate == null) {
            user.setStreakDays(1);
            user.setLastStudyDate(today);
        } else if (lastDate.equals(today.minusDays(1))) {
            user.setStreakDays(user.getStreakDays() + 1);
            user.setLastStudyDate(today);
        } else if (!lastDate.equals(today)) {
            user.setStreakDays(1);
            user.setLastStudyDate(today);
        }
        user.setUpdatedAt(Instant.now());
        userRepository.save(user);
        return user.getStreakDays();
    }

    @Transactional
    public int recalculateLessonProgress(User user, Lesson lesson) {
        if (lesson == null) {
            return 0;
        }
        Set<String> lessonTexts = new LinkedHashSet<>();
        for (HanziCharacter h : hanziCharacterRepository.findByFirstLessonIdOrderByCharValueAsc(lesson.getId())) {
            lessonTexts.add(h.getCharValue().trim());
        }
        Map<Long, Vocabulary> lessonVocabById = new HashMap<>();
        for (Vocabulary v : vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lesson.getId())) {
            lessonVocabById.put(v.getId(), v);
            lessonTexts.add(v.getSimplified().trim());
        }

        int totalExpectedCards = lessonTexts.size();
        int masteryPercent = 0;

        if (totalExpectedCards > 0) {
            List<UserSrsCard> recognizeCards = userSrsCardRepository.findByUserId(user.getId()).stream()
                    .filter(c -> c.getDirection() == SrsDirection.RECOGNIZE)
                    .toList();
            lessonVocabById.putAll(SrsService.loadVocabMap(recognizeCards, vocabularyRepository));

            List<UserSrsCard> canonicalCards = SrsService.canonicalizeCards(recognizeCards, lessonVocabById);
            long totalPoints = 0;
            for (UserSrsCard card : canonicalCards) {
                String text = SrsService.resolveCardText(card, lessonVocabById);
                if (text == null || !lessonTexts.contains(text)) {
                    continue;
                }
                if (card.getState() == SrsState.REVIEW && card.getStability() >= 2.0) {
                    totalPoints += 100;
                } else if (card.getReps() >= 1) {
                    totalPoints += 50;
                }
            }
            masteryPercent = (int) Math.min(100, Math.round((double) totalPoints / totalExpectedCards));
        }

        UserLessonProgress progress = userLessonProgressRepository
                .findByUserIdAndLessonId(user.getId(), lesson.getId())
                .orElseGet(() -> {
                    UserLessonProgress p = new UserLessonProgress();
                    p.setUser(user);
                    p.setLesson(lesson);
                    return p;
                });

        progress.setMasteryPercent(masteryPercent);
        if (masteryPercent >= 80) {
            progress.setStatus(LessonProgressStatus.COMPLETED);
            if (progress.getCompletedAt() == null) {
                progress.setCompletedAt(Instant.now());
            }
        } else {
            progress.setStatus(LessonProgressStatus.IN_PROGRESS);
        }
        progress.setUpdatedAt(Instant.now());
        userLessonProgressRepository.save(progress);
        return masteryPercent;
    }

    @Transactional(readOnly = true)
    public List<LessonProgressDto> getCourseProgress(String email, Long courseId) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));

        List<Lesson> lessons = lessonRepository.findByCourseIdOrderByOrderIndexAsc(courseId);
        Map<Long, UserLessonProgress> progressByLessonId = new HashMap<>();
        for (UserLessonProgress p : userLessonProgressRepository.findByUserIdAndLessonCourseId(user.getId(), courseId)) {
            progressByLessonId.put(p.getLesson().getId(), p);
        }

        boolean anyStarted = !progressByLessonId.isEmpty();
        List<LessonProgressDto> result = new ArrayList<>();
        for (int i = 0; i < lessons.size(); i++) {
            Lesson lesson = lessons.get(i);
            UserLessonProgress p = progressByLessonId.get(lesson.getId());
            if (p != null) {
                result.add(new LessonProgressDto(lesson.getId(), p.getStatus(), p.getMasteryPercent()));
            } else {
                LessonProgressStatus defaultStatus = (!anyStarted && i == 0)
                        ? LessonProgressStatus.IN_PROGRESS
                        : LessonProgressStatus.LOCKED;
                result.add(new LessonProgressDto(lesson.getId(), defaultStatus, 0));
            }
        }
        return result;
    }
}
