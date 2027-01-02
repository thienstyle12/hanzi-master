package com.hanzimaster.flight;

import com.hanzimaster.curriculum.Vocabulary;
import com.hanzimaster.curriculum.VocabularyRepository;
import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.concurrent.atomic.AtomicLong;

import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;

class FlightServiceTest {
    private final AtomicLong time = new AtomicLong(1000);
    private final VocabularyRepository vocab = mock(VocabularyRepository.class);
    private final FlightWallet wallet = mock(FlightWallet.class);
    private final FlightService service = new FlightService(new FlightDeck(vocab), wallet, time::get);

    FlightServiceTest() {
        var words = List.of(word("天", "trời", "tiān"), word("天空", "bầu trời / trời", "tiānkōng"),
                word("吃", "(Động từ) Ăn, dùng", "chī"), word("鱼", "cá", "yú"), word("猫", "mèo", "māo"),
                word("字", "chữ", " "));
        when(vocab.findByLessonCourseCodeIn(any())).thenReturn(words);
    }

    private Vocabulary word(String hanzi, String meaning, String pinyin) {
        var word = new Vocabulary();
        word.setSimplified(hanzi);
        word.setPinyin(pinyin);
        word.setMeaningVi(meaning);
        return word;
    }

    private FlightService.Snapshot match(String user, int level) {
        return service.enter(user, new FlightService.Entry(level, 3, true, ""));
    }

    private FlightService.Snapshot join(String user, String code) {
        return service.enter(user, new FlightService.Entry(1, 2, false, code));
    }

    private FlightService.Snapshot sync(String user, FlightService.Snapshot room, int tick) {
        return service.sync(user, new FlightService.State(room.code(), room.seat(), tick, List.of(), true, room.round(), false));
    }

    private FlightService.Snapshot ready(String user, FlightService.Snapshot room) {
        return service.sync(user, new FlightService.State(room.code(), room.seat(), 0, List.of(), true, room.round(), true));
    }

    @Test
    void soloUsesTheSelectedCourseAndDistinctChoices() {
        var solo = service.enter("a", new FlightService.Entry(4, 1, false, ""));
        verifyNoInteractions(wallet);
        assertFalse(solo.paid());
        verify(vocab).findByLessonCourseCodeIn(List.of("HSK4_V3"));
        assertEquals(5, solo.questions().size());
        for (var q : solo.questions()) {
            assertEquals(3, q.choices().stream().distinct().count());
            if (q.prompt().equals("ăn")) {
                assertEquals("吃", q.choices().get(q.correct()));
                assertEquals("chī", q.pinyin());
            }
            if (q.prompt().equals("trời")) assertFalse(q.choices().contains("天空"));
        }
        assertThrows(IllegalArgumentException.class, () -> match("b", 5));
    }

    @Test
    void queueIsLevelSpecificAndStartsOnlyAtThree() {
        var a = match("a", 1);
        assertNotEquals(a.code(), match("d", 2).code());
        var b = match("b", 1);
        assertEquals(0, b.startsAt());
        assertThrows(IllegalArgumentException.class, () -> join("c", a.code()));
        var c = match("c", 1);
        assertEquals(4000, c.startsAt());
        assertEquals(c.questions(), sync("a", a, 0).questions());
        assertEquals(c.startsAt(), sync("b", b, 0).startsAt());
        service.leave("c", c.code(), c.seat());
        assertEquals(0, sync("a", a, 0).startsAt());
        assertEquals(3, match("e", 1).players().size());
    }

