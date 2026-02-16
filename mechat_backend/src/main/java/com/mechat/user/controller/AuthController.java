package com.mechat.user.controller;

import com.mechat.common.result.Result;
import com.mechat.common.util.JwtUtil;
import com.mechat.user.dto.AuthLoginResponse;
import com.mechat.user.dto.LoginRequest;
import com.mechat.user.dto.RegisterRequest;
import com.mechat.user.entity.User;
import com.mechat.user.service.UserService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.web.bind.annotation.*;

import javax.servlet.http.HttpServletRequest;
import javax.validation.Valid;

/**
 * 认证控制器
 * <p>处理用户注册、登录、Token刷新等认证相关请求</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@RestController
@RequestMapping("/auth")
@RequiredArgsConstructor
public class AuthController {

    /**
     * 用户服务
     */
    private final UserService userService;

    /**
     * JWT工具类
     */
    private final JwtUtil jwtUtil;

    /**
     * 用户注册
     *
     * @param request 注册请求参数
     * @return 注册结果
     * @apiNote 手机号注册，需要验证码
     */
    @PostMapping("/register")
    public Result<User> register(@Valid @RequestBody RegisterRequest request) {
        User user = userService.registerByPhone(
                request.getPhone(),
                request.getCode(),
                request.getPassword(),
                request.getNickname()
        );
        return Result.success(user);
    }

    /**
     * 用户登录
     *
     * @param request 登录请求参数
     * @param httpRequest HTTP请求对象
     * @return 登录结果（包含访问Token）
     * @apiNote 手机号+密码登录，返回JWT Token
     */
    @PostMapping("/login")
    public Result<AuthLoginResponse> login(@Valid @RequestBody LoginRequest request, HttpServletRequest httpRequest) {
        User user = userService.loginByPhone(request.getPhone(), request.getPassword());

        String ip = getClientIp(httpRequest);
        userService.updateLastLogin(user.getId(), ip);

        String accessToken = jwtUtil.generateAccessToken(user.getId());

        AuthLoginResponse response = AuthLoginResponse.builder()
                .token(accessToken)
                .user(user)
                .build();

        return Result.success(response);
    }

    /**
     * 刷新访问Token
     *
     * @param refreshToken 刷新Token
     * @return 新的访问Token
     * @apiNote 使用刷新Token获取新的访问Token
     */
    @PostMapping("/refresh")
    public Result<AuthLoginResponse> refresh(@RequestParam String refreshToken) {
        if (!jwtUtil.validateToken(refreshToken) || !jwtUtil.isRefreshToken(refreshToken)) {
            return Result.error(401, "Invalid refresh token");
        }

        Long userId = jwtUtil.getUserIdFromToken(refreshToken);
        User user = userService.findById(userId).orElse(null);

        if (user == null || user.getStatus() != 1) {
            return Result.error(401, "User not available");
        }

        String newAccessToken = jwtUtil.generateAccessToken(user.getId());

        AuthLoginResponse response = AuthLoginResponse.builder()
                .token(newAccessToken)
                .user(user)
                .build();

        return Result.success(response);
    }

    /**
     * 获取客户端真实IP地址
     *
     * @param request HTTP请求对象
     * @return IP地址
     */
    private String getClientIp(HttpServletRequest request) {
        String ip = request.getHeader("X-Forwarded-For");
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getHeader("WL-Proxy-Client-IP");
        }
        if (ip == null || ip.isEmpty() || "unknown".equalsIgnoreCase(ip)) {
            ip = request.getRemoteAddr();
        }
        return ip;
    }
}
