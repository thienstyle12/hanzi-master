package com.hanzimaster.srs;

import com.hanzimaster.curriculum.HanziCharacterRepository;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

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

    // Leave old FSRS rows intact. A character can be a standalone word in a later lesson.
    @Query("""
            select c from UserSrsCard c where c.user.id = ?1 and c.direction = RECOGNIZE
            and (c.targetType <> HANZI or not exists (
                select h.charValue from HanziCharacter h where h.charValue = c.targetId
                and h.firstLesson.course.code in """ + " " + HanziCharacterRepository.PREP_CODES + """
                and not exists (select v.id from Vocabulary v where v.inCurriculum = true
                                and v.simplified = h.charValue)
            ))
            """)
    List<UserSrsCard> findStudyCards(Long userId);

    long countByUserIdAndNextReviewAtLessThanEqual(Long userId, Instant now);

    long countByUserIdAndDirectionAndNextReviewAtLessThanEqual(Long userId, SrsDirection direction, Instant now);
}
