package com.novastack.promptpulse.mcpserver.repository;

import java.time.LocalDateTime;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import com.novastack.promptpulse.mcpserver.model.UsageLog;

public interface UsageLogRepository extends JpaRepository<UsageLog, Long> {

    @Query("""
        SELECT COALESCE(SUM(u.inputTokens + u.outputTokens), 0)
        FROM UsageLog u
        WHERE u.engineerId = :engineerId
          AND u.usedAt >= :start
          AND u.usedAt < :nextStart
        """)
    Long sumTokens(@Param("engineerId") Long engineerId,
                   @Param("start") LocalDateTime start,
                   @Param("nextStart") LocalDateTime nextStart);
}