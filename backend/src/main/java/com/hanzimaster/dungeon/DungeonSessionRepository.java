package com.hanzimaster.dungeon;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import java.util.List;
import java.util.Optional;

public interface DungeonSessionRepository extends JpaRepository<DungeonSession, Long> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<DungeonSession> findLockedById(Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<DungeonSession> findByRoomCodeIgnoreCase(String roomCode);

    @Query("""
            SELECT s FROM DungeonSession s
            WHERE s.hostUser.id = :userId OR s.guestUser.id = :userId
            ORDER BY s.updatedAt DESC
            """)
    List<DungeonSession> findForUser(@Param("userId") Long userId);

    @Query("""
            SELECT s FROM DungeonSession s
            WHERE s.status = 'WAITING'
              AND s.mode = 'COOP'
              AND :userId NOT MEMBER OF s.hiddenInviteUsers
              AND (s.guestUser.id = :userId OR s.hostUser.id IN :friendIds)
            ORDER BY s.createdAt DESC
            """)
    List<DungeonSession> findWaitingCoopRoomsForUser(
            @Param("userId") Long userId,
            @Param("friendIds") List<Long> friendIds
    );
}
