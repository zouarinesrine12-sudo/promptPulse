package com.novastack.promptpulse.model;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.io.Serializable;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import jakarta.persistence.ManyToMany;
import jakarta.persistence.OneToMany;
import java.util.Set;

@Entity
@Table(name = "llm_models")
public class LlmModel implements Serializable {
    
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;
    @Column(name = "model_name")
    private String modelName;
    @Column(name= "active")
    private Boolean active;
    @Column(name= "provider")
    private String provider;
    @ManyToMany(mappedBy = "llmModels")
private Set<Engineer> engineers = new HashSet<>();
    @OneToMany(mappedBy = "llmModel")
private List<UsageLog> usageLogs = new ArrayList<>();

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getModelName() {
        return modelName;
    }

    public void setModelName(String modelName) {
        this.modelName = modelName;
    }

    public Boolean getActive() {
        return active;
    }

    public void setActive(Boolean active) {
        this.active = active;
    }

    public String getProvider() {
        return provider;
    }

    public void setProvider(String provider) {
        this.provider = provider;
    }

    public Set<Engineer> getEngineers() {
        return engineers;
    }

    public List<UsageLog> getUsageLogs() {
        return usageLogs;
    }


}
