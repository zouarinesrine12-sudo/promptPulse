package com.novastack.promptpulse.service;
import com.novastack.promptpulse.dto.EngineerResponse;
import com.novastack.promptpulse.repository.EngineerRepository;
import com.novastack.promptpulse.repository.UsageLogRepository;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.NoSuchElementException;
import com.novastack.promptpulse.dto.QuotaResponse;
import com.novastack.promptpulse.model.Engineer;
import java.util.List;

import org.springframework.stereotype.Service;

@Service
public class EngineerService {
   
    private final EngineerRepository engineerRepository;
   private final UsageLogRepository usageLogRepository;

    public EngineerService(EngineerRepository engineerRepository, UsageLogRepository usageLogRepository) {
        this.engineerRepository = engineerRepository;
       this.usageLogRepository = usageLogRepository;
    }
    public List<EngineerResponse>getAllEnineers(){
        return engineerRepository.findAll().stream().map(e->new EngineerResponse(e
.getId(),e.getFullName(),e.getTeam(),e.getMonthlyTokenLimit(),e.getActive()
        )
        ).toList();
    }
    public QuotaResponse getEngineerQuota(Long id) {
    Engineer engineer = engineerRepository.findById(id)
            .orElseThrow(() -> new NoSuchElementException(
                    "Ingénieur introuvable : " + id));

    LocalDateTime start = LocalDate.now().withDayOfMonth(1).atStartOfDay();
    LocalDateTime nextStart = start.plusMonths(1);

    long consumed = usageLogRepository.getTotalTokensUsedByEngineerWithinDateRange(id, start, nextStart);
    long limit = engineer.getMonthlyTokenLimit();
    long remaining = Math.max(0, limit - consumed);
    double percent = limit == 0 ? 0 : consumed * 100.0 / limit;

    String status;
    if (percent >= 100) {
        status = "Quota reached";
    } else if (percent >= 80) {
        status = "Near limit";
    } else {
        status = "Normal";
    }

    return new QuotaResponse(
            engineer.getId(),
            engineer.getFullName(),
            limit,
            consumed, remaining,
            Math.round(percent * 100.0) / 100.0,
            status);
}
}
