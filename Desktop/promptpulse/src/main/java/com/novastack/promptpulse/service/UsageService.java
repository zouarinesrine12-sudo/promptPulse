package com.novastack.promptpulse.service;

import java.time.LocalDateTime;

import org.springframework.stereotype.Service;

import com.novastack.promptpulse.model.Engineer;
import com.novastack.promptpulse.model.LlmModel;
import com.novastack.promptpulse.model.UsageLog;
import com.novastack.promptpulse.repository.EngineerRepository;
import com.novastack.promptpulse.repository.LlmModelRepository;
import com.novastack.promptpulse.repository.UsageLogRepository;
import com.novastack.promptpulse.dto.UsageResponse;
import java.util.List;
import jakarta.transaction.Transactional;

@Service
public class UsageService {
    private final EngineerRepository engineerRepository;
    private final LlmModelRepository llmModelRepository;
    private final UsageLogRepository usageLogRepository;

    public UsageService(EngineerRepository engineerRepository, LlmModelRepository llmModelRepository, UsageLogRepository usageLogRepository) {
        this.engineerRepository = engineerRepository;
        this.llmModelRepository = llmModelRepository;
        this.usageLogRepository = usageLogRepository;
    }
    @Transactional
    public UsageLog recordUsage(Long engineerId , Long modelId , Integer inputTokens,Integer outputTokens,String purpose){
        if (engineerId == null || modelId == null || purpose == null || purpose.isBlank()) {
            throw new IllegalArgumentException("Engineer ID, Model ID, and Purpose must not be null or empty.");
        }

        if (inputTokens == null || outputTokens == null
                || inputTokens < 0 || outputTokens < 0) {
            throw new IllegalArgumentException(
                "Les tokens doivent être positifs ou nuls.");
        }

        Engineer engineer = engineerRepository.findById(engineerId)
            .orElseThrow(() -> new IllegalArgumentException("Engineer not found with ID: " + engineerId));
        LlmModel llmModel = llmModelRepository.findById(modelId)
            .orElseThrow(() -> new IllegalArgumentException("LlmModel not found with ID: " + modelId));

        if (!Boolean.TRUE.equals(engineer.getActive())) {
            throw new IllegalArgumentException("L'ingénieur est inactif.");
        }
        if (!Boolean.TRUE.equals(llmModel.getActive())) {
            throw new IllegalArgumentException("Le modèle est inactif.");
        }

        UsageLog log = new UsageLog();
        log.setEngineer(engineer);
        log.setLlmModel(llmModel);
        log.setInputTokens(inputTokens);
        log.setOutputTokens(outputTokens);
        log.setPurpose(purpose);
        log.setUsedAt(LocalDateTime.now());
        return usageLogRepository.save(log);


    }
public List<UsageResponse> getAllUsages() {
    return usageLogRepository.findAll().stream()
            .map(this::toResponse)
            .toList();
}

public UsageResponse toResponse(UsageLog log) {
    return new UsageResponse(
            log.getId(),
            log.getEngineer().getFullName(),
            log.getLlmModel().getModelName(),
            log.getInputTokens(),
            log.getOutputTokens(),
            log.getPurpose(),
            log.getUsedAt());
}
}