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
            You have a tool named getMonthlyUsage(name).
            Rules:
            1. For ANY question about an engineer's tokens, quota, remaining tokens
               or status, ALWAYS call getMonthlyUsage with the engineer's full name,
               even if the name already appears in the conversation history.
            2. Answer only from the tool result. Never invent figures.
            3. Answer with one short sentence. Never answer in JSON.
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