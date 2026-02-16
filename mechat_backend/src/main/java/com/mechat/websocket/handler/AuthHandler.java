package com.mechat.websocket.handler;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mechat.common.util.JwtUtil;
import com.mechat.websocket.manager.ConnectionManager;
import io.netty.channel.Channel;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.handler.codec.http.FullHttpRequest;
import io.netty.handler.codec.http.websocketx.TextWebSocketFrame;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
@RequiredArgsConstructor
public class AuthHandler extends SimpleChannelInboundHandler<TextWebSocketFrame> {

    private final JwtUtil jwtUtil;
    private final ConnectionManager connectionManager;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, TextWebSocketFrame msg) {
        log.debug("AuthHandler 收到 TextWebSocketFrame: {}", msg.text());
        try {
            JsonNode json = objectMapper.readTree(msg.text());
            String type = json.has("type") ? json.get("type").asText() : "";

            if ("auth".equals(type)) {
                handleAuth(ctx, json);
            } else {
                ctx.fireChannelRead(msg);
            }
        } catch (Exception e) {
            log.error("Auth handler error", e);
            sendAuthFail(ctx, e.getMessage());
        }
    }

    private void handleAuth(ChannelHandlerContext ctx, JsonNode json) {
        log.info("========== 收到认证消息 ==========");
        log.info("认证消息内容: {}", json.toString());

        String token = json.has("token") ? json.get("token").asText() : "";
        log.info("提取的 token: {}...", token != null && token.length() > 20 ? token.substring(0, 20) + "..." : "null/empty");

        try {
            if (!jwtUtil.validateToken(token)) {
                log.warn("Token 验证失败");
                sendAuthFail(ctx, "Invalid token");
                return;
            }

            Long userId = jwtUtil.getUserIdFromToken(token);
            Channel channel = ctx.channel();

            connectionManager.online(userId, channel);
            channel.attr(ConnectionManager.USER_ID_KEY).set(userId);

            log.info("用户认证成功: userId={}, channel={}", userId, channel.id());

            sendAuthSuccess(ctx, userId);

        } catch (Exception e) {
            log.error("用户认证失败", e);
            sendAuthFail(ctx, e.getMessage());
        }
    }

    private void sendAuthSuccess(ChannelHandlerContext ctx, Long userId) {
        String response = String.format(
                "{\"type\":\"auth\",\"success\":true,\"userId\":%d,\"timestamp\":%d}",
                userId, System.currentTimeMillis()
        );
        ctx.writeAndFlush(new TextWebSocketFrame(response));
    }

    private void sendAuthFail(ChannelHandlerContext ctx, String reason) {
        String response = String.format(
                "{\"type\":\"auth\",\"success\":false,\"message\":\"%s\",\"timestamp\":%d}",
                reason, System.currentTimeMillis()
        );
        ctx.writeAndFlush(new TextWebSocketFrame(response));
        ctx.close();
    }
}
