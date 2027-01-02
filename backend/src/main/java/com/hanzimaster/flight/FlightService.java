package com.hanzimaster.flight;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import java.security.SecureRandom;
import java.util.*;
import java.util.function.LongSupplier;

@Service
public class FlightService {
    private static final long TIMEOUT_MS = 15_000;
    private static final long COUNTDOWN_MS = 3_000;
    private static final String ALPHABET = "23456789ABCDEFGHJKLMNPQRSTUVWXYZ";
    private final SecureRandom random = new SecureRandom();
    private final Map<String, Room> rooms = new LinkedHashMap<>();
    private final FlightDeck deck;
    private final FlightWallet wallet;
    private final LongSupplier clock;

    @Autowired
    public FlightService(FlightDeck deck, FlightWallet wallet) {
        this(deck, wallet, System::currentTimeMillis);
    }

    FlightService(FlightDeck deck, FlightWallet wallet, LongSupplier clock) {
        this.wallet = wallet;
        this.deck = deck;
        this.clock = clock;
    }

    public record Entry(int level, int capacity, boolean matchmaking, String code) {}
    public record State(String code, UUID seat, int tick, List<Integer> taps, boolean needDeck,
                        int round, boolean ready) {
        public State(String code, UUID seat, int tick, List<Integer> taps, boolean needDeck) {
            this(code, seat, tick, taps, needDeck, 0, false);
        }
    }
    public record Pilot(int number, String name, double y, int score, boolean out, boolean self, int tick, double speed) {}
    public record Snapshot(String code, UUID seat, int level, int capacity, boolean matchmaking,
                           long now, long startsAt, boolean paid, String result, int credit,
                           List<Pilot> players, List<FlightDeck.Question> questions, int round, List<Integer> ready) {}

    private static class Player {
        final UUID seat = UUID.randomUUID();
        final String name;
        long seen;
        FlightRun run = new FlightRun();
        boolean left;
        boolean ready;
        String lastResult = "";
        boolean quit;

        Player(long now, String name) { seen = now; this.name = name; }
    }

    private static class Room {
        final String code;
        final int level;
        final int capacity;
        final boolean matchmaking;
        List<FlightDeck.Question> questions;
        final Map<String, Player> players = new LinkedHashMap<>();
        String match = "Phi công Holyy · " + UUID.randomUUID();
        int round;
        long startsAt;
        boolean paid;
        boolean settled;
        boolean cancelled;
        String winner;

        Room(String code, Entry entry, List<FlightDeck.Question> questions) {
            this.code = code;
            level = entry.level;
            capacity = entry.capacity;
            matchmaking = entry.matchmaking;
            this.questions = questions;
        }

        boolean started(long now) {
            return startsAt != 0 && now >= startsAt;
        }

        // Keep private seats, scores and the invite code, but never reuse a paid match.
        void returnToLobby(long now) {
            players.values().removeIf(p -> p.left || now - p.seen > TIMEOUT_MS);
            players.forEach((user, p) -> {
                p.lastResult = resultFor(user);
                p.ready = false;
            });
            round++;
            startsAt = 0;
            paid = settled = cancelled = false;
            winner = null;
        }

        void prepareReplay(List<FlightDeck.Question> deck, long now) {
            questions = deck;
            match = "Phi công Holyy · " + UUID.randomUUID();
            players.values().forEach(p -> {
                p.run = new FlightRun();
                p.quit = p.ready = false;
                p.lastResult = "";
            });
            startsAt = now + COUNTDOWN_MS;
        }

        void stopCountdown() {
            if (startsAt != 0 && round > 0) {
                round++;
                players.values().forEach(p -> p.ready = false);
            }
            startsAt = 0;
        }

        boolean expired(long now) {
            if (!started(now)) {
                if (players.values().removeIf(p -> now - p.seen > TIMEOUT_MS)) stopCountdown();
                return players.isEmpty();
            }
            return players.values().stream().allMatch(p -> now - p.seen > TIMEOUT_MS);
        }

