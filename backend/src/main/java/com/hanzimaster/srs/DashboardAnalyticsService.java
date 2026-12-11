package com.hanzimaster.srs;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.grading.Submission;
import com.hanzimaster.grading.SubmissionRepository;
import com.hanzimaster.srs.dto.SrsDtos.*;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

@Service
@RequiredArgsConstructor
public class DashboardAnalyticsService {

    private static final DateTimeFormatter SHORT_DATE_FMT = DateTimeFormatter.ofPattern("dd/MM");

    private final UserRepository userRepository;
    private final UserSrsCardRepository userSrsCardRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabularyRepository vocabularyRepository;
    private final LessonRepository lessonRepository;
    private final UserLessonProgressRepository userLessonProgressRepository;
    private final SubmissionRepository submissionRepository;

    @Value("${app.srs.hard-char-min-strokes:9}")
    private int hardCharMinStrokes = 9;

    @Transactional(readOnly = true)
    public DashboardAnalyticsDto getDashboard(String email) {
        User user = findUser(email);
        Instant now = Instant.now();

        List<UserSrsCard> rawCards = userSrsCardRepository.findByUserId(user.getId()).stream()
                .filter(c -> c.getDirection() == SrsDirection.RECOGNIZE)
                .toList();
        Map<String, HanziCharacter> hanziMap = new HashMap<>();
        Map<String, Long> hanziLessonMap = new HashMap<>();
        Map<Long, Set<String>> uniqueTextsByLesson = new HashMap<>();
        for (HanziCharacter h : hanziCharacterRepository.findAll()) {
            hanziMap.put(h.getCharValue(), h);
            if (h.getFirstLesson() != null) {
                Long lid = h.getFirstLesson().getId();
                hanziLessonMap.put(h.getCharValue(), lid);
                uniqueTextsByLesson.computeIfAbsent(lid, k -> new HashSet<>()).add(h.getCharValue().trim());
            }
        }

        Map<Long, Vocabulary> vocabById = new HashMap<>();
        Map<String, Long> vocabLessonMap = new HashMap<>();
        for (Vocabulary v : vocabularyRepository.findAll()) {
            vocabById.put(v.getId(), v);
            if (v.getLesson() != null) {
                Long lid = v.getLesson().getId();
                vocabLessonMap.put(String.valueOf(v.getId()), lid);
                if (v.getSimplified() != null && !v.getSimplified().isBlank()) {
                    uniqueTextsByLesson.computeIfAbsent(lid, k -> new HashSet<>()).add(v.getSimplified().trim());
                }
            }
        }

        List<UserSrsCard> cards = SrsService.canonicalizeCards(rawCards, vocabById);

        long dueCount = 0;
        long masteredCount = 0;
        long learningCount = 0;
        long relearningCount = 0;
        long newCount = 0;
        Set<String> learnedHanzi = new HashSet<>();
        Set<String> masteredHanzi = new HashSet<>();
        double retentionSum = 0.0;
        int retentionSamples = 0;

        Map<Long, Integer> dueCardsByLesson = new HashMap<>();
        Map<Long, Integer> enrolledCardsByLesson = new HashMap<>();
        Map<String, UserSrsCard> weakestCardByChar = new HashMap<>();

        for (UserSrsCard card : cards) {
            boolean isDue = !card.getNextReviewAt().isAfter(now);
            if (isDue) {
                dueCount++;
            }

            if (card.getState() == SrsState.NEW) {
                newCount++;
            } else if (card.getState() == SrsState.LEARNING) {
                learningCount++;
            } else if (card.getState() == SrsState.RELEARNING) {
                relearningCount++;
            } else if (card.getState() == SrsState.REVIEW && card.getStability() >= 2.0) {
                masteredCount++;
            } else {
                learningCount++;
            }

            if (card.getReps() > 0 && card.getStability() > 0) {
                Instant last = card.getLastReviewAt() != null ? card.getLastReviewAt() : now;
                double elapsedDays = Math.max(0.0, Duration.between(last, now).toMinutes() / 1440.0);
                double retrievability = Math.pow(1.0 + elapsedDays / (9.0 * Math.max(card.getStability(), 0.1)), -1.0);
                retentionSum += Math.max(0.0, Math.min(1.0, retrievability)) * 100.0;
                retentionSamples++;
            }

            Long lessonId = card.getTargetType() == SrsTargetType.HANZI
                    ? hanziLessonMap.get(card.getTargetId())
                    : vocabLessonMap.get(card.getTargetId());
            if (lessonId != null) {
                enrolledCardsByLesson.merge(lessonId, 1, Integer::sum);
                if (isDue) {
                    dueCardsByLesson.merge(lessonId, 1, Integer::sum);
                }
            }

            if (card.getTargetType() == SrsTargetType.HANZI) {
                String ch = card.getTargetId();
                if (card.getReps() > 0) {
                    learnedHanzi.add(ch);
                }
                if (card.getState() == SrsState.REVIEW && card.getStability() >= 2.0) {
                    masteredHanzi.add(ch);
                }
                weakestCardByChar.merge(ch, card, this::pickWeakerCard);
            }
        }

        int averageRetentionPercent = retentionSamples == 0
                ? 0
                : (int) Math.round(retentionSum / retentionSamples);

        List<WeakCharDto> weakCharacters = weakestCardByChar.entrySet().stream()
                .map(entry -> buildWeakCharDto(entry.getKey(), entry.getValue(), hanziMap.get(entry.getKey()), now))
                .filter(Objects::nonNull)
                .sorted(Comparator
                        .comparingInt(WeakCharDto::lapses).reversed()
                        .thenComparing((WeakCharDto w) -> w.state() == SrsState.RELEARNING).reversed()
                        .thenComparing(WeakCharDto::autoHard).reversed()
                        .thenComparingDouble(WeakCharDto::stability))
                .limit(15)
                .toList();

        List<ForecastDayDto> upcomingForecast = buildUpcomingForecast(cards, now);

        List<Lesson> allLessons = lessonRepository.findAll().stream()
                .sorted(Comparator
                        .comparingInt((Lesson l) -> l.getCourse().getOrderIndex())
                        .thenComparingInt(Lesson::getOrderIndex))
                .toList();
        Map<Long, UserLessonProgress> progressByLessonId = new HashMap<>();
        for (UserLessonProgress p : userLessonProgressRepository.findByUserId(user.getId())) {
            progressByLessonId.put(p.getLesson().getId(), p);
        }

        boolean anyStarted = !progressByLessonId.isEmpty();
        List<LessonStatsDto> lessonProgress = new ArrayList<>();
        for (int i = 0; i < allLessons.size(); i++) {
            Lesson l = allLessons.get(i);
            UserLessonProgress p = progressByLessonId.get(l.getId());
            LessonProgressStatus status;
            int masteryPercent;
            if (p != null) {
                status = p.getStatus();
                masteryPercent = p.getMasteryPercent();
            } else if (i == 0 && !anyStarted) {
                status = LessonProgressStatus.IN_PROGRESS;
                masteryPercent = 0;
            } else {
                status = LessonProgressStatus.LOCKED;
                masteryPercent = 0;
            }
            int expected = uniqueTextsByLesson.getOrDefault(l.getId(), Set.of()).size();
            int enrolled = enrolledCardsByLesson.getOrDefault(l.getId(), 0);
            int due = dueCardsByLesson.getOrDefault(l.getId(), 0);
            lessonProgress.add(new LessonStatsDto(
                    l.getId(),
                    l.getCourse().getCode(),
                    l.getLessonNumber(),
                    l.getTitle(),
                    status,
                    masteryPercent,
                    due,
                    Math.max(enrolled, expected)
            ));
        }

        List<Submission> submissions = submissionRepository.findByUserIdOrderByCreatedAtDesc(user.getId());
        List<Integer> scores = submissions.stream()
                .map(Submission::getScore)
                .filter(Objects::nonNull)
                .toList();
        Integer averageSubmissionScore = scores.isEmpty()
                ? null
                : (int) Math.round(scores.stream().mapToInt(Integer::intValue).average().orElse(0.0));

        List<RecentSubmissionSummaryDto> recentSubmissions = submissions.stream()
                .limit(5)
                .map(sub -> new RecentSubmissionSummaryDto(
                        sub.getId(),
                        sub.getLesson().getId(),
                        sub.getLesson().getTitle(),
                        sub.getMode().name(),
                        sub.getScore(),
                        sub.getCreatedAt()
                ))
                .toList();

        return new DashboardAnalyticsDto(
                user.getStreakDays(),
                dueCount,
                masteredCount,
                learningCount,
                relearningCount,
                newCount,
                cards.size(),
                learnedHanzi.size(),
                masteredHanzi.size(),
                hanziCharacterRepository.count(),
                averageRetentionPercent,
                submissions.size(),
                averageSubmissionScore,
                weakCharacters,
                upcomingForecast,
                lessonProgress,
                recentSubmissions
        );
    }

