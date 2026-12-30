package com.hanzimaster.flight;

import com.hanzimaster.auth.User;
import com.hanzimaster.auth.UserRepository;
import com.hanzimaster.economy.CoinTransactionRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import static org.junit.jupiter.api.Assertions.*;

@SpringBootTest
@ActiveProfiles("test")
class FlightWalletTest {
    @Autowired FlightWallet wallet;
    @Autowired UserRepository users;
    @Autowired CoinTransactionRepository transactions;

    private String pilot(int coins) {
        User user = new User();
        user.setEmail(UUID.randomUUID() + "@example.com");
        user.setDisplayName("Pilot");
        user.setCoins(coins);
        return users.save(user).getEmail();
    }

    private int balance(String email) {
        return users.findByEmailIgnoreCase(email).orElseThrow().getCoins();
    }

    @Test
    void debitAllOrNoneAndPayOnlyOnce() {
        var a = pilot(50);
        var b = pilot(50);
        var c = pilot(49);
        String match = UUID.randomUUID().toString();
        assertThrows(IllegalArgumentException.class, () -> wallet.charge(match, List.of(a, b, c)));
        assertEquals(50, balance(a));
        assertEquals(50, balance(b));
        assertEquals(49, balance(c));
        wallet.charge(match, List.of(a, b));
        assertEquals(0, balance(a));
        wallet.settle(match, a);
        wallet.settle(match, b);
        wallet.settle(match, null);
        assertEquals(90, balance(a));
        assertEquals(0, balance(b));
    }

    @Test
    void threePlayerPrizeSoloFeeAndInterruptedMatch() {
        var a = pilot(100);
        var b = pilot(100);
        var c = pilot(100);
        wallet.charge("solo", List.of(a));
        assertEquals(100, balance(a));
        assertEquals("Pilot", wallet.pilotName(a));
        assertThrows(IllegalArgumentException.class, () -> wallet.pilotName(pilot(0)));
        String match = UUID.randomUUID().toString();
        wallet.charge(match, List.of(a, b, c));
        wallet.settle(match, c);
        assertEquals(185, balance(c));
        String lost = UUID.randomUUID().toString();
        wallet.charge(lost, List.of(a, b, c));
        for (String email : List.of(a, b, c)) {
            var user = users.findByEmailIgnoreCase(email).orElseThrow();
            var tx = transactions.findTop12ByUserIdOrderByCreatedAtDesc(user.getId()).stream()
                    .filter(t -> lost.equals(t.getNote())).findFirst().orElseThrow();
            tx.setCreatedAt(Instant.now().minusSeconds(700));
            transactions.save(tx);
        }
        wallet.recover();
        wallet.recover();
        assertEquals(50, balance(a));
        assertEquals(50, balance(b));
        assertEquals(185, balance(c));
    }
}
