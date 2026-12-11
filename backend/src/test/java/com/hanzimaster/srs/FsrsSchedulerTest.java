package com.hanzimaster.srs;

import com.hanzimaster.srs.FsrsScheduler.ScheduleOutcome;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.*;

class FsrsSchedulerTest {

    private final FsrsScheduler scheduler = new FsrsScheduler();

    @Test
    void newCardTransitionsAcrossRatings() {
        Instant now = Instant.parse("2026-12-08T10:00:00Z");

        UserSrsCard againCard = new UserSrsCard();
        ScheduleOutcome again = scheduler.schedule(againCard, SrsRating.AGAIN, now);
        assertEquals(SrsState.LEARNING, again.state());
        assertEquals(1, again.lapses());
        assertEquals("5 phút", again.intervalLabel());

        UserSrsCard goodCard = new UserSrsCard();
        ScheduleOutcome good = scheduler.schedule(goodCard, SrsRating.GOOD, now);
        assertEquals(SrsState.REVIEW, good.state());
        assertEquals(0, good.lapses());
        assertTrue(good.nextReviewAt().isAfter(now));

        UserSrsCard easyCard = new UserSrsCard();
        ScheduleOutcome easy = scheduler.schedule(easyCard, SrsRating.EASY, now);
        assertEquals(SrsState.REVIEW, easy.state());
        assertTrue(easy.nextReviewAt().isAfter(good.nextReviewAt()));
    }

    @Test
    void reviewCardGrowsStabilityAndHandlesLapse() {
        Instant t0 = Instant.parse("2026-12-01T10:00:00Z");
        UserSrsCard card = new UserSrsCard();
        ScheduleOutcome first = scheduler.schedule(card, SrsRating.GOOD, t0);

        card.setStability(first.stability());
        card.setDifficulty(first.difficulty());
        card.setReps(first.reps());
        card.setLapses(first.lapses());
        card.setState(first.state());
        card.setLastReviewAt(t0);

        Instant t1 = t0.plus(3, ChronoUnit.DAYS);
        ScheduleOutcome second = scheduler.schedule(card, SrsRating.GOOD, t1);
        assertEquals(SrsState.REVIEW, second.state());
        assertTrue(second.stability() > first.stability());
        assertFalse(Double.isNaN(second.stability()));
        assertTrue(second.difficulty() >= 1.0 && second.difficulty() <= 10.0);

        card.setStability(second.stability());
        card.setDifficulty(second.difficulty());
        card.setReps(second.reps());
        card.setLastReviewAt(t1);

        ScheduleOutcome lapsed = scheduler.schedule(card, SrsRating.AGAIN, t1.plus(10, ChronoUnit.DAYS));
        assertEquals(SrsState.RELEARNING, lapsed.state());
        assertEquals(1, lapsed.lapses());
        assertEquals("10 phút", lapsed.intervalLabel());
    }

    @Test
    void previewIntervalsProvidesAllFourRatings() {
        UserSrsCard card = new UserSrsCard();
        Map<String, String> previews = scheduler.previewIntervals(card, Instant.now());
        assertEquals(4, previews.size());
        assertEquals("5 phút", previews.get("AGAIN"));
        assertEquals("10 phút", previews.get("HARD"));
        assertNotNull(previews.get("GOOD"));
        assertNotNull(previews.get("EASY"));
    }

    @Test
    void autoHardCardEnforcesFrequentReinforcement() {
        Instant t0 = Instant.parse("2026-12-08T10:00:00Z");
        UserSrsCard card = new UserSrsCard();
        card.setDifficulty(8.0);

        // 1st recall (even if rated EASY) stays in LEARNING (10 phút)
        ScheduleOutcome step1 = scheduler.schedule(card, SrsRating.EASY, t0, true);
        assertEquals(SrsState.LEARNING, step1.state());
        assertEquals("10 phút", step1.intervalLabel());
        assertTrue(step1.difficulty() >= 7.8);

        card.setReps(step1.reps());
        card.setStability(step1.stability());
        card.setDifficulty(step1.difficulty());
        card.setState(step1.state());
        card.setLastReviewAt(t0);

        // 2nd recall -> 1 ngày
        Instant t1 = t0.plusSeconds(600);
        ScheduleOutcome step2 = scheduler.schedule(card, SrsRating.GOOD, t1, true);
        assertEquals(SrsState.REVIEW, step2.state());
        assertEquals("1 ngày", step2.intervalLabel());

        card.setReps(step2.reps());
        card.setStability(step2.stability());
        card.setDifficulty(step2.difficulty());
        card.setState(step2.state());
        card.setLastReviewAt(t1);

        // 3rd recall -> 2 ngày
        Instant t2 = t1.plus(1, ChronoUnit.DAYS);
        ScheduleOutcome step3 = scheduler.schedule(card, SrsRating.GOOD, t2, true);
        assertEquals(SrsState.REVIEW, step3.state());
        assertEquals("2 ngày", step3.intervalLabel());
    }
}
