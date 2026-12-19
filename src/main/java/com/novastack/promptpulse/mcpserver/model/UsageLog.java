package com.novastack.promptpulse.mcpserver.model;

import java.time.LocalDateTime;
import jakarta.persistence.*;

@Entity
@Table(name = "usage_logs")
public class UsageLog {
    @Id
    private Long id;

    @Column(name = "engineer_id")
    private Long engineerId;

    @Column(name = "input_tokens")
    private Integer inputTokens;

    @Column(name = "output_tokens")
    private Integer outputTokens;

    @Column(name = "used_at")
    private LocalDateTime usedAt;

    public Long getId() { return id; }
    public Long getEngineerId() { return engineerId; }
}