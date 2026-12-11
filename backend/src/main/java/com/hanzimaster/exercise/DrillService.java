package com.hanzimaster.exercise;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.common.ResourceNotFoundException;
import com.hanzimaster.curriculum.*;
import com.hanzimaster.exercise.dto.DrillDtos.*;
import com.hanzimaster.srs.SrsService;
import com.hanzimaster.srs.SrsTargetType;
import com.hanzimaster.srs.StudyProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.*;

@Service
@RequiredArgsConstructor
public class DrillService {

    private final LessonRepository lessonRepository;
    private final HanziCharacterRepository hanziCharacterRepository;
    private final VocabularyRepository vocabularyRepository;
    private final UserRepository userRepository;
    private final SrsService srsService;
    private final StudyProgressService studyProgressService;

    private record TargetItem(
            SrsTargetType targetType,
            String targetId,
            String zh,
            String pinyin,
            String meaningVi,
            String mnemonicVi,
            List<String> confusableChars
    ) {
    }

    @Transactional(readOnly = true)
    public List<DrillQuestionDto> generateLessonDrills(Long lessonId, DrillMode mode, int count) {
        Lesson lesson = lessonRepository.findById(lessonId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + lessonId));

        Long courseId = lesson.getCourse().getId();
        int maxOrder = lesson.getOrderIndex();

        List<HanziCharacter> lessonHanzi = hanziCharacterRepository.findByFirstLessonIdOrderByCharValueAsc(lessonId);
        List<Vocabulary> lessonVocab = vocabularyRepository.findByLessonIdOrderByOrderIndexAsc(lessonId);
        List<HanziCharacter> scopedHanzi = hanziCharacterRepository
                .findByFirstLessonCourseIdAndFirstLessonOrderIndexLessThanEqual(courseId, maxOrder);
        List<Vocabulary> scopedVocab = vocabularyRepository
                .findByLessonCourseIdAndLessonOrderIndexLessThanEqual(courseId, maxOrder);

        List<TargetItem> lessonTargets = buildTargetList(lessonHanzi, lessonVocab);
        List<TargetItem> scopedTargets = buildTargetList(scopedHanzi, scopedVocab);
        if (lessonTargets.isEmpty()) {
            lessonTargets = scopedTargets;
        }
        if (lessonTargets.isEmpty()) {
            return List.of();
        }

        int safeCount = Math.max(1, Math.min(count, 20));
        Random rng = new Random();

        List<DrillQuestionDto> questions = new ArrayList<>();
        List<DrillMode> mixedPool = List.of(DrillMode.CONFUSABLE, DrillMode.MEANING, DrillMode.HANZI, DrillMode.LISTENING);

        List<TargetItem> shuffledTargets = new ArrayList<>(lessonTargets);
        Collections.shuffle(shuffledTargets, rng);