    @Transactional
    public BoostWeakCharsResponse boostWeakCharacters(String email, List<String> charValues) {
        User user = findUser(email);
        Instant now = Instant.now();
        int boosted = 0;

        for (String raw : charValues) {
            if (raw == null || raw.isBlank()) continue;
            String ch = raw.trim();
            if (!hanziCharacterRepository.existsById(ch)) continue;

            UserSrsCard card = userSrsCardRepository
                    .findByUserIdAndTargetTypeAndTargetIdAndDirection(user.getId(), SrsTargetType.HANZI, ch, SrsDirection.RECOGNIZE)
                    .orElseGet(() -> {
                        UserSrsCard created = new UserSrsCard();
                        created.setUser(user);
                        created.setTargetType(SrsTargetType.HANZI);
                        created.setTargetId(ch);
                        created.setDirection(SrsDirection.RECOGNIZE);
                        created.setState(SrsState.NEW);
                        return created;
                    });
            card.setNextReviewAt(now);
            userSrsCardRepository.save(card);
            boosted++;
        }

        List<UserSrsCard> rawAfterBoost = userSrsCardRepository.findByUserId(user.getId()).stream()
                .filter(c -> c.getDirection() == SrsDirection.RECOGNIZE)
                .toList();
        Map<Long, Vocabulary> vocabById = SrsService.loadVocabMap(rawAfterBoost, vocabularyRepository);
        Instant checkNow = Instant.now();
        long totalDue = SrsService.canonicalizeCards(rawAfterBoost, vocabById).stream()
                .filter(c -> !c.getNextReviewAt().isAfter(checkNow))
                .count();
        return new BoostWeakCharsResponse(boosted, totalDue);
    }

