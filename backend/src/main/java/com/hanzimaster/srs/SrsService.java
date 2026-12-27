package com.hanzimaster.srs;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.economy.EconomyService;
import com.hanzimaster.srs.FsrsScheduler.ScheduleOutcome;
import com.hanzimaster.srs.dto.SrsDtos.*;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.time.LocalDate;
import java.util.*;

@Service
@RequiredArgsConstructor
public class SrsService {

    private final UserRepository userRepository;
    private final LessonRepository lessonRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabularyRepository vocabularyRepository;
    private final UserSrsCardRepository userSrsCardRepository;
    private final FsrsScheduler fsrsScheduler;
    private final StudyProgressService studyProgressService;
    private final EconomyService economyService;

    @Value("${app.srs.hard-char-min-strokes:9}")
    private int hardCharMinStrokes = 9;

    @Value("${app.srs.hard-vocab-min-total-strokes:15}")
    private int hardVocabMinTotalStrokes = 15;

    private record StrokeComplexity(boolean autoHard, Integer totalStrokes, String reason) {
    }

    @Transactional
    public EnrollLessonResponse enrollLesson(String email, Long lessonId) {
        User user = findUser(email);
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        List<HanziCharacter> hanziList = hanziCharacterRepository.findByFirstLessonIdOrderByCharValueAsc(lessonId);
        List<Vocabulary> vocabList = vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);

        int created = 0;
        Set<String> uniqueLessonTexts = new LinkedHashSet<>();
        for (HanziCharacter h : hanziList) {
            String ch = h.getCharValue().trim();
            uniqueLessonTexts.add(ch);
            if (ensureCardExists(user, SrsTargetType.HANZI, ch, SrsDirection.RECOGNIZE)) {
                created++;
            }
        }
        for (Vocabulary v : vocabList) {
            String text = v.getSimplified().trim();
            uniqueLessonTexts.add(text);
            if (hanziCharacterRepository.existsById(text)) {
                if (ensureCardExists(user, SrsTargetType.HANZI, text, SrsDirection.RECOGNIZE)) {
                    created++;
                }
            } else {
                String vocabId = String.valueOf(v.getId());
                if (ensureCardExists(user, SrsTargetType.VOCAB, vocabId, SrsDirection.RECOGNIZE)) {
                    created++;
                }
            }
        }