        int idx = 0;
        int guard = 0;
        while (questions.size() < safeCount && guard < safeCount * 4) {
            guard++;
            DrillMode chosenMode = (mode == DrillMode.MIXED)
                    ? mixedPool.get(questions.size() % mixedPool.size())
                    : mode;

            TargetItem target = shuffledTargets.get(idx % shuffledTargets.size());
            idx++;

            if (chosenMode == DrillMode.CONFUSABLE) {
                TargetItem hanziTarget = pickHanziForConfusable(lessonHanzi, scopedHanzi, rng, idx);
                if (hanziTarget != null) {
                    DrillQuestionDto q = buildConfusableQuestion(hanziTarget, scopedHanzi, rng, questions.size() + 1);
                    if (q != null) {
                        questions.add(q);
                        continue;
                    }
                }
                if (mode == DrillMode.CONFUSABLE) {
                    continue;
                }
                chosenMode = DrillMode.HANZI;
            }

            DrillQuestionDto q = switch (chosenMode) {
                case MEANING -> buildMeaningQuestion(target, scopedTargets, rng, questions.size() + 1);
                case HANZI -> buildHanziQuestion(target, scopedTargets, rng, questions.size() + 1);
                case LISTENING -> buildListeningQuestion(target, scopedTargets, rng, questions.size() + 1);
                default -> buildMeaningQuestion(target, scopedTargets, rng, questions.size() + 1);
            };
            if (q != null) {
                questions.add(q);
            }
        }
        return questions;
    }

    @Transactional
    public DrillSubmitResponse submitDrillResults(String email, DrillSubmitRequest request) {
        User user = userRepository.findByEmailIgnoreCase(email)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy người dùng"));
        Lesson lesson = lessonRepository.findById(request.lessonId())
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy bài học id=" + request.lessonId()));

        int correctCount = 0;
        List<String> weakTargets = new ArrayList<>();
        for (DrillAnswerItem item : request.answers()) {
            if (item.correct()) {
                correctCount++;
            } else {
                weakTargets.add(item.targetId());
            }
            srsService.recordDrillOutcome(user, item.targetType(), item.targetId(), item.correct());
        }

        int total = request.answers().size();
        int scorePercent = total == 0 ? 0 : (int) Math.round((correctCount * 100.0) / total);
        int streakDays = studyProgressService.recordStudyActivity(user);
        int masteryPercent = studyProgressService.recalculateLessonProgress(user, lesson);

        return new DrillSubmitResponse(
                correctCount,
                total,
                scorePercent,
                streakDays,
                masteryPercent,
                weakTargets.stream().distinct().toList()
        );
    }

    private TargetItem pickHanziForConfusable(
            List<HanziCharacter> lessonHanzi,
            List<HanziCharacter> scopedHanzi,
            Random rng,
            int seedOffset
    ) {
        List<HanziCharacter> withConfusables = lessonHanzi.stream()
                .filter(h -> h.getConfusableChars() != null && !h.getConfusableChars().isEmpty())
                .toList();
        List<HanziCharacter> pool = !withConfusables.isEmpty()
                ? withConfusables
                : (!lessonHanzi.isEmpty() ? lessonHanzi : scopedHanzi);
        if (pool.isEmpty()) {
            return null;
        }
        HanziCharacter chosen = pool.get(Math.floorMod(seedOffset + rng.nextInt(pool.size()), pool.size()));
        return toTargetItem(chosen);
    }

    private DrillQuestionDto buildConfusableQuestion(
            TargetItem target,
            List<HanziCharacter> scopedHanzi,
            Random rng,
            int num
    ) {
        LinkedHashSet<String> options = new LinkedHashSet<>();
        options.add(target.zh());
        if (target.confusableChars() != null) {
            for (String conf : target.confusableChars()) {
                if (options.size() >= 4) break;
                if (conf != null && !conf.isBlank()) {
                    options.add(conf.trim());
                }
            }
        }
        List<HanziCharacter> fallback = new ArrayList<>(scopedHanzi);
        Collections.shuffle(fallback, rng);
        for (HanziCharacter h : fallback) {
            if (options.size() >= 4) break;
            options.add(h.getCharValue());
        }
        if (options.size() < 2) {
            return null;
        }
        List<String> shuffledOptions = new ArrayList<>(options);
        Collections.shuffle(shuffledOptions, rng);

        return new DrillQuestionDto(
                "Q" + num + "-" + target.targetId(),
                DrillMode.CONFUSABLE.name(),
                SrsTargetType.HANZI,
                target.targetId(),
                target.meaningVi(),
                "Chọn đúng mặt chữ Hán (cẩn thận chữ dễ nhầm 形近字)",
                target.zh(),
                shuffledOptions,
                target.zh(),
                target.pinyin(),
                target.meaningVi(),
                target.mnemonicVi()
        );
    }

    private DrillQuestionDto buildMeaningQuestion(
            TargetItem target,
            List<TargetItem> scopedTargets,
            Random rng,
            int num
    ) {
        LinkedHashSet<String> options = new LinkedHashSet<>();
        options.add(target.meaningVi());
        List<TargetItem> pool = new ArrayList<>(scopedTargets);
        Collections.shuffle(pool, rng);
        for (TargetItem item : pool) {
            if (options.size() >= 4) break;
            if (!item.zh().equals(target.zh())) {
                options.add(item.meaningVi());
            }
        }
        if (options.size() < 2) {
            return null;
        }
        List<String> shuffledOptions = new ArrayList<>(options);
        Collections.shuffle(shuffledOptions, rng);

        return new DrillQuestionDto(
                "Q" + num + "-" + target.targetId(),
                DrillMode.MEANING.name(),
                target.targetType(),
                target.targetId(),
                target.zh(),
                "Chọn nghĩa tiếng Việt đúng của chữ/từ này",
                target.zh(),
                shuffledOptions,
                target.meaningVi(),
                target.pinyin(),
                target.meaningVi(),
                target.mnemonicVi()
        );
    }

    private DrillQuestionDto buildHanziQuestion(
            TargetItem target,
            List<TargetItem> scopedTargets,
            Random rng,
            int num
    ) {
        LinkedHashSet<String> options = new LinkedHashSet<>();
        options.add(target.zh());
        List<TargetItem> pool = new ArrayList<>(scopedTargets);
        Collections.shuffle(pool, rng);
        for (TargetItem item : pool) {
            if (options.size() >= 4) break;
            options.add(item.zh());
        }
        if (options.size() < 2) {
            return null;
        }
        List<String> shuffledOptions = new ArrayList<>(options);
        Collections.shuffle(shuffledOptions, rng);

        return new DrillQuestionDto(
                "Q" + num + "-" + target.targetId(),
                DrillMode.HANZI.name(),
                target.targetType(),
                target.targetId(),
                target.meaningVi(),
                "Chọn mặt chữ Hán tương ứng với nghĩa tiếng Việt",
                target.zh(),
                shuffledOptions,
                target.zh(),
                target.pinyin(),
                target.meaningVi(),
                target.mnemonicVi()
        );
    }

    private DrillQuestionDto buildListeningQuestion(
            TargetItem target,
            List<TargetItem> scopedTargets,
            Random rng,
            int num
    ) {
        LinkedHashSet<String> options = new LinkedHashSet<>();
        options.add(target.zh());
        List<TargetItem> pool = new ArrayList<>(scopedTargets);
        Collections.shuffle(pool, rng);
        for (TargetItem item : pool) {
            if (options.size() >= 4) break;
            options.add(item.zh());
        }
        if (options.size() < 2) {
            return null;
        }
        List<String> shuffledOptions = new ArrayList<>(options);
        Collections.shuffle(shuffledOptions, rng);

        return new DrillQuestionDto(
                "Q" + num + "-" + target.targetId(),
                DrillMode.LISTENING.name(),
                target.targetType(),
                target.targetId(),
                "Nghe phát âm & chọn mặt chữ",
                "Không hiện Pinyin — tập phản xạ âm thanh trực tiếp với mặt chữ",
                target.zh(),
                shuffledOptions,
                target.zh(),
                target.pinyin(),
                target.meaningVi(),
                target.mnemonicVi()
        );
    }

    private List<TargetItem> buildTargetList(List<HanziCharacter> hanziList, List<Vocabulary> vocabList) {
        List<TargetItem> items = new ArrayList<>();
        Set<String> seenZh = new HashSet<>();
        for (Vocabulary v : vocabList) {
            if (seenZh.add(v.getSimplified())) {
                items.add(new TargetItem(
                        SrsTargetType.VOCAB,
                        String.valueOf(v.getId()),
                        v.getSimplified(),
                        v.getPinyin(),
                        v.getMeaningVi(),
                        null,
                        List.of()
                ));
            }
        }
        for (HanziCharacter h : hanziList) {
            if (seenZh.add(h.getCharValue())) {
                items.add(toTargetItem(h));
            }
        }
        return items;
    }

    private static TargetItem toTargetItem(HanziCharacter h) {
        return new TargetItem(
                SrsTargetType.HANZI,
                h.getCharValue(),
                h.getCharValue(),
                h.getPinyinDefault(),
                h.getMeaningVi(),
                h.getMnemonicVi(),
                h.getConfusableChars()
        );
    }
}
