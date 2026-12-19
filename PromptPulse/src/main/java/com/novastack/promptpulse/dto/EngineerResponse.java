package com.novastack.promptpulse.dto;

public record EngineerResponse(
        Long id,
        String fullName,
        String team,
        Integer monthlyTokenLimit,
        Boolean active) {
}