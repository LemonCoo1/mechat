package com.mechat.websocket.handler;

import com.corundumstudio.socketio.AuthorizationListener;
import com.corundumstudio.socketio.AuthorizationResult;
import com.corundumstudio.socketio.HandshakeData;
import com.mechat.common.util.JwtUtil;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@RequiredArgsConstructor
public class SocketIOAuthHandler implements AuthorizationListener {

    private final JwtUtil jwtUtil;

    @Override
    public AuthorizationResult getAuthorizationResult(HandshakeData data) {
        String token = data.getSingleUrlParam("token");

        log.info("Socket.IO 认证请求: token={}...", token != null && token.length() > 20 ? token.substring(0, 20) + "..." : "null");

        if (token == null || token.isEmpty()) {
            log.warn("Token 为空，拒绝连接");
            return new AuthorizationResult(false);
        }

        try {
            if (!jwtUtil.validateToken(token)) {
                log.warn("Token 验证失败");
                return new AuthorizationResult(false);
            }

            Long userId = jwtUtil.getUserIdFromToken(token);
            log.info("用户认证成功: userId={}", userId);
            return new AuthorizationResult(true);

        } catch (Exception e) {
            log.error("Token 解析异常", e);
            return new AuthorizationResult(false);
        }
    }
}
