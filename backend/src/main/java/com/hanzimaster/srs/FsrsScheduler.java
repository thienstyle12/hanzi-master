package com.hanzimaster.srs;

import org.springframework.stereotype.Component;

import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.LinkedHashMap;
import java.util.Locale;
import java.util.Map;

@Component
public class FsrsScheduler {

    private static final double[] W = {
            0.4072, 1.1829, 3.1262, 15.4722,
            7.2102, 0.5316, 1.0651, 0.0234,
            1.6160, 0.1544, 1.0824, 1.9813,
            0.0953, 0.2975, 2.2042, 0.2407,
            2.9466
    };
    private static final double DESIRED_RETENTION = 0.9;
    private static final int MAX_INTERVAL_DAYS = 3650;
    private static final double AUTO_HARD_DIFFICULTY_FLOOR = 7.8;
    private static final double AUTO_HARD_INTERVAL_FACTOR = 0.6;
    private static final int AUTO_HARD_MAX_DAYS = 180;

    public record ScheduleOutcome(
            double stability,
            double difficulty,
            int reps,
            int lapses,
            SrsState state,
            Instant nextReviewAt,
            String intervalLabel
    ) {
    }

    public ScheduleOutcome schedule(UserSrsCard card, SrsRating rating, Instant now) {
        return schedule(card, rating, now, false);
    }

    public ScheduleOutcome schedule(UserSrsCard card, SrsRating rating, Instant now, boolean autoHard) {
        if (autoHard) {
            return scheduleAutoHard(card, rating, now);
        }
        if (card.getState() == SrsState.NEW) {
            return scheduleNew(card, rating, now);
        }

        double s = Math.max(0.1, card.getStability());
        double elapsedDays = card.getLastReviewAt() == null
                ? 0.0
                : Math.max(0.0, Duration.between(card.getLastReviewAt(), now).toSeconds() / 86400.0);
        double retrievability = Math.pow(1.0 + (19.0 / 81.0) * elapsedDays / s, -0.5);

        double nextD = card.getDifficulty() - W[6] * (rating.getCode() - 3);
        double difficulty = clamp(W[7] * initDifficulty(SrsRating.GOOD) + (1.0 - W[7]) * nextD, 1.0, 10.0);

        if (rating == SrsRating.AGAIN) {
            double forgettingS = Math.max(
                    0.1,
                    W[11] * Math.pow(difficulty, -W[12]) * (Math.pow(s + 1.0, W[13]) - 1.0) * Math.exp(W[14] * (1.0 - retrievability))
            );
            return new ScheduleOutcome(
                    forgettingS,
                    difficulty,
                    card.getReps() + 1,
                    card.getLapses() + 1,
                    SrsState.RELEARNING,
                    now.plusSeconds(600),
                    "10 phút"
            );
        }

        double hardPenalty = (rating == SrsRating.HARD) ? W[15] : 1.0;
        double easyBonus = (rating == SrsRating.EASY) ? W[16] : 1.0;
        double recallS = Math.max(
                0.1,
                s * (1.0 + Math.exp(W[8])
                        * (11.0 - difficulty)
                        * Math.pow(s, -W[9])
                        * (Math.exp(W[10] * (1.0 - retrievability)) - 1.0)
                        * hardPenalty
                        * easyBonus)
        );
        int days = clampInt(Math.round(recallS * 9.0 * (1.0 / DESIRED_RETENTION - 1.0)), 1, MAX_INTERVAL_DAYS);
        return new ScheduleOutcome(
                recallS,
                difficulty,
                card.getReps() + 1,
                card.getLapses(),
                SrsState.REVIEW,
                now.plus(days, ChronoUnit.DAYS),
                formatDays(days)
        );
    }

    public Map<String, String> previewIntervals(UserSrsCard card, Instant now) {
        return previewIntervals(card, now, false);
    }

    public Map<String, String> previewIntervals(UserSrsCard card, Instant now, boolean autoHard) {
        Map<String, String> previews = new LinkedHashMap<>();
        for (SrsRating rating : SrsRating.values()) {
            previews.put(rating.name(), schedule(card, rating, now, autoHard).intervalLabel());
        }
        return previews;
    }

