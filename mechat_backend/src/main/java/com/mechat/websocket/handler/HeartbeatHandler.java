package com.mechat.websocket.handler;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mechat.websocket.manager.ConnectionManager;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.handler.codec.http.websocketx.TextWebSocketFrame;
import io.netty.handler.timeout.IdleState;
import io.netty.handler.timeout.IdleStateEvent;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
@RequiredArgsConstructor
public class HeartbeatHandler extends SimpleChannelInboundHandler<TextWebSocketFrame> {

    private final ConnectionManager connectionManager;
    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    public void userEventTriggered(ChannelHandlerContext ctx, Object evt) {
        if (evt instanceof IdleStateEvent) {
            IdleStateEvent event = (IdleStateEvent) evt;
            if (event.state() == IdleState.READER_IDLE) {
                handleReaderIdle(ctx);
            } else if (event.state() == IdleState.WRITER_IDLE) {
                handleWriterIdle(ctx);
            } else if (event.state() == IdleState.ALL_IDLE) {
                handleAllIdle(ctx);
            }
        }
    }

    private void handleReaderIdle(ChannelHandlerContext ctx) {
        Long userId = ctx.channel().attr(ConnectionManager.USER_ID_KEY).get();
        log.warn("用户心跳超时，断开连接: userId={}", userId);

        if (userId != null) {
            connectionManager.offline(userId);
        }
        ctx.close();
    }

    private void handleWriterIdle(ChannelHandlerContext ctx) {
        // 写超时不发送心跳，由客户端主动发送 ping
        // 这里只用于检测连接是否活跃
        log.debug("写超时检测，连接可能存在延迟");
    }

    private void handleAllIdle(ChannelHandlerContext ctx) {
        handleReaderIdle(ctx);
    }

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, TextWebSocketFrame msg) {
        try {
            JsonNode json = objectMapper.readTree(msg.text());
            String type = json.has("type") ? json.get("type").asText() : "";

            if ("ping".equals(type)) {
                handlePing(ctx);
            } else if ("pong".equals(type)) {
                handlePong(ctx);
            } else {
                ctx.fireChannelRead(msg);
            }
        } catch (Exception e) {
            ctx.fireChannelRead(msg);
        }
    }

    private void handlePing(ChannelHandlerContext ctx) {
        String pong = "{\"type\":\"pong\",\"timestamp\":" + System.currentTimeMillis() + "}";
        ctx.writeAndFlush(new TextWebSocketFrame(pong));
    }

    private void handlePong(ChannelHandlerContext ctx) {
    }
}
