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
    // Common / System (giữ nguyên mã 9999, 0001, 0002 từ bản gốc)
    UNCATEGORIZED_EXCEPTION("9999", "Lỗi hệ thống không xác định", HttpStatus.INTERNAL_SERVER_ERROR),
    ACCESS_DENIED("0001", "Bạn không có quyền truy cập", HttpStatus.FORBIDDEN),
    INVALID_KEY("0002", "Dữ liệu hoặc khóa lỗi không hợp lệ", HttpStatus.BAD_REQUEST),
    UNAUTHORIZED("0003", "Token không hợp lệ hoặc đã hết hạn", HttpStatus.UNAUTHORIZED),
    INVALID_REQUEST_BODY("0004", "Nội dung JSON không hợp lệ hoặc sai định dạng", HttpStatus.BAD_REQUEST),
    MISSING_PARAMETER("0005", "Thiếu tham số bắt buộc", HttpStatus.BAD_REQUEST),
    INVALID_PARAMETER_TYPE("0006", "Kiểu dữ liệu tham số không hợp lệ", HttpStatus.BAD_REQUEST),
    ENDPOINT_NOT_FOUND("0007", "Không tìm thấy đường dẫn API", HttpStatus.NOT_FOUND),
    METHOD_NOT_ALLOWED("0008", "Phương thức HTTP không được hỗ trợ", HttpStatus.METHOD_NOT_ALLOWED),
    DATA_CONFLICT("0009", "Dữ liệu bị trùng lặp hoặc vi phạm ràng buộc", HttpStatus.CONFLICT),

    // Auth / User (1001+)
    EMAIL_ALREADY_EXISTS("1001", "Email đã được sử dụng", HttpStatus.CONFLICT),
    USER_CODE_ALREADY_EXISTS("1002", "Mã người dùng đã tồn tại", HttpStatus.CONFLICT),
    DEFAULT_ROLE_NOT_FOUND("1003", "Không tìm thấy vai trò mặc định STUDENT", HttpStatus.INTERNAL_SERVER_ERROR),
    INVALID_CREDENTIALS("1004", "Email hoặc mật khẩu không chính xác", HttpStatus.UNAUTHORIZED),
    ACCOUNT_INACTIVE("1005", "Tài khoản đang bị khóa hoặc chưa kích hoạt", HttpStatus.FORBIDDEN),
    INVALID_REFRESH_TOKEN("1006", "Refresh token không hợp lệ", HttpStatus.UNAUTHORIZED),
    REFRESH_TOKEN_REUSED("1007", "Phiên đăng nhập không hợp lệ, vui lòng đăng nhập lại", HttpStatus.UNAUTHORIZED),
    REFRESH_TOKEN_EXPIRED("1008", "Refresh token đã hết hạn", HttpStatus.UNAUTHORIZED),
    USER_NOT_FOUND("1009", "Không tìm thấy người dùng", HttpStatus.NOT_FOUND),

    // Validation (1101+) — khớp với message key trong DTO
    FULL_NAME_REQUIRED("1101", "Họ tên không được để trống", HttpStatus.BAD_REQUEST),
    FULL_NAME_INVALID("1102", "Họ tên tối đa {max} ký tự", HttpStatus.BAD_REQUEST),
    EMAIL_REQUIRED("1103", "Email không được để trống", HttpStatus.BAD_REQUEST),
    EMAIL_INVALID("1104", "Email không hợp lệ", HttpStatus.BAD_REQUEST),
    EMAIL_TOO_LONG("1105", "Email tối đa {max} ký tự", HttpStatus.BAD_REQUEST),
    PASSWORD_REQUIRED("1106", "Mật khẩu không được để trống", HttpStatus.BAD_REQUEST),
    PASSWORD_INVALID("1107", "Mật khẩu phải từ {min} đến {max} ký tự", HttpStatus.BAD_REQUEST),
    PHONE_INVALID("1108", "Số điện thoại tối đa {max} ký tự", HttpStatus.BAD_REQUEST),
    USER_CODE_INVALID("1109", "Mã người dùng tối đa {max} ký tự", HttpStatus.BAD_REQUEST),
    REFRESH_TOKEN_REQUIRED("1110", "refresh_token không được để trống", HttpStatus.BAD_REQUEST);
    private ErrorCode(String code, String message, HttpStatus httpStatus) {
        this.code = code;
        this.message = message;
        this.httpStatus = httpStatus;
    }
    private final String code;
    private final String message;
    private final HttpStatus httpStatus;
}
