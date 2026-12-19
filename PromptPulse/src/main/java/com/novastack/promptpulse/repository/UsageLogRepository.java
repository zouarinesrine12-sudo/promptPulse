package com.novastack.promptpulse.repository;
import org.springframework.data.jpa.repository.JpaRepository;
import com.novastack.promptpulse.model.UsageLog;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import java.time.LocalDateTime;

public interface UsageLogRepository extends JpaRepository<UsageLog,Long>{
    @Query("select coalesce(sum(u.inputTokens + u.outputTokens), 0) from UsageLog u where u.engineer.id = :engineerId and u.usedAt >= :startDate and u.usedAt <= :endDate")
 public Integer getTotalTokensUsedByEngineerWithinDateRange(@Param("engineerId") Long engineerId, @Param("startDate") LocalDateTime startDate, @Param("endDate") LocalDateTime endDate);
}