    private ScheduleOutcome scheduleAutoHard(UserSrsCard card, SrsRating rating, Instant now) {
        if (rating == SrsRating.AGAIN) {
            if (card.getState() == SrsState.NEW) {
                return new ScheduleOutcome(
                        W[0],
                        Math.max(AUTO_HARD_DIFFICULTY_FLOOR, initDifficulty(SrsRating.AGAIN)),
                        card.getReps() + 1,
                        card.getLapses() + 1,
                        SrsState.LEARNING,
                        now.plusSeconds(300),
                        "5 phút"
                );
            }
            double s = Math.max(0.1, card.getStability());
            double elapsedDays = card.getLastReviewAt() == null
                    ? 0.0
                    : Math.max(0.0, Duration.between(card.getLastReviewAt(), now).toSeconds() / 86400.0);
            double r = Math.pow(1.0 + (19.0 / 81.0) * elapsedDays / s, -0.5);
            double d = Math.max(AUTO_HARD_DIFFICULTY_FLOOR, card.getDifficulty());
            double forgettingS = Math.max(
                    0.1,
                    W[11] * Math.pow(d, -W[12]) * (Math.pow(s + 1.0, W[13]) - 1.0) * Math.exp(W[14] * (1.0 - r))
            );
            return new ScheduleOutcome(
                    forgettingS,
                    d,
                    card.getReps() + 1,
                    card.getLapses() + 1,
                    SrsState.RELEARNING,
                    now.plusSeconds(600),
                    "10 phút"
            );
        }

        // Reinforced recall for high-stroke cards: ignores subjective EASY/HARD choice
        int priorReps = card.getReps();
        double difficulty = card.getState() == SrsState.NEW
                ? 8.0
                : clamp(card.getDifficulty() - 0.1, AUTO_HARD_DIFFICULTY_FLOOR, 10.0);

        if (priorReps == 0) {
            return new ScheduleOutcome(
                    0.6,
                    difficulty,
                    1,
                    card.getLapses(),
                    SrsState.LEARNING,
                    now.plusSeconds(600),
                    "10 phút"
            );
        }
        if (priorReps == 1) {
            return new ScheduleOutcome(
                    1.2,
                    difficulty,
                    2,
                    card.getLapses(),
                    SrsState.REVIEW,
                    now.plus(1, ChronoUnit.DAYS),
                    formatDays(1)
            );
        }
        if (priorReps == 2) {
            return new ScheduleOutcome(
                    2.2,
                    difficulty,
                    3,
                    card.getLapses(),
                    SrsState.REVIEW,
                    now.plus(2, ChronoUnit.DAYS),
                    formatDays(2)
            );
        }

        double s = Math.max(0.6, card.getStability());
        double elapsedDays = card.getLastReviewAt() == null
                ? 1.0
                : Math.max(0.0, Duration.between(card.getLastReviewAt(), now).toSeconds() / 86400.0);
        double retrievability = Math.pow(1.0 + (19.0 / 81.0) * elapsedDays / s, -0.5);
        double recallS = Math.max(
                1.0,
                s * (1.0 + Math.exp(W[8])
                        * (11.0 - difficulty)
                        * Math.pow(s, -W[9])
                        * (Math.exp(W[10] * (1.0 - retrievability)) - 1.0))
        );
        int days = clampInt(Math.round(recallS * AUTO_HARD_INTERVAL_FACTOR), 1, AUTO_HARD_MAX_DAYS);
        return new ScheduleOutcome(
                recallS,
                difficulty,
                priorReps + 1,
                card.getLapses(),
                SrsState.REVIEW,
                now.plus(days, ChronoUnit.DAYS),
                formatDays(days)
        );
    }

    private ScheduleOutcome scheduleNew(UserSrsCard card, SrsRating rating, Instant now) {
        double stability = W[rating.getCode() - 1];
        double difficulty = initDifficulty(rating);
        int reps = card.getReps() + 1;

        return switch (rating) {
            case AGAIN -> new ScheduleOutcome(
                    stability,
                    difficulty,
                    reps,
                    card.getLapses() + 1,
                    SrsState.LEARNING,
                    now.plusSeconds(300),
                    "5 phút"
            );
            case HARD -> new ScheduleOutcome(
                    stability,
                    difficulty,
                    reps,
                    card.getLapses(),
                    SrsState.LEARNING,
                    now.plusSeconds(600),
                    "10 phút"
            );
            case GOOD -> {
                int days = clampInt(Math.round(stability), 1, MAX_INTERVAL_DAYS);
                yield new ScheduleOutcome(
                        stability,
                        difficulty,
                        reps,
                        card.getLapses(),
                        SrsState.REVIEW,
                        now.plus(days, ChronoUnit.DAYS),
                        formatDays(days)
                );
            }
            case EASY -> {
                int days = clampInt(Math.round(stability), 1, MAX_INTERVAL_DAYS);
                yield new ScheduleOutcome(
                        stability,
                        difficulty,
                        reps,
                        card.getLapses(),
                        SrsState.REVIEW,
                        now.plus(days, ChronoUnit.DAYS),
                        formatDays(days)
                );
            }
        };
    }

    private static double initDifficulty(SrsRating rating) {
        return clamp(W[4] - (rating.getCode() - 3) * W[5], 1.0, 10.0);
    }

    private static double clamp(double value, double min, double max) {
        if (Double.isNaN(value) || Double.isInfinite(value)) {
            return min;
        }
        return Math.max(min, Math.min(max, value));
    }

    private static int clampInt(long value, int min, int max) {
        return (int) Math.max(min, Math.min(max, value));
    }

    static String formatDays(int days) {
        if (days < 7) {
            return days + " ngày";
        }
        if (days < 30) {
            return Math.max(1, Math.round(days / 7.0f)) + " tuần";
        }
        if (days < 365) {
            return Math.max(1, Math.round(days / 30.0f)) + " tháng";
        }
        return String.format(Locale.ROOT, "%.1f năm", days / 365.0);
    }
}
