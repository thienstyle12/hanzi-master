package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.Instant;
import java.util.List;

public interface CoinTransactionRepository extends JpaRepository<CoinTransaction, Long> {
    @org.springframework.data.jpa.repository.Lock(jakarta.persistence.LockModeType.PESSIMISTIC_WRITE)
    List<CoinTransaction> findByReasonAndNoteOrderByUserEmail(String reason, String note);

    @Query("select distinct t.note from CoinTransaction t where t.reason = 'FLIGHT_HOLD' and t.createdAt < :before")
    List<String> expiredFlightHolds(@Param("before") Instant before);

    List<CoinTransaction> findTop12ByUserIdOrderByCreatedAtDesc(Long userId);

    @Query("SELECT COALESCE(SUM(t.delta), 0) FROM CoinTransaction t WHERE t.user.id = :userId AND t.reason = :reason AND t.createdAt >= :since")
    int sumDeltaByUserIdAndReasonSince(@Param("userId") Long userId, @Param("reason") String reason, @Param("since") Instant since);
}