    @Test
    void privateRoomSyncsAndEliminationIsFinal() {
        var a = join("a", "");
        assertThrows(IllegalArgumentException.class, () -> join("a", a.code()));
        var b = join("b", a.code().toLowerCase());
        assertEquals(2, b.players().size());
        assertThrows(IllegalArgumentException.class, () -> join("c", a.code()));
        assertThrows(IllegalArgumentException.class, () -> sync("b", a, 0));
        time.addAndGet(2999);
        sync("a", a, 0);
        verify(wallet, never()).charge(anyString(), anyList());
        time.incrementAndGet();
        assertTrue(sync("b", b, 0).paid());
        time.addAndGet(2500);
        sync("a", a, 300);
        var flying = service.sync("b", new FlightService.State(b.code(), b.seat(), 300, List.of(145, 210, 275), true));
        assertEquals("", flying.result());
        assertEquals(0, flying.credit());
        assertTrue(flying.players().getFirst().out());
        assertEquals(300, sync("a", a, 300).players().getLast().tick());
        assertEquals(b.startsAt(), service.watch("a", a.code(), a.seat()));
        verify(wallet, never()).settle(anyString(), any());
        time.addAndGet(2500);
        var win = sync("b", b, 600);
        assertEquals("WIN", win.result());
        assertEquals(90, win.credit());
        assertTrue(win.players().getFirst().out());
        assertEquals("LOSE", sync("a", a, 300).result());
        service.leave("a", a.code(), a.seat());
        service.cleanup();
        verify(wallet).charge(anyString(), eq(List.of("a", "b")));
        verify(wallet).settle(anyString(), eq("b"));
    }

    @Test
    void samePrivateSeatsReplayWithFreshRunsAndOneNewPotOnlyAfterBothReady() {
        var a = join("a", "");
        var b = join("b", a.code());
        time.addAndGet(5500);
        sync("a", a, 300);
        var endB = sync("b", b, 300);
        var endA = sync("a", a, 300);
        assertEquals(1, endA.round());
        assertEquals("DRAW", endA.result());
        assertEquals(0, endA.startsAt());
        assertTrue(ready("b", b).ready().isEmpty());
        assertEquals(List.of(1), ready("a", endA).ready());
        assertEquals(0, ready("a", endA).startsAt());
        var replay = ready("b", endB);
        assertEquals(a.code(), replay.code());
        assertEquals(b.seat(), replay.seat());
        assertEquals(time.get() + 3000, replay.startsAt());
        assertTrue(replay.players().stream().allMatch(p -> !p.out() && p.tick() == 0 && p.score() == 0));
        assertFalse(replay.questions().isEmpty());
        assertEquals(replay.questions(), sync("a", endA, 0).questions());
        assertEquals("", replay.result());
        time.addAndGet(2999);
        assertFalse(sync("a", endA, 0).paid());
        verify(wallet).charge(anyString(), anyList());
        time.incrementAndGet();
        assertFalse(sync("a", a, 600).paid());
        assertTrue(sync("a", endA, 0).paid());
        time.addAndGet(2500);
        sync("a", endA, 300);
        assertEquals(2, sync("b", replay, 300).round());
        var matches = org.mockito.ArgumentCaptor.forClass(String.class);
        verify(wallet, times(2)).charge(matches.capture(), eq(List.of("a", "b")));
        assertEquals(2, matches.getAllValues().stream().distinct().count());
        for (var match : matches.getAllValues()) verify(wallet).settle(eq(match), isNull());
    }

    @Test
    void spectatorCanLeaveAndAnotherPilotCanJoinWithoutStartingOrChargingEarly() {
        var a = join("a", "");
        var b = join("b", a.code());
        time.addAndGet(5500);
        assertTrue(sync("a", a, 300).players().getFirst().out());
        service.leave("a", a.code(), a.seat());
        assertThrows(IllegalArgumentException.class, () -> sync("a", a, 300));
        var end = sync("b", b, 300);
        assertEquals(1, end.players().size());
        assertEquals("DRAW", end.result());
        ready("b", end);
        var c = join("c", b.code());
        assertEquals(0, c.startsAt());
        assertEquals("", c.result());
        assertTrue(ready("c", c).startsAt() > 0);
        service.leave("c", c.code(), c.seat());
        time.addAndGet(3100);
        var waiting = sync("b", end, 0);
        assertEquals(0, waiting.startsAt());
        assertTrue(waiting.ready().isEmpty());
        assertEquals(0, join("d", b.code()).startsAt());
        verify(wallet).charge(anyString(), anyList());
    }

