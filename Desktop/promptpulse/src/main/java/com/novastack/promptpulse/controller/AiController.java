package com.novastack.promptpulse.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import com.novastack.promptpulse.dto.AiAskRequest;
import com.novastack.promptpulse.dto.AiAskResponse;
import com.novastack.promptpulse.service.AiAssistantService;
import org.springframework.http.MediaType;
import reactor.core.publisher.Flux;

@RestController
public class AiController {

    private final AiAssistantService aiAssistantService;

    public AiController(AiAssistantService aiAssistantService) {
        this.aiAssistantService = aiAssistantService;
    }

    @PostMapping("/api/ai/ask")
    public AiAskResponse ask(@RequestBody AiAskRequest request) {
String answer = aiAssistantService.ask(request.question(), request.conversationId());        return new AiAskResponse(answer, request.conversationId());
    }@GetMapping(value = "/api/ai/stream", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
public Flux<String> stream(@RequestParam("question") String question,
                           @RequestParam("conversationId") String conversationId) {
    return aiAssistantService.stream(question, conversationId);
}
}