package com.mechat.websocket.handler;

import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.ChannelInboundHandlerAdapter;
import io.netty.handler.codec.http.websocketx.WebSocketServerProtocolHandler;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
public class WebSocketUpgradeHandler extends ChannelInboundHandlerAdapter {

    @Override
    public void userEventTriggered(ChannelHandlerContext ctx, Object evt) throws Exception {
        log.info("Handler 触发 userEvent: {}", evt.getClass().getSimpleName());

        if (evt instanceof WebSocketServerProtocolHandler.HandshakeComplete) {
            log.info("========== WebSocket 握手完成 ==========");
            log.info("WebSocket 协议升级成功，channel={}", ctx.channel());
            log.info("Pipeline handlers: {}", ctx.pipeline().names());
        }

        super.userEventTriggered(ctx, evt);
    }

    @Override
    public void channelRead(ChannelHandlerContext ctx, Object msg) throws Exception {
        if (msg instanceof io.netty.handler.codec.http.websocketx.WebSocketFrame) {
            log.info("收到 WebSocketFrame 类型: {}", msg.getClass().getSimpleName());
        }
        super.channelRead(ctx, msg);
    }
}
