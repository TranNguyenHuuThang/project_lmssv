package com.lms.lmssv.auth.service;

import java.security.SecureRandom;
import java.time.Instant;
import java.util.Base64;
import java.util.List;
import java.util.Locale;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import com.lms.lmssv.auth.dto.request.LoginRequest;
import com.lms.lmssv.auth.dto.request.LogoutRequest;
import com.lms.lmssv.auth.dto.request.RefreshTokenRequest;
import com.lms.lmssv.auth.dto.request.SignupRequest;
import com.lms.lmssv.auth.dto.response.AuthResponse;
import com.lms.lmssv.auth.entity.RefreshToken;
import com.lms.lmssv.auth.repository.RefreshTokenRepository;
import com.lms.lmssv.common.security.JwtService;
import com.lms.lmssv.common.security.TokenHashUtil;
import com.lms.lmssv.user.entity.Permission;
import com.lms.lmssv.user.entity.Role;
import com.lms.lmssv.user.entity.User;
import com.lms.lmssv.user.repository.RoleRepository;
import com.lms.lmssv.user.repository.UserRepository;

import lombok.RequiredArgsConstructor;

@Service
@RequiredArgsConstructor
public class AuthService {

    private static final String DEFAULT_ROLE = "STUDENT";
    private static final String ACTIVE_STATUS = "ACTIVE";
    private static final SecureRandom SECURE_RANDOM = new SecureRandom();

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final RefreshTokenRepository refreshTokenRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtService jwtService;

    @Transactional
    public AuthResponse signup(SignupRequest request) {
        String email = normalizeEmail(request.email());
        if (userRepository.existsByEmail(email)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Email đã được sử dụng");
        }

        String code = (request.code() != null && !request.code().isBlank())
                ? request.code().trim()
                : null;
        if (code != null && userRepository.existsByCode(code)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT, "Mã người dùng đã tồn tại");
        }

        // Luôn gán role STUDENT khi tự đăng ký
        Role studentRole = roleRepository.findByNameWithPermissions(DEFAULT_ROLE)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.INTERNAL_SERVER_ERROR, "Không tìm thấy vai trò mặc định STUDENT"));

        User user = new User();
        user.setCode(code);
        user.setEmail(email);
        user.setPassword(passwordEncoder.encode(request.password()));
        user.setFullName(request.fullName().trim());
        user.setPhone(request.phone() != null && !request.phone().isBlank() ? request.phone().trim() : null);
        user.setRole(studentRole);
        user.setEmailVerified(false);
        user.setStatus(ACTIVE_STATUS);

        User savedUser = userRepository.save(user);
        return issueTokenPair(savedUser);
    }

    @Transactional
    public AuthResponse login(LoginRequest request) {
        String email = normalizeEmail(request.email());

        User user = userRepository.findByEmailWithRoleAndPermissions(email)
                .orElseThrow(() -> new ResponseStatusException(
                        HttpStatus.UNAUTHORIZED, "Email hoặc mật khẩu không chính xác"));

        if (!passwordEncoder.matches(request.password(), user.getPassword())) {
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Email hoặc mật khẩu không chính xác");
        }

        if (!ACTIVE_STATUS.equals(user.getStatus())) {
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Tài khoản đang bị khóa hoặc chưa kích hoạt");
        }

        return issueTokenPair(user);
    }

    @Transactional(noRollbackFor = ResponseStatusException.class)
    public AuthResponse refresh(RefreshTokenRequest request) {
        String tokenHash = TokenHashUtil.sha256(request.refreshToken());

        RefreshToken storedToken = refreshTokenRepository.findByTokenHash(tokenHash)
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Refresh token không hợp lệ"));

        // Phát hiện tái sử dụng token cũ -> thu hồi toàn bộ phiên của user đó
        if (storedToken.isRevoked()) {
            refreshTokenRepository.revokeAllActiveByUserId(storedToken.getUser().getId());
            throw new ResponseStatusException(
                    HttpStatus.UNAUTHORIZED, "Phiên đăng nhập không hợp lệ, vui lòng đăng nhập lại");
        }

        if (storedToken.getExpiresAt().isBefore(Instant.now())) {
            storedToken.setRevoked(true);
            refreshTokenRepository.save(storedToken);
            throw new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Refresh token đã hết hạn");
        }

        User user = userRepository.findByIdWithRoleAndPermissions(storedToken.getUser().getId())
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.UNAUTHORIZED, "Người dùng không tồn tại"));

        if (!ACTIVE_STATUS.equals(user.getStatus())) {
            storedToken.setRevoked(true);
            refreshTokenRepository.save(storedToken);
            throw new ResponseStatusException(HttpStatus.FORBIDDEN, "Tài khoản đang bị khóa hoặc chưa kích hoạt");
        }

        storedToken.setRevoked(true);
        refreshTokenRepository.save(storedToken);

        return issueTokenPair(user);
    }

    @Transactional
    public void logout(LogoutRequest request) {
        String tokenHash = TokenHashUtil.sha256(request.refreshToken());
        refreshTokenRepository.findByTokenHash(tokenHash).ifPresent(token -> {
            if (!token.isRevoked()) {
                token.setRevoked(true);
                refreshTokenRepository.save(token);
            }
        });
    }

    @Transactional
    public void logoutAll(Long userId) {
        refreshTokenRepository.revokeAllActiveByUserId(userId);
    }

    private AuthResponse issueTokenPair(User user) {
        List<String> permissions = user.getRole().getPermissions().stream()
                .map(Permission::getName)
                .sorted()
                .toList();

        String accessToken = jwtService.generateAccessToken(
                user.getId(),
                user.getEmail(),
                user.getRole().getName(),
                permissions
        );

        String rawRefreshToken = generateOpaqueRefreshToken();
        RefreshToken refreshToken = RefreshToken.builder()
                .user(user)
                .tokenHash(TokenHashUtil.sha256(rawRefreshToken))
                .expiresAt(Instant.now().plusSeconds(jwtService.getRefreshTokenExpirationSeconds()))
                .revoked(false)
                .build();
        refreshTokenRepository.save(refreshToken);

        AuthResponse.UserSummary summary = new AuthResponse.UserSummary(
                user.getId(),
                user.getCode(),
                user.getEmail(),
                user.getFullName(),
                user.getRole().getName()
        );

        return new AuthResponse(
                accessToken,
                rawRefreshToken,
                "Bearer",
                jwtService.getAccessTokenExpirationSeconds(),
                summary
        );
    }

    private String generateOpaqueRefreshToken() {
        byte[] bytes = new byte[48];
        SECURE_RANDOM.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private String normalizeEmail(String email) {
        return email.trim().toLowerCase(Locale.ROOT);
    }
}