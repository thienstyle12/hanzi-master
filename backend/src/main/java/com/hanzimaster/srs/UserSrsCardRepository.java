package com.hanzimaster.srs;

import org.springframework.data.jpa.repository.JpaRepository;

import java.time.Instant;
import java.util.List;
import java.util.Optional;

public interface UserSrsCardRepository extends JpaRepository<UserSrsCard, Long> {
    Optional<UserSrsCard> findByUserIdAndTargetTypeAndTargetIdAndDirection(
            Long userId,
            SrsTargetType targetType,
            String targetId,
            SrsDirection direction
    );

    List<UserSrsCard> findByUserIdAndNextReviewAtLessThanEqualOrderByNextReviewAtAsc(Long userId, Instant now);

    List<UserSrsCard> findByUserId(Long userId);

    long countByUserIdAndNextReviewAtLessThanEqual(Long userId, Instant now);

    long countByUserIdAndDirectionAndNextReviewAtLessThanEqual(Long userId, SrsDirection direction, Instant now);
}
