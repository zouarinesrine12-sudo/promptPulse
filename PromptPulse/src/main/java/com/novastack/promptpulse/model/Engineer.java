package com.novastack.promptpulse.model;

import java.io.Serializable;
import java.util.List;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.ManyToMany;  
import jakarta.persistence.OneToMany;
import jakarta.persistence.Table;
import jakarta.persistence.JoinTable;
import jakarta.persistence.JoinColumn;
import java.util.Set;
import java.util.HashSet;

@Entity
@Table(name = "engineers")
public class Engineer implements Serializable{
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "id")
    private Long id;
 @Column(name = "full_name")
    private String fullName;
 @Column(name= "team")   // Getters and setters
    private String team;
@Column (name= "monthly_token_limit")
    private Integer monthlyTokenLimit;

@Column(name = "active")
    private Boolean active;

    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public String getFullName() {
        return fullName;
    }

    public void setFullName(String fullName) {
        this.fullName = fullName;
    }

    public String getTeam() {
        return team;
    }

    public void setTeam(String team) {
        this.team = team;
    }

    public Integer getMonthlyTokenLimit() {
        return monthlyTokenLimit;
    }

    public void setMonthlyTokenLimit(Integer monthlyTokenLimit) {
        this.monthlyTokenLimit = monthlyTokenLimit;
    }

    public Boolean getActive() {
        return active;
    }

    public void setActive(Boolean active) {
        this.active = active;
    }
    @OneToMany(mappedBy = "engineer")
    private List<UsageLog> usageLogs = new java.util.ArrayList<>();
   @ManyToMany
@JoinTable(name = "engineer_models",
    joinColumns = @JoinColumn(name = "engineer_id"),
    inverseJoinColumns = @JoinColumn(name = "model_id"))
private Set<LlmModel> llmModels = new HashSet<>();}