    private UserSrsCard pickWeakerCard(UserSrsCard a, UserSrsCard b) {
        if (b.getLapses() != a.getLapses()) {
            return b.getLapses() > a.getLapses() ? b : a;
        }
        if ((b.getState() == SrsState.RELEARNING) != (a.getState() == SrsState.RELEARNING)) {
            return b.getState() == SrsState.RELEARNING ? b : a;
        }
        return b.getStability() < a.getStability() ? b : a;
    }

    private WeakCharDto buildWeakCharDto(String charValue, UserSrsCard card, HanziCharacter h, Instant now) {
        if (h == null) return null;
        boolean autoHard = h.getStrokeCount() != null && h.getStrokeCount() >= hardCharMinStrokes;
        boolean lowStability = (autoHard && card.getStability() < 3.0) || (card.getReps() > 0 && card.getStability() < 1.5);
        boolean isWeak = card.getLapses() > 0 || card.getState() == SrsState.RELEARNING || lowStability;
        if (!isWeak) return null;

        String reasonLabel;
        if (card.getLapses() > 0) {
            reasonLabel = "Hay quên (" + card.getLapses() + " lần)";
        } else if (card.getState() == SrsState.RELEARNING) {
            reasonLabel = "Đang học lại";
        } else if (autoHard) {
            reasonLabel = "Chữ nhiều nét (" + h.getStrokeCount() + " nét)";
        } else {
            reasonLabel = "Độ bền trí nhớ thấp";
        }

        return new WeakCharDto(
                h.getCharValue(),
                h.getPinyinDefault(),
                h.getMeaningVi(),
                h.getRadical(),
                h.getStrokeCount(),
                h.getDecomposition(),
                h.getMnemonicVi(),
                h.getConfusableChars(),
                card.getLapses(),
                card.getReps(),
                Math.round(card.getStability() * 10.0) / 10.0,
                Math.round(card.getDifficulty() * 10.0) / 10.0,
                card.getState(),
                autoHard,
                reasonLabel,
                !card.getNextReviewAt().isAfter(now),
                card.getNextReviewAt()
        );
    }

    private List<ForecastDayDto> buildUpcomingForecast(List<UserSrsCard> cards, Instant now) {
        LocalDate today = LocalDate.now(StudyProgressService.VN_ZONE);
        List<ForecastDayDto> days = new ArrayList<>(7);
        for (int offset = 0; offset < 7; offset++) {
            LocalDate date = today.plusDays(offset);
            Instant dayStart = date.atStartOfDay(StudyProgressService.VN_ZONE).toInstant();
            Instant dayEnd = date.plusDays(1).atStartOfDay(StudyProgressService.VN_ZONE).toInstant();

            int count = 0;
            for (UserSrsCard card : cards) {
                Instant due = card.getNextReviewAt();
                if (offset == 0) {
                    if (due.isBefore(dayEnd)) {
                        count++;
                    }
                } else if (!due.isBefore(dayStart) && due.isBefore(dayEnd)) {
                    count++;
                }
            }
            String label = switch (offset) {
                case 0 -> "Hôm nay";
                case 1 -> "Ngày mai";
                default -> date.format(SHORT_DATE_FMT);
            };
            days.add(new ForecastDayDto(date.toString(), label, count));
        }
        return days;
    }

    private User findUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }
}
