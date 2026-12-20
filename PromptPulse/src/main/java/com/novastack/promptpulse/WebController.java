
package com.novastack.promptpulse;

import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;

import com.novastack.promptpulse.repository.EngineerRepository;
import com.novastack.promptpulse.repository.LlmModelRepository;
import com.novastack.promptpulse.repository.UsageLogRepository;

@Controller
public class WebController {

    private final EngineerRepository engineerRepository;
    private final LlmModelRepository modelRepository;
    private final UsageLogRepository usageLogRepository;

    public WebController(
            EngineerRepository engineerRepository,
            LlmModelRepository modelRepository,
            UsageLogRepository usageLogRepository) {
        this.engineerRepository = engineerRepository;
        this.modelRepository = modelRepository;
        this.usageLogRepository = usageLogRepository;
    }

    @GetMapping("/dashboard")
    public String dashboard(Model model) {
        model.addAttribute("engineers", engineerRepository.findAll());
        model.addAttribute("models", modelRepository.findAll());
        model.addAttribute("usages", usageLogRepository.findAll());
        model.addAttribute("engineerCount", engineerRepository.count());
        model.addAttribute("modelCount", modelRepository.count());
        model.addAttribute("usageCount", usageLogRepository.count());
        return "dashboard";
    }

    @GetMapping("/engineers")
    public String engineers(Model model) {
        model.addAttribute("engineers", engineerRepository.findAll());
        return "engineers";
    }

    @GetMapping("/models")
    public String models(Model model) {
        model.addAttribute("models", modelRepository.findAll());
        return "models";
    }

    @GetMapping("/usages")
    public String usages(Model model) {
        model.addAttribute("usages", usageLogRepository.findAll());
        return "usages";
    }

    @GetMapping("/assistant")
    public String assistant() {
        return "assistant";
    }
}
