package com.mechat.common.util;

import io.jsonwebtoken.*;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import javax.crypto.SecretKey;
import java.nio.charset.StandardCharsets;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;

/**
 * JWT工具类
 * <p>提供JWT Token的生成、解析、验证等功能</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Component
public class JwtUtil {

    /**
     * JWT密钥（从配置文件读取）
     */
    @Value("${jwt.secret}")
    private String secret;

    /**
     * 访问Token过期时间（毫秒）
     */
    @Value("${jwt.access-token-expire-time}")
    private long accessTokenExpireTime;

    /**
     * 刷新Token过期时间（毫秒）
     */
    @Value("${jwt.refresh-token-expire-time}")
    private long refreshTokenExpireTime;

    /**
     * JWT签发者
     */
    @Value("${jwt.issuer}")
    private String issuer;

    /**
     * 获取密钥
     *
     * @return HMAC-SHA密钥
     */
    private SecretKey getSecretKey() {
        return Keys.hmacShaKeyFor(secret.getBytes(StandardCharsets.UTF_8));
    }

    /**
     * 生成访问Token
     *
     * @param userId 用户ID
     * @return 访问Token
     */
    public String generateAccessToken(Long userId) {
        return generateToken(userId, accessTokenExpireTime, "access");
    }

    /**
     * 生成刷新Token
     *
     * @param userId 用户ID
     * @return 刷新Token
     */
    public String generateRefreshToken(Long userId) {
        return generateToken(userId, refreshTokenExpireTime, "refresh");
    }

    /**
     * 生成Token
     *
     * @param userId 用户ID
     * @param expireTime 过期时间（毫秒）
     * @param type Token类型（access/refresh）
     * @return JWT Token
     */
    private String generateToken(Long userId, long expireTime, String type) {
        Date now = new Date();
        Date expiration = new Date(now.getTime() + expireTime);

        return Jwts.builder()
                .claim("userId", userId)
                .claim("type", type)
                .setIssuer(issuer)
                .setSubject(userId.toString())
                .setIssuedAt(now)
                .setExpiration(expiration)
                .signWith(getSecretKey())
                .compact();
    }

    /**
     * 解析Token
     *
     * @param token JWT Token
     * @return Token声明
     * @throws ExpiredJwtException Token已过期
     * @throws JwtException Token无效
     */
    public Claims parseToken(String token) {
        try {
            return Jwts.parser()
                    .setSigningKey(getSecretKey())
                    .parseClaimsJws(token)
                    .getBody();
        } catch (ExpiredJwtException e) {
            log.warn("JWT token expired: {}", e.getMessage());
            throw e;
        } catch (JwtException e) {
            log.warn("JWT token invalid: {}", e.getMessage());
            throw e;
        }
    }

    /**
     * 从Token中获取用户ID
     *
     * @param token JWT Token
     * @return 用户ID
     */
    public Long getUserIdFromToken(String token) {
        Claims claims = parseToken(token);
        return Long.parseLong(claims.getSubject());
    }

    /**
     * 验证Token是否有效
     *
     * @param token JWT Token
     * @return true-有效 false-无效
     */
    public boolean validateToken(String token) {
        try {
            parseToken(token);
            return true;
        } catch (JwtException e) {
            return false;
        }
    }

    /**
     * 判断是否是访问Token
     *
     * @param token JWT Token
     * @return true-是访问Token false-不是
     */
    public boolean isAccessToken(String token) {
        Claims claims = parseToken(token);
        return "access".equals(claims.get("type"));
    }

    /**
     * 判断是否是刷新Token
     *
     * @param token JWT Token
     * @return true-是刷新Token false-不是
     */
    public boolean isRefreshToken(String token) {
        Claims claims = parseToken(token);
        return "refresh".equals(claims.get("type"));
    }
}