        studyProgressService.recalculateLessonProgress(user, lesson);
        if (created > 0) {
            economyService.incrementQuestProgress(user, EconomyService.QUEST_STUDY_VOCAB_5, created);
        }
        return new EnrollLessonResponse(lessonId, created, uniqueLessonTexts.size());
    }

    @Transactional
    public List<SrsCardDto> getDueCards(String email, Long lessonId, int limit) {
        User user = findUser(email);
        int safeLimit = Math.max(1, Math.min(limit, 100));

        Set<String> lessonTexts = null;
        List<UserSrsCard> canonicalCards = loadCanonicalCards(user.getId());
        Map<Long, Vocabulary> vocabById = loadVocabMap(canonicalCards, vocabularyRepository);

        if (lessonId != null) {
            if (!lessonRepository.existsById(lessonId)) {
                throw new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId);
            }
            Set<String> textsForLesson = collectLessonTexts(lessonId);
            Map<Long, Vocabulary> initialVocabById = vocabById;
            boolean hasAnyLessonCard = canonicalCards.stream()
                    .anyMatch(c -> textsForLesson.contains(resolveCardText(c, initialVocabById)));
            if (!hasAnyLessonCard && !textsForLesson.isEmpty()) {
                enrollLesson(email, lessonId);
                canonicalCards = loadCanonicalCards(user.getId());
                vocabById = loadVocabMap(canonicalCards, vocabularyRepository);
            }
            lessonTexts = textsForLesson;
        }

        // Enrollment can create cards due just after the request started.
        Instant now = Instant.now();
        Set<String> finalLessonTexts = lessonTexts;
        Map<Long, Vocabulary> finalVocabById = vocabById;
        List<UserSrsCard> filtered = canonicalCards.stream()
                .filter(c -> finalLessonTexts == null || finalLessonTexts.contains(resolveCardText(c, finalVocabById)))
                .filter(c -> !c.getNextReviewAt().isAfter(now))
                .sorted(Comparator.comparing(UserSrsCard::getNextReviewAt))
                .limit(safeLimit)
                .toList();

        return hydrateCards(filtered, now);
    }

    @Transactional
    public ReviewResultDto submitReview(String email, ReviewRequest request) {
        User user = findUser(email);
        UserSrsCard card = userSrsCardRepository.findById(request.cardId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy thẻ SRS id=" + request.cardId()));

        if (!card.getUser().getId().equals(user.getId())) {
            throw new AccessDeniedException("Bạn không có quyền ôn thẻ này");
        }

        SrsRating rating = SrsRating.fromCode(request.rating());
        Instant now = Instant.now();
        boolean autoHard = evaluateComplexity(card.getTargetType(), card.getTargetId()).autoHard();
        ScheduleOutcome outcome = applySchedule(card, rating, now, autoHard);
        if (Boolean.TRUE.equals(request.dueImmediately()) && rating == SrsRating.AGAIN) {
            card.setNextReviewAt(now);
            userSrsCardRepository.save(card);
        }

        int streakDays = studyProgressService.recordStudyActivity(user);
        Lesson targetLesson = resolveLessonForTarget(card.getTargetType(), card.getTargetId());
        studyProgressService.recalculateLessonProgress(user, targetLesson);
        economyService.incrementQuestProgress(user, EconomyService.QUEST_STUDY_REVIEW_5, 1);
        if (card.getTargetType() == SrsTargetType.VOCAB || card.getReps() <= 1) {
            economyService.incrementQuestProgress(user, EconomyService.QUEST_STUDY_VOCAB_5, 1);
        }

        return new ReviewResultDto(
                card.getId(),
                card.getState(),
                card.getNextReviewAt(),
                outcome.intervalLabel(),
                streakDays
        );
    }

    @Transactional
    public ReviewResultDto recordStrokePractice(String email, StrokeResultRequest request) {
        if (!request.blindMode()) {
            throw new IllegalArgumentException("Tập viết theo nét mẫu không được tính vào FSRS.");
        }
        User user = findUser(email);
        String charValue = request.charValue().trim();
        HanziCharacter hanzi = hanziCharacterRepository.findById(charValue)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy chữ Hán: " + charValue));

        UserSrsCard card = userSrsCardRepository
                .findByUserIdAndTargetTypeAndTargetIdAndDirection(user.getId(), SrsTargetType.HANZI, charValue, SrsDirection.RECOGNIZE)
                .orElseGet(() -> createNewCard(user, SrsTargetType.HANZI, charValue, SrsDirection.RECOGNIZE));

        SrsRating rating;
        if (request.totalMistakes() == 0) {
            rating = SrsRating.EASY;
        } else if (request.totalMistakes() <= 1) {
            rating = SrsRating.GOOD;
        } else if (request.totalMistakes() <= 3) {
            rating = SrsRating.HARD;
        } else {
            rating = SrsRating.AGAIN;
        }

        Instant now = Instant.now();
        boolean autoHard = evaluateHanziComplexity(hanzi).autoHard();
        ScheduleOutcome outcome = applySchedule(card, rating, now, autoHard);

        int streakDays = studyProgressService.recordStudyActivity(user);
        studyProgressService.recalculateLessonProgress(user, hanzi.getFirstLesson());
        economyService.incrementQuestProgress(user, EconomyService.QUEST_STUDY_REVIEW_5, 1);
        if (card.getTargetType() == SrsTargetType.VOCAB || card.getReps() <= 1) {
            economyService.incrementQuestProgress(user, EconomyService.QUEST_STUDY_VOCAB_5, 1);
        }

        return new ReviewResultDto(
                card.getId(),
                card.getState(),
                card.getNextReviewAt(),
                outcome.intervalLabel(),
                streakDays
        );
    }

    @Transactional(readOnly = true)
    public SrsSummaryDto getSummary(String email) {
        User user = findUser(email);
        Instant now = Instant.now();
        List<UserSrsCard> allCards = loadCanonicalCards(user.getId());

        long dueCount = 0;
        long newCount = 0;
        long learningCount = 0;
        long masteredCount = 0;

        for (UserSrsCard card : allCards) {
            if (!card.getNextReviewAt().isAfter(now)) {
                dueCount++;
            }
            switch (card.getState()) {
                case NEW -> newCount++;
                case LEARNING, RELEARNING -> learningCount++;
                case REVIEW -> masteredCount++;
            }
        }

        LocalDate today = LocalDate.now(StudyProgressService.VN_ZONE);
        boolean studiedToday = today.equals(user.getLastStudyDate());

        return new SrsSummaryDto(
                user.getStreakDays(),
                studiedToday,
                dueCount,
                newCount,
                learningCount,
                masteredCount,
                allCards.size()
        );
    }

    @Transactional
    public void recordDrillOutcome(User user, SrsTargetType targetType, String targetId, boolean correct) {
        UserSrsCard card = userSrsCardRepository
                .findByUserIdAndTargetTypeAndTargetIdAndDirection(user.getId(), targetType, targetId, SrsDirection.RECOGNIZE)
                .orElseGet(() -> createNewCard(user, targetType, targetId, SrsDirection.RECOGNIZE));

        Instant now = Instant.now();
        boolean autoHard = evaluateComplexity(targetType, targetId).autoHard();
        if (!correct) {
            applySchedule(card, SrsRating.AGAIN, now, autoHard);
        } else if (card.getState() == SrsState.NEW) {
            applySchedule(card, SrsRating.GOOD, now, autoHard);
        }
    }

    private ScheduleOutcome applySchedule(UserSrsCard card, SrsRating rating, Instant now, boolean autoHard) {
        ScheduleOutcome outcome = fsrsScheduler.schedule(card, rating, now, autoHard);
        card.setStability(outcome.stability());
        card.setDifficulty(outcome.difficulty());
        card.setReps(outcome.reps());
        card.setLapses(outcome.lapses());
        card.setState(outcome.state());
        card.setLastReviewAt(now);
        card.setNextReviewAt(outcome.nextReviewAt());
        userSrsCardRepository.save(card);
        return outcome;
    }

    private boolean ensureCardExists(User user, SrsTargetType type, String targetId, SrsDirection direction) {
        if (userSrsCardRepository.findByUserIdAndTargetTypeAndTargetIdAndDirection(user.getId(), type, targetId, direction).isPresent()) {
            return false;
        }
        createNewCard(user, type, targetId, direction);
        return true;
    }

    private UserSrsCard createNewCard(User user, SrsTargetType type, String targetId, SrsDirection direction) {
        UserSrsCard card = new UserSrsCard();
        card.setUser(user);
        card.setTargetType(type);
        card.setTargetId(targetId);
        card.setDirection(direction);
        card.setState(SrsState.NEW);
        if (evaluateComplexity(type, targetId).autoHard()) {
            card.setDifficulty(8.0);
        }
        card.setNextReviewAt(Instant.now());
        return userSrsCardRepository.save(card);
    }

    private StrokeComplexity evaluateComplexity(SrsTargetType type, String targetId) {
        if (type == SrsTargetType.HANZI) {
            return hanziCharacterRepository.findById(targetId)
                    .map(this::evaluateHanziComplexity)
                    .orElse(new StrokeComplexity(false, null, null));
        }
        return vocabularyRepository.findById(Long.parseLong(targetId))
                .map(v -> {
                    Set<String> chars = new HashSet<>();
                    v.getSimplified().codePoints()
                            .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                            .forEach(cp -> chars.add(new String(Character.toChars(cp))));
                    Map<String, HanziCharacter> map = new HashMap<>();
                    if (!chars.isEmpty()) {
                        for (HanziCharacter h : hanziCharacterRepository.findAllById(chars)) {
                            map.put(h.getCharValue(), h);
                        }
                    }
                    return evaluateVocabComplexity(v, map);
                })
                .orElse(new StrokeComplexity(false, null, null));
    }

    private StrokeComplexity evaluateHanziComplexity(HanziCharacter hanzi) {
        Integer strokes = hanzi.getStrokeCount();
        if (strokes != null && strokes >= hardCharMinStrokes) {
            return new StrokeComplexity(
                    true,
                    strokes,
                    "Chữ nhiều nét (" + strokes + " nét ≥ " + hardCharMinStrokes + ") — hệ thống tự động nhắc ôn dày"
            );
        }
        return new StrokeComplexity(false, strokes, null);
    }

    private StrokeComplexity evaluateVocabComplexity(Vocabulary vocab, Map<String, HanziCharacter> hanziMap) {
        int totalStrokes = 0;
        int maxCharStrokes = 0;
        boolean hasKnownStrokes = false;

        for (int cp : vocab.getSimplified().codePoints().toArray()) {
            if (Character.UnicodeScript.of(cp) != Character.UnicodeScript.HAN) continue;
            String ch = new String(Character.toChars(cp));
            HanziCharacter h = hanziMap.get(ch);
            if (h != null && h.getStrokeCount() != null) {
                hasKnownStrokes = true;
                totalStrokes += h.getStrokeCount();
                maxCharStrokes = Math.max(maxCharStrokes, h.getStrokeCount());
            }
        }

        if (!hasKnownStrokes) {
            return new StrokeComplexity(false, null, null);
        }
        if (maxCharStrokes >= hardCharMinStrokes) {
            return new StrokeComplexity(
                    true,
                    totalStrokes,
                    "Chứa chữ nhiều nét (" + maxCharStrokes + " nét ≥ " + hardCharMinStrokes + ") — hệ thống tự động nhắc ôn dày"
            );
        }
        if (totalStrokes >= hardVocabMinTotalStrokes) {
            return new StrokeComplexity(
                    true,
                    totalStrokes,
                    "Từ ghép nhiều nét (" + totalStrokes + " nét ≥ " + hardVocabMinTotalStrokes + ") — hệ thống tự động nhắc ôn dày"
            );
        }
        return new StrokeComplexity(false, totalStrokes, null);
    }

    private List<UserSrsCard> loadCanonicalCards(Long userId) {
        List<UserSrsCard> recognizeCards = userSrsCardRepository.findStudyCards(userId);
        return canonicalizeCards(recognizeCards, loadVocabMap(recognizeCards, vocabularyRepository));
    }

    static Map<Long, Vocabulary> loadVocabMap(List<UserSrsCard> cards, VocabularyRepository vocabularyRepository) {
        List<Long> vocabIds = new ArrayList<>();
        for (UserSrsCard c : cards) {
            if (c.getTargetType() == SrsTargetType.VOCAB) {
                try {
                    vocabIds.add(Long.parseLong(c.getTargetId()));
                } catch (NumberFormatException ignored) {
                    // ignore malformed legacy ids
                }
            }
        }
        Map<Long, Vocabulary> vocabById = new HashMap<>();
        if (!vocabIds.isEmpty()) {
            for (Vocabulary v : vocabularyRepository.findAllById(vocabIds)) {
                vocabById.put(v.getId(), v);
            }
        }
        return vocabById;
    }

    static List<UserSrsCard> canonicalizeCards(List<UserSrsCard> recognizeCards, Map<Long, Vocabulary> vocabById) {
        Map<String, UserSrsCard> byText = new LinkedHashMap<>();
        for (UserSrsCard card : recognizeCards) {
            if (card.getDirection() != SrsDirection.RECOGNIZE) {
                continue;
            }
            String text = resolveCardText(card, vocabById);
            if (text == null || text.isEmpty()) {
                continue;
            }
            byText.merge(text, card, SrsService::pickCanonicalCard);
        }
        return new ArrayList<>(byText.values());
    }

    static String resolveCardText(UserSrsCard card, Map<Long, Vocabulary> vocabById) {
        if (card.getTargetType() == SrsTargetType.HANZI) {
            return card.getTargetId() == null ? null : card.getTargetId().trim();
        }
        try {
            Vocabulary v = vocabById.get(Long.parseLong(card.getTargetId()));
            return (v == null || !v.isInCurriculum() || v.getSimplified() == null) ? null : v.getSimplified().trim();
        } catch (NumberFormatException ex) {
            return null;
        }
    }

    private static UserSrsCard pickCanonicalCard(UserSrsCard existing, UserSrsCard candidate) {
        if (existing.getTargetType() != candidate.getTargetType()) {
            return existing.getTargetType() == SrsTargetType.HANZI ? existing : candidate;
        }
        if (candidate.getReps() != existing.getReps()) {
            return candidate.getReps() > existing.getReps() ? candidate : existing;
        }
        if (Double.compare(candidate.getStability(), existing.getStability()) != 0) {
            return candidate.getStability() > existing.getStability() ? candidate : existing;
        }
        if (existing.getId() != null && candidate.getId() != null) {
            return candidate.getId() < existing.getId() ? candidate : existing;
        }
        return existing;
    }

    private Set<String> collectLessonTexts(Long lessonId) {
        Set<String> texts = new LinkedHashSet<>();
        for (HanziCharacter h : hanziCharacterRepository.findByFirstLessonIdOrderByCharValueAsc(lessonId)) {
            if (h.getCharValue() != null && !h.getCharValue().isBlank()) {
                texts.add(h.getCharValue().trim());
            }
        }
        for (Vocabulary v : vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId)) {
            if (v.getSimplified() != null && !v.getSimplified().isBlank()) {
                texts.add(v.getSimplified().trim());
            }
        }
        return texts;
    }

    private List<SrsCardDto> hydrateCards(List<UserSrsCard> cards, Instant now) {
        if (cards.isEmpty()) {
            return List.of();
        }

        Set<String> hanziIds = new HashSet<>();
        List<Long> vocabIds = new ArrayList<>();
        for (UserSrsCard c : cards) {
            if (c.getTargetType() == SrsTargetType.HANZI) {
                hanziIds.add(c.getTargetId());
            } else {
                vocabIds.add(Long.parseLong(c.getTargetId()));
            }
        }

        Map<Long, Vocabulary> vocabMap = new HashMap<>();
        if (!vocabIds.isEmpty()) {
            for (Vocabulary v : vocabularyRepository.findAllById(vocabIds)) {
                vocabMap.put(v.getId(), v);
                v.getSimplified().codePoints()
                        .filter(cp -> Character.UnicodeScript.of(cp) == Character.UnicodeScript.HAN)
                        .forEach(cp -> hanziIds.add(new String(Character.toChars(cp))));
            }
        }

        Map<String, HanziCharacter> hanziMap = new HashMap<>();
        if (!hanziIds.isEmpty()) {
            for (HanziCharacter h : hanziCharacterRepository.findAllById(hanziIds)) {
                hanziMap.put(h.getCharValue(), h);
            }
        }

        List<SrsCardDto> result = new ArrayList<>();
        for (UserSrsCard card : cards) {
            if (card.getTargetType() == SrsTargetType.HANZI) {
                HanziCharacter h = hanziMap.get(card.getTargetId());
                if (h == null) continue;
                StrokeComplexity complexity = evaluateHanziComplexity(h);
                Map<String, String> previews = fsrsScheduler.previewIntervals(card, now, complexity.autoHard());
                result.add(new SrsCardDto(
                        card.getId(),
                        card.getTargetType(),
                        card.getTargetId(),
                        card.getDirection(),
                        card.getState(),
                        card.getReps(),
                        card.getLapses(),
                        card.getStability(),
                        h.getCharValue(),
                        h.getPinyinDefault(),
                        h.getMeaningVi(),
                        h.getRadical(),
                        h.getStrokeCount(),
                        h.getDecomposition(),
                        h.getMnemonicVi(),
                        h.getConfusableChars(),
                        null,
                        null,
                        null,
                        complexity.autoHard(),
                        complexity.totalStrokes(),
                        complexity.reason(),
                        previews
                ));
            } else {
                Vocabulary v = vocabMap.get(Long.parseLong(card.getTargetId()));
                if (v == null) continue;
                StrokeComplexity complexity = evaluateVocabComplexity(v, hanziMap);
                Map<String, String> previews = fsrsScheduler.previewIntervals(card, now, complexity.autoHard());
                result.add(new SrsCardDto(
                        card.getId(),
                        card.getTargetType(),
                        card.getTargetId(),
                        card.getDirection(),
                        card.getState(),
                        card.getReps(),
                        card.getLapses(),
                        card.getStability(),
                        v.getSimplified(),
                        v.getPinyin(),
                        v.getMeaningVi(),
                        null,
                        null,
                        null,
                        null,
                        List.of(),
                        v.getExampleSentenceZh(),
                        v.getExampleSentencePinyin(),
                        v.getExampleSentenceVi(),
                        complexity.autoHard(),
                        complexity.totalStrokes(),
                        complexity.reason(),
                        previews
                ));
            }
        }
        return result;
    }

    private Lesson resolveLessonForTarget(SrsTargetType targetType, String targetId) {
        if (targetType == SrsTargetType.HANZI) {
            return hanziCharacterRepository.findById(targetId)
                    .map(HanziCharacter::getFirstLesson)
                    .orElse(null);
        }
        return vocabularyRepository.findById(Long.parseLong(targetId))
                .map(Vocabulary::getLesson)
                .orElse(null);
    }

    private User findUser(String email) {
        return userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
    }
}
