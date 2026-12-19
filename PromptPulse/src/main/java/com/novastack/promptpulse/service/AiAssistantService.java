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
        Tool: getMonthlyUsage(engineerName) returns tokens_utilises, limite_mensuelle,
        tokens_restants, pourcentage and statut.
        Strict rules:
        1. For ANY question about an engineer's tokens used, remaining tokens, quota or status,
           ALWAYS call getMonthlyUsage with the engineer's full name,
           even if the name already appears in the history.
        2. Never write the tool call or its arguments in your answer, and never answer in JSON.
           Call the tool, then answer.
        3. After the tool result, answer with one short sentence that copies the exact numbers
           and the status from the result.
        4. Engineers: Nour Ben Salem, Yassine Trabelsi, Meriem Jlassi.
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