    @Test
    void threePrivatePlayersWaitForTheLastPilotThenAllMustOptIn() {
        var a = service.enter("a", new FlightService.Entry(4, 3, false, ""));
        var b = join("b", a.code());
        var c = join("c", a.code());
        time.addAndGet(5500);
        sync("a", a, 300);
        sync("b", b, 300);
        var last = service.sync("c", new FlightService.State(c.code(), c.seat(), 300, List.of(145, 210, 275), true));
        assertEquals("", last.result());
        assertEquals(2, last.players().stream().filter(FlightService.Pilot::out).count());
        assertTrue(ready("b", b).ready().isEmpty());
        time.addAndGet(2500);
        var result = sync("c", c, 600);
        assertEquals(135, result.credit());
        assertEquals(0, ready("a", sync("a", a, 300)).startsAt());
        assertEquals(0, ready("c", result).startsAt());
        var replay = ready("b", sync("b", b, 300));
        assertEquals(time.get() + 3000, replay.startsAt());
        assertEquals(4, replay.level());
        verify(wallet).charge(anyString(), eq(List.of("a", "b", "c")));
        verify(wallet).settle(anyString(), eq("c"));
    }

    @Test
    void sameTickLossRefundsBoth() {
        var a = join("a", "");
        var b = join("b", a.code());
        time.addAndGet(5500);
        sync("b", b, 300);
        assertEquals("DRAW", sync("a", a, 300).result());
        assertEquals(50, sync("b", b, 300).credit());
        verify(wallet).settle(anyString(), isNull());
    }

    @Test
    void noFeeUntilLaunchAndInsufficientFundsCancelTheGroup() {
        var a = join("a", "");
        var b = join("b", a.code());
        service.leave("b", b.code(), b.seat());
        time.addAndGet(4000);
        assertFalse(sync("a", a, 0).paid());
        verify(wallet, never()).charge(anyString(), anyList());
        join("c", a.code());
        sync("a", a, 0);
        doThrow(IllegalArgumentException.class).when(wallet).charge(anyString(), anyList());
        time.addAndGet(3000);
        assertEquals("CANCELLED", sync("a", a, 0).result());
        assertFalse(sync("a", a, 0).paid());
        verify(wallet).charge(anyString(), anyList());
    }

    @Test
    void lastPilotGetsThreePlayerPotOnForfeit() {
        var a = match("a", 1);
        var b = match("b", 1);
        var c = match("c", 1);
        time.addAndGet(3000);
        sync("a", a, 0);
        service.leave("b", b.code(), b.seat());
        assertEquals("", sync("a", a, 0).result());
        service.leave("c", c.code(), c.seat());
        assertEquals("", sync("a", a, 0).result());
        time.addAndGet(2500);
        assertEquals(135, sync("a", a, 300).credit());
        verify(wallet).settle(anyString(), eq("a"));
    }

    @Test
    void replayMatchesAcceleratingCourseAcrossFiftyGates() {
        var run = new FlightRun();
        var questions = List.of(1, 0, 2, 1).stream()
                .map(lane -> new FlightDeck.Question("test", List.of("天", "风", "云"), lane, "test")).toList();
        int end = 0;
        for (int gate = 0; gate < 50; gate++) {
            end += FlightRun.gateTicks(gate);
            double center = .25 + questions.get(gate % 4).correct() * .29;
            while (!run.out && run.tick < end) {
                List<Integer> taps = run.y >= center + .035 && run.speed >= 0 ? List.of(run.tick) : List.of();
                run.advance(Math.min(run.tick + 2, end), taps, questions);
            }
            assertFalse(run.out);
            assertEquals(gate + 1, run.score);
        }
        assertEquals(500, FlightRun.gateTicks(40));
        assertEquals(FlightRun.LIMIT, end);
    }

    @Test
    void staleSeatsCannotStartMatchesOrKeepThemAlive() {
        var a = match("a", 3);
        time.addAndGet(16000);
        assertEquals(1, match("b", 3).players().size());
        assertThrows(IllegalArgumentException.class, () -> sync("a", a, 0));
        var host = join("host", "");
        join("guest", host.code());
        time.addAndGet(3000);
        sync("host", host, 0);
        time.addAndGet(5100);
        var flying = service.sync("host", new FlightService.State(host.code(), host.seat(), 400,
                List.of(145, 210, 275, 340), true));
        assertEquals("", flying.result());
        assertEquals("WIN", sync("host", host, 600).result());
    }
}
