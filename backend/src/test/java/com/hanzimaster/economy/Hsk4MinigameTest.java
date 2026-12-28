package com.hanzimaster.economy;

import com.hanzimaster.auth.User;
import com.hanzimaster.curriculum.HanziCharacterRepository;
import com.hanzimaster.curriculum.Vocabulary;
import com.hanzimaster.curriculum.VocabularyRepository;
import com.hanzimaster.exercise.ExerciseRepository;
import com.hanzimaster.exercise.ExerciseType;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

@ExtendWith(MockitoExtension.class)
class Hsk4MinigameTest {
    @Mock EconomyService economy;
    @Mock VocabularyRepository vocabulary;
    @Mock HanziCharacterRepository hanzi;
    @Mock ExerciseRepository exercises;
    @InjectMocks MinigameService games;

    @Test
    void amazonHasItsOwnCompletePool() {
        var pool = FishCatalog.all().stream().filter(spec -> "HSK4".equals(spec.zoneCode())).toList();
        assertEquals(36, pool.size());
        assertEquals(36, pool.stream().map(FishCatalog.FishSpec::code).distinct().count());
        assertEquals(5, pool.stream().map(FishCatalog.FishSpec::rarity).distinct().count());
        var items = pool.stream().filter(spec -> FishCatalog.isItem(spec.code())).toList();
        assertEquals(11, items.size());
        for (var item : items) {
            assertNull(FishCatalog.rollLengthCm(item));
            assertFalse(FishCatalog.rollShiny(item));
        }
        for (boolean premium : List.of(false, true)) {
            for (boolean lucky : List.of(false, true)) {
                for (int i = 0; i < 100; i++) {
                    assertTrue(pool.contains(FishCatalog.rollRandomFish("HSK4", premium, lucky)));
                }
            }
        }
    }

    @Test
    void fishingAndBothDungeonEncountersUseTheFourthCourse() {
        var course = List.of("HSK4_V3");
        var player = mock(User.class);
        when(player.getFishingBait()).thenReturn(1);
        when(economy.findUser("player")).thenReturn(player);
        var words = List.of("爱情", "毕业", "标准", "安全").stream().map(text -> {
            var word = new Vocabulary();
            word.setSimplified(text);
            word.setMeaningVi("meaning of " + text);
            return word;
        }).toList();
        when(vocabulary.findByLessonCourseCodeIn(course)).thenReturn(words);

        var challenges = List.of(games.generateFishingChallenge("player", "HSK4"),
                games.buildChallengeForDungeon("HSK4", false),
                games.buildChallengeForDungeon("HSK4", true));
        for (var challenge : challenges) {
            assertEquals("HSK4", challenge.hskScope());
            assertEquals(4, challenge.options().size());
            assertTrue(challenge.options().contains(challenge.correctAnswer()));
        }
        verify(exercises, times(3)).findByLessonCourseCodeInAndTypeIn(
                course, List.of(ExerciseType.CLOZE, ExerciseType.REORDER));
        verify(hanzi, times(3)).findByFirstLessonCourseCodeIn(course);
        assertNotNull(FishCatalog.rollRandomFish("HSK4", false, false));
    }
}
