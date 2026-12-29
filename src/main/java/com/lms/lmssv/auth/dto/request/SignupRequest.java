package com.lms.lmssv.auth.dto.request;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SignupRequest(
        @NotBlank(message = "FULL_NAME_REQUIRED")
        @Size(max = 150, message = "FULL_NAME_INVALID")
        String fullName,

        @NotBlank(message = "EMAIL_REQUIRED")
        @Email(message = "EMAIL_INVALID")
        @Size(max = 150, message = "EMAIL_TOO_LONG")
        String email,

        @NotBlank(message = "PASSWORD_REQUIRED")
        @Size(min = 8, max = 72, message = "PASSWORD_INVALID")
        String password,

        @Size(max = 20, message = "PHONE_INVALID")
        String phone,

        @Size(max = 50, message = "USER_CODE_INVALID")
        String code
) {
}