package com.lms.lmssv.auth.dto.request;

import com.fasterxml.jackson.annotation.JsonProperty;

import jakarta.validation.constraints.NotBlank;

public record RefreshTokenRequest(
        @JsonProperty("refresh_token")
        @NotBlank(message = "REFRESH_TOKEN_REQUIRED")
        String refreshToken
) {
}