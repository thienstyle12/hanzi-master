package com.hanzimaster.flight;

import java.util.List;

// Same 120 Hz simulation as physics.ts. Clients only send the ticks of their taps.
final class FlightRun {
    static final int HZ = 120;
    static final int LIMIT = java.util.stream.IntStream.range(0, 50).map(FlightRun::gateTicks).sum();
    private int gate;
    private int gateStart;
    private int duration = gateTicks(0);

    static int gateTicks(int gate) {
        return (int) Math.round(5 * HZ * 200.0 / (200 + Math.min(gate, 40)));
    }
    int tick;
    int score;
    boolean out;
    double y = .5;
    double speed;
    private boolean flying;

    void advance(int target, List<Integer> taps, List<FlightDeck.Question> questions) {
        int i = 0;
        while (!out && tick < Math.min(target, LIMIT)) {
            while (i < taps.size() && taps.get(i) < tick) i++;
            if (i < taps.size() && taps.get(i) == tick) {
                flying = true;
                speed = -.5;
            }
            tick++;
            if (!flying && tick < 150) continue;
            flying = true;
            double dt = 1.0 / HZ;
            y += speed * dt + .825 * dt * dt;
            speed = Math.min(.85, speed + 1.65 * dt);
            if (y < .035 || y > .965) {
                out = true;
                break;
            }
            if (tick >= gateStart + duration) {
                gateStart += duration;
                duration = gateTicks(++gate);
            }
            double phase = (tick - gateStart) * 5.0 / duration;
            double offset = 1.14 - (phase - 1.15) * .27 - .22;
            if (Math.abs(offset) <= .105) {
                int lane = questions.get(gate % questions.size()).correct();
                out = Math.abs(y - (.25 + .29 * lane)) > .087;
            } else if (offset < -.105) {
                score = gate + 1;
            }
        }
    }
}
