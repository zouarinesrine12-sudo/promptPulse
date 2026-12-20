package com.novastack.promptpulse.service;

import org.springframework.ai.chat.client.ChatClient;
import org.springframework.ai.session.SessionService;
import org.springframework.ai.session.advisor.SessionAdvisors;
import org.springframework.ai.tool.ToolCallbackProvider;
import org.springframework.stereotype.Service;

import reactor.core.publisher.Flux;

@Service
public class AiAssistantService {

 private static final String SYSTEM_PROMPT = """
        You are the PromptPulse assistant for NovaStack.
        For any question about an engineer's token usage, quota, remaining tokens or status,
        use the getMonthlyUsage tool, and answer only from its result.
        Never invent database usage figures.
        """;

    private final ChatClient chatClient;

    public AiAssistantService(ChatClient.Builder builder,
                              ToolCallbackProvider mcpToolCallbackProvider,
                              SessionService sessionService) {
        this.chatClient = builder
                .defaultSystem(SYSTEM_PROMPT)
                .defaultTools(mcpToolCallbackProvider)
                .defaultAdvisors(SessionAdvisors.builder(sessionService).build())
                .build();
    }

    public String ask(String question, String conversationId) {
        return chatClient.prompt()
                .user(question)
                .advisors(SessionAdvisors.session(conversationId))
                .call()
                .content();
    }

    public Flux<String> stream(String question, String conversationId) {
        return chatClient.prompt()
                .user(question)
                .advisors(SessionAdvisors.session(conversationId))
                .stream()
                .content();
    }
}