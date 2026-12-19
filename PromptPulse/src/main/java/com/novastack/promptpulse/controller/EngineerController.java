package com.novastack.promptpulse.controller;
import com.novastack.promptpulse.service.EngineerService;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import com.novastack.promptpulse.dto.QuotaResponse;
import com.novastack.promptpulse.dto.EngineerResponse;

import java.util.List;
@RestController
public class EngineerController {
    private final EngineerService engineerService;

    public EngineerController(EngineerService engineerService) {
        this.engineerService = engineerService;
    }
    @GetMapping("/api/engineers")
    public List<EngineerResponse>getAllEngineers(){
        return engineerService.getAllEnineers();
    }
    @GetMapping("/api/engineers/{id}/quota")
public QuotaResponse getQuota(@PathVariable("id") Long id) {
    return engineerService.getEngineerQuota(id);
}
}
