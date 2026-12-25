package com.lms.lmssv.common.exception;

import java.nio.file.AccessDeniedException;
import java.util.Map;
import java.util.Objects;

import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.MethodArgumentNotValidException;
import org.springframework.web.bind.annotation.ControllerAdvice;
import org.springframework.web.bind.annotation.ExceptionHandler;

import com.lms.lmssv.common.response.ApiResponse;

import jakarta.validation.ConstraintViolation;
import lombok.AccessLevel;
import lombok.experimental.FieldDefaults;

@ControllerAdvice
@FieldDefaults(level = AccessLevel.PRIVATE)
/**
 * là một lớp xử lý ngoại lệ toàn cục trong ứng dụng. 
 * Nó sử dụng @ControllerAdvice để xử lý các ngoại lệ được ném ra từ các controller và trả về phản hồi lỗi phù hợp.
 */
public class GlobalExceptionHandler {
    static final String MIN_ATTRIBUTE = "min";
    // xử lý ngoại lệ không xác định được
    @ExceptionHandler(value  = Exception.class)
    ResponseEntity<ApiResponse<String>> handleRuntimeException(Exception ex) {
        ex.printStackTrace();
        ApiResponse<String> apiResponse = ApiResponse.<String>builder()
                .code(ErrorCode.UNCATEGORIZED_EXCEPTION.getCode())
                .message(ErrorCode.UNCATEGORIZED_EXCEPTION.getMessage())
                .build();

        return ResponseEntity
                .status(ErrorCode.UNCATEGORIZED_EXCEPTION.getHttpStatus())
                .body(apiResponse);
    }
    // xử lý ngoại lệ của ứng dụng được định nghĩa bởi ứng dụng
    @ExceptionHandler(value = AppException.class)
    ResponseEntity<ApiResponse<String>> handleAppException(AppException ex) {
        ex.printStackTrace();
        ApiResponse<String> apiResponse = ApiResponse.<String>builder()
                .code(ex.getErrorCode().getCode())
                .message(ex.getErrorCode().getMessage())
                .build();

        return ResponseEntity
                .status(ex.getErrorCode().getHttpStatus())
                .body(apiResponse);
    }
    // xử lý ngoại lệ truy cập bị từ chối
    @ExceptionHandler(value = AccessDeniedException.class)
    ResponseEntity<ApiResponse<Object>> handleAccessDeniedException(AccessDeniedException ex) {
        ErrorCode errorCode = ErrorCode.ACCESS_DENIED;

        return ResponseEntity
                .status(errorCode.getHttpStatus())
                .body(
                        ApiResponse.builder()
                        .code(errorCode.getCode())
                        .message(errorCode.getMessage()).build()
                );
    }
    // xử lý ngoại lệ xác thực
    @ExceptionHandler(value = MethodArgumentNotValidException.class)
    ResponseEntity<ApiResponse<String>> handleValidationException(MethodArgumentNotValidException ex) {
        String enumKey = ex.getFieldError().getDefaultMessage();
       ErrorCode errorCode;
       Map<String, Object> attribute = null;
       
        try {
                errorCode = ErrorCode.valueOf(enumKey);
                var constainViolation = ex.getBindingResult()
                                .getAllErrors()
                                .getFirst()
                                .unwrap(ConstraintViolation.class);
                attribute = constainViolation.getConstraintDescriptor().getAttributes();
        } catch (IllegalArgumentException e) {
                errorCode = ErrorCode.INVALID_KEY;
        }

        ApiResponse<String> apiResponse = ApiResponse.<String>builder()
                .code(errorCode.getCode())
                .message(
                        Objects.nonNull(attribute) ? mapAttribute(errorCode.getMessage(), attribute) : errorCode.getMessage()
                )
                .build();

       return ResponseEntity
                .status(errorCode.getHttpStatus())
                .body(apiResponse);
    }
    // phương thức để thay thế các thuộc tính trong thông điệp lỗi bằng giá trị thực tế từ thuộc tính
    private String mapAttribute(String message, Map<String, Object> attribute) {
        String minValue = String.valueOf(attribute.get(MIN_ATTRIBUTE));
        return message.replace("{"+MIN_ATTRIBUTE+"}", minValue);
    }
}
