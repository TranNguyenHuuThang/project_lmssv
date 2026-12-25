package com.lms.lmssv.common.security;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;
import java.util.UUID;

import javax.crypto.SecretKey;

import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.stereotype.Service;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.io.Decoders;
import io.jsonwebtoken.security.Keys;

@Service
public class JwtService {

    private final JwtProperties jwtProperties;
    private final SecretKey secretKey;

    public JwtService(JwtProperties jwtProperties) {
        this.jwtProperties = jwtProperties;
        byte[] keyBytes = Decoders.BASE64.decode(jwtProperties.secret());
        if (keyBytes.length < 32) {
            throw new IllegalStateException("app.jwt.secret phải có tối thiểu 32 byte (256 bit)");
        }
        this.secretKey = Keys.hmacShaKeyFor(keyBytes);
    }

    public String generateAccessToken(
            Long userId,
            String email,
            String roleName,
            List<String> permissions
    ) {
        Instant now = Instant.now();
        Instant expiresAt = now.plusSeconds(jwtProperties.accessTokenExpirationSeconds());

        List<String> safePermissions = (permissions == null) ? List.of() : permissions;
        List<String> authorities = new ArrayList<>();
        authorities.add("ROLE_" + roleName);
        authorities.addAll(safePermissions);

        return Jwts.builder()
                .id(UUID.randomUUID().toString())
                .issuer(jwtProperties.issuer())
                .subject(String.valueOf(userId))
                .issuedAt(Date.from(now))
                .expiration(Date.from(expiresAt))
                .claim("email", email)
                .claim("scope", String.join(" ", safePermissions))
                .claim("authorities", authorities)
                .signWith(secretKey, Jwts.SIG.HS256)
                .compact();
    }

    public Claims parseClaims(String token) {
        return Jwts.parser()
                .verifyWith(secretKey)
                .requireIssuer(jwtProperties.issuer())
                .build()
                .parseSignedClaims(token)
                .getPayload();
    }

    public List<GrantedAuthority> extractAuthorities(Claims claims) {
        Object rawAuthorities = claims.get("authorities");
        if (!(rawAuthorities instanceof List<?> list)) {
            return List.of();
        }
        List<GrantedAuthority> authorities = new ArrayList<>(list.size());
        for (Object item : list) {
            if (item != null) {
                authorities.add(new SimpleGrantedAuthority(item.toString()));
            }
        }
        return authorities;
    }

    public long getAccessTokenExpirationSeconds() {
        return jwtProperties.accessTokenExpirationSeconds();
    }

    public long getRefreshTokenExpirationSeconds() {
        return jwtProperties.refreshTokenExpirationSeconds();
    }
}