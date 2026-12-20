package com.novastack.promptpulse;

import org.springframework.ai.tool.ToolCallbackProvider;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(properties = "spring.ai.mcp.client.enabled=false")
class PromptpulseApplicationTests {

	@TestConfiguration
	static class McpTestConfiguration {
		@Bean
		ToolCallbackProvider testToolCallbackProvider() {
			return ToolCallbackProvider.from();
		}
	}

	@Test
	void contextLoads() {
	}

}
