package com.mechat.websocket.handler;

import com.mechat.websocket.manager.ConnectionManager;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.ChannelHandler;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.handler.codec.http.websocketx.TextWebSocketFrame;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
@RequiredArgsConstructor
public class ConnectionHandler extends SimpleChannelInboundHandler<TextWebSocketFrame> {

    private final ConnectionManager connectionManager;

    @Override
    public void channelActive(ChannelHandlerContext ctx) {
        log.info("========== 新连接建立 ==========");
        log.info("远程地址: {}", ctx.channel().remoteAddress());
        log.info("本地地址: {}", ctx.channel().localAddress());
        log.info("Channel ID: {}", ctx.channel().id());
    }

    @Override
    public void channelInactive(ChannelHandlerContext ctx) {
        Long userId = ctx.channel().attr(ConnectionManager.USER_ID_KEY).get();
        if (userId != null) {
            connectionManager.offline(userId);
        }
        log.info("连接断开: channel={}", ctx.channel());
    }

    @Override
    public void exceptionCaught(ChannelHandlerContext ctx, Throwable cause) {
        log.error("WebSocket异常", cause);
        ctx.close();
    }

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, TextWebSocketFrame msg) {
        log.debug("ConnectionHandler 收到 WebSocket 帧: {}", msg.text());
        ctx.fireChannelRead(msg);
    }
}
