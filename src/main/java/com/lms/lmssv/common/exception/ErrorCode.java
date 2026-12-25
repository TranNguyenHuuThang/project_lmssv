package com.lms.lmssv.common.exception;

import org.springframework.http.HttpStatus;

import lombok.Getter;

@Getter
/**
 * là một enum chứa các mã lỗi và thông điệp lỗi được sử dụng trong ứng dụng. 
 * Mỗi giá trị của enum đại diện cho một loại lỗi cụ thể, bao gồm mã lỗi, thông điệp lỗi và trạng thái HTTP tương ứng.
 * UNCATEGORIZED_EXCEPTION: đại diện cho một ngoại lệ không xác định
 * ACCESS_DENIED: đại diện cho một ngoại lệ truy cập bị từ chối
 * INVALID_KEY: đại diện cho một ngoại lệ khóa không hợp lệ
 */ 
public enum ErrorCode {
    UNCATEGORIZED_EXCEPTION("9999", "Uncategorized Exception", HttpStatus.INTERNAL_SERVER_ERROR),
    ACCESS_DENIED("0001", "Access Denied", HttpStatus.FORBIDDEN),
    INVALID_KEY("0002", "Invalid Key", HttpStatus.BAD_REQUEST);
    private ErrorCode(String code, String message, HttpStatus httpStatus) {
        this.code = code;
        this.message = message;
        this.httpStatus = httpStatus;
    }
    private final String code;
    private final String message;
    private final HttpStatus httpStatus;
}
