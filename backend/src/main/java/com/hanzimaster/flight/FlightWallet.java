package com.hanzimaster.flight;

import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.economy.CoinTransactionRepository;
import com.hanzimaster.economy.EconomyService;
import lombok.RequiredArgsConstructor;
import org.springframework.scheduling.annotation.EnableScheduling;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;

@Service
@RequiredArgsConstructor
@EnableScheduling
public class FlightWallet {
    static final int FEE = 50;
    private final EconomyService economy;
    private final UserRepository users;
    private final CoinTransactionRepository transactions;

    static int prize(int pilots) {
        return pilots * FEE * 90 / 100;
    }

    @Transactional(readOnly = true)
    public String pilotName(String email) {
        var user = economy.findUser(email);
        if (user.getCoins() < FEE) {
            throw new IllegalArgumentException("Bạn cần đủ 50 xu để cất cánh.");
        }
        String name = user.getDisplayName();
        return name == null || name.isBlank() || name.contains("@") ? "Phi công" : name.strip();
    }

    // Lock in the same order in every room. A failed debit rolls back the entire pot.
    @Transactional
    public void charge(String match, List<String> pilots) {
        if (pilots.size() < 2) return;
        for (String email : pilots.stream().sorted().toList()) {
            var user = economy.lockUser(email);
            if (user.getCoins() < FEE) throw new IllegalArgumentException("Phòng có người không đủ 50 xu.");
            economy.adjustCoins(user, -FEE, "FLIGHT_HOLD", match);
        }
    }

    @Transactional
    public void settle(String match, String winner) {
        // Marking the original debits final and crediting the winner share one commit.
        var holds = transactions.findByReasonAndNoteOrderByUserEmail("FLIGHT_HOLD", match);
        if (holds.isEmpty()) return;
        boolean awarded = false;
        for (var hold : holds) {
            // Lock before loading the balance, including when another game is spending coins.
            var user = users.findLockedById(hold.getUser().getId()).orElseThrow();
            hold.setReason("FLIGHT_ENTRY");
            if (winner == null) {
                economy.adjustCoins(user, FEE, "FLIGHT_REFUND", match);
            } else if (winner.equalsIgnoreCase(user.getEmail())) {
                economy.adjustCoins(user, prize(holds.size()), "FLIGHT_WIN", match);
                awarded = true;
            }
        }
        if (winner != null && !awarded) throw new IllegalArgumentException("Phi công không thuộc trận này.");
    }

    // Multiplayer ends within 50 gates (250 seconds). Recover orphaned pots after a restart.
    @Scheduled(fixedDelay = 60000)
    @Transactional
    public void recover() {
        for (String match : transactions.expiredFlightHolds(Instant.now().minusSeconds(600))) {
            settle(match, null);
        }
    }
}
