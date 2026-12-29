package com.lms.lmssv.common.response;

import java.time.Instant;
import java.util.Map;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.lms.lmssv.common.exception.ErrorCode;

@JsonInclude(JsonInclude.Include.NON_NULL)
public record ErrorResponse(
        String code,
        int status,
        String message,
        Map<String, String> errors,
        Instant timestamp,
        String path
) {
    public static ErrorResponse of(ErrorCode errorCode, String message, String path) {
        return new ErrorResponse(
                errorCode.name(),
                errorCode.getHttpStatus().value(),
                message,
                null,
                Instant.now(),
                path
        );
    }

    public static ErrorResponse of(
            ErrorCode errorCode,
            String message,
            Map<String, String> errors,
            String path
    ) {
        return new ErrorResponse(
                errorCode.name(),
                errorCode.getHttpStatus().value(),
                message,
                errors,
                Instant.now(),
                path
        );
    }
}