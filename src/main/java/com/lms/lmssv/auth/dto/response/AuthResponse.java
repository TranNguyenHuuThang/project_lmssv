package com.lms.lmssv.auth.dto.response;

import com.fasterxml.jackson.annotation.JsonProperty;

public record AuthResponse(
        @JsonProperty("access_token")
        String accessToken,

        @JsonProperty("refresh_token")
        String refreshToken,

        @JsonProperty("token_type")
        String tokenType,

        @JsonProperty("expires_in")
        long expiresIn,

        UserSummary user
) {
    public record UserSummary(
            Long id,
            String code,
            String email,
            String fullName,
            String role
    ) {
    }
}