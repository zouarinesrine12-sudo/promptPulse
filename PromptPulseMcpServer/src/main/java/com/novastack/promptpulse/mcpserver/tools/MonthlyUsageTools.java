package com.novastack.promptpulse.mcpserver.tools;

import org.springframework.ai.mcp.annotation.McpTool;
import org.springframework.ai.mcp.annotation.McpToolParam;
import org.springframework.stereotype.Component;
import com.novastack.promptpulse.mcpserver.repository.EngineerRepository;
import com.novastack.promptpulse.mcpserver.repository.UsageLogRepository;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Component
public class MonthlyUsageTools {

    private final EngineerRepository engineerRepository;
    private final UsageLogRepository usageLogRepository;

    public MonthlyUsageTools(EngineerRepository engineerRepository,
                             UsageLogRepository usageLogRepository) {
        this.engineerRepository = engineerRepository;
        this.usageLogRepository = usageLogRepository;
    }

    @McpTool(name = "getMonthlyUsage",
             description = "Get the real monthly token usage, quota, remaining tokens "
                         + "and status for an engineer from the PromptPulse database")
    public String getMonthlyUsage(
            @McpToolParam(description = "Full name of the engineer: Nour Ben Salem, "
                                      + "Yassine Trabelsi or Meriem Jlassi",
                          required = true)
            String engineerName) {

        var engineer = engineerRepository.findByFullName(engineerName).orElse(null);
        if (engineer == null) {
            return "No engineer found with the name: " + engineerName;
        }

        LocalDateTime start = LocalDate.now().withDayOfMonth(1).atStartOfDay();
        long consumed = usageLogRepository.sumTokens(
                engineer.getId(), start, start.plusMonths(1));
        long limit = engineer.getMonthlyTokenLimit();
        long remaining = Math.max(0, limit - consumed);
        double percent = limit == 0 ? 0 : consumed * 100.0 / limit;

        String status = percent >= 100 ? "Quota reached"
                      : percent >= 80  ? "Near limit"
                      : "Normal";

        return String.format(
                "RESULT for %s | tokens_utilises=%d | limite_mensuelle=%d | "
              + "tokens_restants=%d | pourcentage=%.1f%% | statut=%s",
                engineer.getFullName(), consumed, limit, remaining, percent, status);
    }
}