
package com.lms.lmssv.common.exception;

import org.springframework.http.HttpStatus;

import lombok.Getter;

@Getter
public enum ErrorCode {

    // Common / System
    UNCATEGORIZED_EXCEPTION("9999", "Lỗi không xác định, vui lòng thử lại sau", HttpStatus.INTERNAL_SERVER_ERROR),
    ACCESS_DENIED("0001", "Access Denied", HttpStatus.FORBIDDEN),
    INVALID_KEY("0002", "Invalid Key", HttpStatus.BAD_REQUEST),

    INTERNAL_SERVER_ERROR("0003", "Lỗi hệ thống, vui lòng thử lại sau", HttpStatus.INTERNAL_SERVER_ERROR),
    VALIDATION_ERROR("0004", "Dữ liệu đầu vào không hợp lệ", HttpStatus.BAD_REQUEST),
    INVALID_REQUEST_BODY("0005", "Nội dung JSON không hợp lệ hoặc sai định dạng", HttpStatus.BAD_REQUEST),
    MISSING_PARAMETER("0006", "Thiếu tham số bắt buộc", HttpStatus.BAD_REQUEST),
    INVALID_PARAMETER_TYPE("0007", "Kiểu dữ liệu tham số không hợp lệ", HttpStatus.BAD_REQUEST),
    ENDPOINT_NOT_FOUND("0008", "Không tìm thấy đường dẫn API", HttpStatus.NOT_FOUND),
    METHOD_NOT_ALLOWED("0009", "Phương thức HTTP không được hỗ trợ", HttpStatus.METHOD_NOT_ALLOWED),
    DATA_CONFLICT("0010", "Dữ liệu bị trùng lặp hoặc vi phạm ràng buộc", HttpStatus.CONFLICT),
    UNAUTHORIZED("0011", "Token không hợp lệ hoặc đã hết hạn", HttpStatus.UNAUTHORIZED),
    FORBIDDEN("0012", "Bạn không có quyền truy cập", HttpStatus.FORBIDDEN),

    // Auth / User
    EMAIL_ALREADY_EXISTS("0013", "Email đã được sử dụng", HttpStatus.CONFLICT),
    USER_CODE_ALREADY_EXISTS("0014", "Mã người dùng đã tồn tại", HttpStatus.CONFLICT),
    DEFAULT_ROLE_NOT_FOUND("0015", "Không tìm thấy vai trò mặc định STUDENT", HttpStatus.INTERNAL_SERVER_ERROR),
    INVALID_CREDENTIALS("0016", "Email hoặc mật khẩu không chính xác", HttpStatus.UNAUTHORIZED),
    ACCOUNT_INACTIVE("0017", "Tài khoản đang bị khóa hoặc chưa kích hoạt", HttpStatus.FORBIDDEN),
    INVALID_REFRESH_TOKEN("0018", "Refresh token không hợp lệ", HttpStatus.UNAUTHORIZED),
    REFRESH_TOKEN_REUSED("0019", "Phiên đăng nhập không hợp lệ, vui lòng đăng nhập lại", HttpStatus.UNAUTHORIZED),
    REFRESH_TOKEN_EXPIRED("0020", "Refresh token đã hết hạn", HttpStatus.UNAUTHORIZED),
    USER_NOT_FOUND("0021", "Không tìm thấy người dùng", HttpStatus.NOT_FOUND);

    private final String code;
    private final String message;
    private final HttpStatus httpStatus;

    ErrorCode(String code, String message, HttpStatus httpStatus) {
        this.code = code;
        this.message = message;
        this.httpStatus = httpStatus;
    }
}
