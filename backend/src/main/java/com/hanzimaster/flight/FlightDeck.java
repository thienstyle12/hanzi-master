package com.hanzimaster.flight;

import com.hanzimaster.curriculum.VocabularyRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Component;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.stream.Collectors;

@Component
@RequiredArgsConstructor
class FlightDeck {
    private static final List<String> COURSES = List.of("HANYU_1A", "HSK2_V3", "HSK3_V3", "HSK4_V3");
    private final VocabularyRepository vocabulary;
    private final Map<Integer, List<Word>> pools = new ConcurrentHashMap<>();

    record Question(String prompt, List<String> choices, int correct, String pinyin) {}
    private record Word(String hanzi, String prompt, Set<String> meanings, String pinyin) {}

    private List<Word> load(int level) {
        Map<String, Word> words = new LinkedHashMap<>();
        for (var v : vocabulary.findByLessonCourseCodeIn(List.of(COURSES.get(level - 1)))) {
            String hanzi = v.getSimplified();
            if (v.getPinyin() == null || v.getPinyin().isBlank()) continue;
            if (hanzi == null || !hanzi.matches("\\p{IsHan}{1,5}") || v.getMeaningVi() == null) continue;
            String definition = v.getMeaningVi().replaceAll("\\([^)]*\\)", "").strip();
            Set<String> meanings = Arrays.stream(definition.split("[,;/|]"))
                    .map(String::strip).filter(s -> !s.isBlank()).map(s -> s.toLowerCase(Locale.ROOT))
                    .collect(Collectors.toCollection(LinkedHashSet::new));
            if (meanings.isEmpty()) continue;
            String prompt = meanings.iterator().next();
            if (prompt.length() <= 36 && !prompt.matches(".*\\p{IsHan}.*")) {
                words.putIfAbsent(hanzi, new Word(hanzi, prompt, meanings, v.getPinyin().strip()));
            }
        }
        if (words.size() < 3) throw new IllegalArgumentException("Cấp HSK này chưa đủ từ để chơi.");
        return List.copyOf(words.values());
    }

    List<Question> draw(int level) {
        if (level < 1 || level > COURSES.size()) throw new IllegalArgumentException("Hãy chọn HSK 1–4.");
        var pool = pools.computeIfAbsent(level, this::load);
        var targets = new ArrayList<>(pool);
        Collections.shuffle(targets);
        var questions = new ArrayList<Question>();
        var candidates = new ArrayList<>(pool);
        for (Word target : targets) {
            Collections.shuffle(candidates);
            List<String> choices = new ArrayList<>(List.of(target.hanzi));
            for (Word other : candidates) {
                if (Collections.disjoint(target.meanings, other.meanings)) choices.add(other.hanzi);
                if (choices.size() == 3) break;
            }
            if (choices.size() < 3) continue;
            Collections.shuffle(choices);
            questions.add(new Question(target.prompt, List.copyOf(choices), choices.indexOf(target.hanzi), target.pinyin));
            if (questions.size() == 50) break;
        }
        if (questions.isEmpty()) throw new IllegalArgumentException("Chưa đủ đáp án phân biệt cho cấp này.");
        return List.copyOf(questions);
    }
}
