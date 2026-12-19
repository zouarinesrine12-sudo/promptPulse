package com.novastack.promptpulse.model;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;
import java.io.Serializable;
import java.time.LocalDateTime;
import jakarta.persistence.ManyToOne;
@Entity
@Table(name = "usage_logs")
public class UsageLog implements Serializable {
    @Id 
    @GeneratedValue
(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;
        
    @Column(name = "input_tokens")
    private Integer inputTokens;
    @Column(name = "output_tokens")
    private Integer outputTokens;
    @Column(name= "purpose")
    private String purpose;
    @Column(name= "used_at")
    private LocalDateTime usedAt;
@ManyToOne 
    @JoinColumn(name = "engineer_id")
    private Engineer engineer;
    @ManyToOne
    @JoinColumn(name= "model_id")
    private LlmModel llmModel;
    public Long getId() {
        return id;
    }
    public Integer getInputTokens() {
        return inputTokens;
    }
    public Integer getOutputTokens() {
        return outputTokens;
    }
    public String getPurpose() {
        return purpose;
    }
    public LocalDateTime getUsedAt() {
        return usedAt;
    }
    public Engineer getEngineer() {
        return engineer;
    }
    public LlmModel getLlmModel() {
        return llmModel;
    }
    public void setId(Long id) {
        this.id = id;
    }
    public void setInputTokens(Integer inputTokens) {
        this.inputTokens = inputTokens;
    }
    public void setOutputTokens(Integer outputTokens) {
        this.outputTokens = outputTokens;
    }
    public void setPurpose(String purpose) {
        this.purpose = purpose;
    }
    public void setUsedAt(LocalDateTime usedAt) {
        this.usedAt = usedAt;
    }
    public void setEngineer(Engineer engineer) {
        this.engineer = engineer;
    }
    public void setLlmModel(LlmModel llmModel) {
        this.llmModel = llmModel;
    }
    

    
}
