package com.hanzimaster.economy;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface CoinTransactionRepository extends JpaRepository<CoinTransaction, Long> {
    List<CoinTransaction> findTop12ByUserIdOrderByCreatedAtDesc(Long userId);
}
