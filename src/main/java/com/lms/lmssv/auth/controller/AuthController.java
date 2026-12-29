package com.lms.lmssv.auth.controller;

import com.lms.lmssv.auth.dto.request.LoginRequest;
import com.lms.lmssv.auth.dto.request.LogoutRequest;
import com.lms.lmssv.auth.dto.request.RefreshTokenRequest;
import com.lms.lmssv.auth.dto.request.SignupRequest;
import com.lms.lmssv.auth.dto.response.AuthResponse;
import com.lms.lmssv.auth.service.AuthService;
import com.lms.lmssv.common.response.ApiResponse;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @PostMapping("/signup")
    public ResponseEntity<ApiResponse<AuthResponse>> signup(@Valid @RequestBody SignupRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Đăng ký thành công", authService.signup(request)));
    }

    @PostMapping("/login")
    public ResponseEntity<ApiResponse<AuthResponse>> login(@Valid @RequestBody LoginRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Đăng nhập thành công", authService.login(request)));
    }

    @PostMapping("/refresh")
    public ResponseEntity<ApiResponse<AuthResponse>> refresh(@Valid @RequestBody RefreshTokenRequest request) {
        return ResponseEntity.ok(ApiResponse.success("Làm mới token thành công", authService.refresh(request)));
    }

    @PostMapping("/logout")
    public ResponseEntity<ApiResponse<Void>> logout(@Valid @RequestBody LogoutRequest request) {
        authService.logout(request);
        return ResponseEntity.ok(
                ApiResponse.<Void>builder().message("Đăng xuất thành công").build()
        );
    }

    @PostMapping("/logout-all")
    public ResponseEntity<ApiResponse<Void>> logoutAll(Authentication authentication) {
        Long userId = Long.valueOf(authentication.getName());
        authService.logoutAll(userId);
        return ResponseEntity.ok(
                ApiResponse.<Void>builder().message("Đăng xuất tất cả thiết bị thành công").build()
        );
    }
}