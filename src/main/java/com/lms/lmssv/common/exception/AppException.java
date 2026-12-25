package com.lms.lmssv.common.exception;

import lombok.Getter;

@Getter
/**
 * là một lớp ngoại lệ tùy chỉnh được sử dụng trong ứng dụng. 
 * Nó mở rộng RuntimeException và chứa một mã lỗi (ErrorCode) để xác định loại lỗi cụ thể.
 */
public class AppException extends RuntimeException {

    private final ErrorCode errorCode;

    public AppException(ErrorCode errorCode) {
        super(errorCode.getMessage());
        this.errorCode = errorCode;
    }

    public AppException(ErrorCode errorCode, String customMessage) {
        super(customMessage);
        this.errorCode = errorCode;
    }
}