        void remove(String user, long now) {
            if (started(now) && paid) {
                // Keep indices and final scores stable for the remaining pilots.
                Player p = players.get(user);
                p.left = true;
                if (!p.run.out) p.quit = true;
            } else {
                players.remove(user);
                stopCountdown();
            }
        }

        String resultFor(String user) {
            return cancelled ? "CANCELLED" : !settled ? "" :
                    winner == null ? "DRAW" : winner.equals(user) ? "WIN" : "LOSE";
        }

        Snapshot snapshot(String user, long now, boolean needDeck) {
            var pilots = new ArrayList<Pilot>();
            var ready = new ArrayList<Integer>();
            Player self = players.get(user);
            for (Player p : players.values()) {
                pilots.add(new Pilot(pilots.size() + 1, p.name, p.run.y, p.run.score, p.run.out || p.quit,
                        p == self, p.run.tick, p.run.speed));
                if (p.ready) ready.add(pilots.size());
            }
            String result = startsAt == 0 ? self.lastResult : resultFor(user);
            int credit = "WIN".equals(result) ? FlightWallet.prize(capacity) : "DRAW".equals(result) ? FlightWallet.FEE : 0;
            return new Snapshot(code, self.seat, level, capacity, matchmaking, now, startsAt, paid, result, credit, pilots,
                    startsAt != 0 && needDeck ? questions : List.of(), round, ready);
        }
    }

    private String newCode() {
        String code;
        do {
            StringBuilder builder = new StringBuilder();
            for (int i = 0; i < 6; i++) builder.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
            code = builder.toString();
        } while (rooms.containsKey(code));
        return code;
    }

    public Snapshot enter(String user, Entry entry) {
        String code = entry.code == null ? "" : entry.code.strip().toUpperCase(Locale.ROOT);
        if (code.isEmpty() && (entry.capacity < 1 || entry.capacity > 3
                || (entry.matchmaking && entry.capacity != 3))) {
            throw new IllegalArgumentException("Số phi công không hợp lệ.");
        }
        boolean solo = code.isEmpty() && entry.capacity == 1;
        String name = solo ? "Bạn" : wallet.pilotName(user);
        // Load course material outside the lock used for heartbeats.
        var questions = code.isEmpty() ? deck.draw(entry.level) : List.<FlightDeck.Question>of();
        synchronized (this) {
            long now = clock.getAsLong();
            cleanup();
            Room room = null;
            if (!code.isEmpty()) {
                room = rooms.get(code);
                if (room == null || room.matchmaking) throw new IllegalArgumentException("Không tìm thấy phòng này.");
                if (room.startsAt != 0) throw new IllegalArgumentException("Phòng đã đủ người.");
                if (room.players.containsKey(user)) throw new IllegalArgumentException("Bạn đã ở trong phòng này.");
            } else if (entry.matchmaking) {
                room = rooms.values().stream().filter(r -> r.matchmaking && r.level == entry.level
                        && r.startsAt == 0 && !r.players.containsKey(user)).findFirst().orElse(null);
            }
            for (Room old : rooms.values()) {
                if (old.players.containsKey(user)) {
                    old.remove(user, now);
                    decide(old, now);
                }
            }
            rooms.values().removeIf(r -> r.players.isEmpty());
            if (room == null) {
                room = new Room(newCode(), entry, questions);
                if (!solo) rooms.put(room.code, room);
            }
            room.players.put(user, new Player(now, name));
            if (room.round == 0 && room.players.size() == room.capacity) room.startsAt = now + COUNTDOWN_MS;
            return room.snapshot(user, now, true);
        }
    }

    public synchronized Snapshot sync(String user, State state) {
        long now = clock.getAsLong();
        Room room = rooms.get(state.code);
        Player player = room == null ? null : room.players.get(user);
        if (player == null || player.left || !player.seat.equals(state.seat) || now - player.seen > TIMEOUT_MS) {
            throw new IllegalArgumentException("Bạn đã rời phòng hoặc mất kết nối.");
        }
        player.seen = now;
        // Reject old taps and ready signals even if a delayed request uses a valid seat.
        if (state.round != room.round) return room.snapshot(user, now, true);
        if (room.startsAt == 0 && room.round > 0 && state.ready) {
            player.ready = true;
            if (room.players.size() == room.capacity && room.players.values().stream()
                    .allMatch(p -> p.ready && now - p.seen <= TIMEOUT_MS)) {
                room.prepareReplay(deck.draw(room.level), now);
            }
            return room.snapshot(user, now, true);
        }
        if (room.started(now) && !room.cancelled && !room.settled) {
            if (!room.paid) {
                if (now - room.startsAt > 5000 || room.players.values().stream().anyMatch(p -> p.seen < room.startsAt - COUNTDOWN_MS)) {
                    room.cancelled = true;
                } else {
                    try {
                        wallet.charge(room.match, List.copyOf(room.players.keySet()));
                        room.paid = true;
                    } catch (IllegalArgumentException insufficient) {
                        room.cancelled = true;
                    }
                }
            }
            if (room.cancelled && !room.matchmaking) room.returnToLobby(now);
            if (room.paid && room.capacity > 1) {
                long elapsed = (now - room.startsAt) * FlightRun.HZ / 1000;
                if (state.taps == null || state.taps.size() > 600 || state.taps.stream().anyMatch(Objects::isNull)
                        || state.tick > elapsed + FlightRun.HZ) {
                    throw new IllegalArgumentException("Dữ liệu chuyến bay không hợp lệ.");
                }
                if (!player.quit) player.run.advance(state.tick, state.taps, room.questions);
                decide(room, now);
            }
        }
        return room.snapshot(user, now, state.needDeck);
    }

    public synchronized long watch(String user, String code, UUID seat) {
        var room = rooms.get(code);
        var player = room == null ? null : room.players.get(user);
        if (player == null || player.left || !player.seat.equals(seat) || room.capacity < 2 || room.startsAt == 0
                || room.cancelled || room.settled || clock.getAsLong() - player.seen > TIMEOUT_MS) {
            throw new IllegalArgumentException("Bạn không ở trong chuyến bay này.");
        }
        return room.startsAt;
    }

    public synchronized void leave(String user, String code, UUID seat) {
        Room room = rooms.get(code);
        Player player = room == null ? null : room.players.get(user);
        if (player != null && player.seat.equals(seat)) {
            room.remove(user, clock.getAsLong());
            decide(room, clock.getAsLong());
            if (room.players.isEmpty() || room.capacity == 1) rooms.remove(code);
        }
    }

    @org.springframework.scheduling.annotation.Scheduled(fixedDelay = 5000)
    public synchronized void cleanup() {
        long now = clock.getAsLong();
        rooms.values().removeIf(room -> {
            decide(room, now);
            return room.expired(now);
        });
    }

    // Wait for peers to simulate past the same instant before awarding the pot.
    // A disconnect forfeits; an exact tie returns each pilot's stake.
    private void decide(Room room, long now) {
        if (!room.paid || room.capacity == 1 || room.settled) return;
        long elapsed = (now - room.startsAt) * FlightRun.HZ / 1000;
        for (Player p : room.players.values()) {
            if (!p.run.out && p.run.tick < FlightRun.LIMIT && elapsed - p.run.tick > FlightRun.HZ * 5) {
                p.quit = true;
            }
        }
        var pilots = room.players.entrySet().stream().filter(e -> !e.getValue().quit).toList();
        // Let the last pilot finish the course while eliminated players spectate.
        if (pilots.stream().anyMatch(e -> !e.getValue().run.out && e.getValue().run.tick < FlightRun.LIMIT)) return;
        int longest = pilots.stream().mapToInt(e -> e.getValue().run.tick).max().orElse(-1);
        var leaders = pilots.stream().filter(e -> e.getValue().run.tick == longest).toList();
        String winner = leaders.size() == 1 ? leaders.getFirst().getKey() : null;
        wallet.settle(room.match, winner);
        room.winner = winner;
        room.settled = true;
        if (!room.matchmaking) room.returnToLobby(now);
    }
}
