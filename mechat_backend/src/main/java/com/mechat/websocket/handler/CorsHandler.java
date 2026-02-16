package com.mechat.websocket.handler;

import io.netty.channel.ChannelDuplexHandler;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.ChannelPromise;
import io.netty.handler.codec.http.DefaultFullHttpResponse;
import io.netty.handler.codec.http.FullHttpRequest;
import io.netty.handler.codec.http.FullHttpResponse;
import io.netty.handler.codec.http.HttpResponseStatus;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
public class CorsHandler extends ChannelDuplexHandler {

    @Value("${netty.websocket.path}")
    private String websocketPath;

    @Override
    public void channelRead(ChannelHandlerContext ctx, Object msg) throws Exception {
        if (msg instanceof FullHttpRequest) {
            FullHttpRequest req = (FullHttpRequest) msg;
            // 记录请求
            log.debug("收到 HTTP 请求: {} {}", req.method(), req.uri());
        }
        super.channelRead(ctx, msg);
    }

    @Override
    public void write(ChannelHandlerContext ctx, Object msg, ChannelPromise promise) throws Exception {
        // 只对 HTTP 响应添加 CORS 头，不影响 WebSocket 协议升级
        if (msg instanceof FullHttpResponse) {
            FullHttpResponse response = (FullHttpResponse) msg;
            // 只对 200 响应添加 CORS（不包括 101 协议升级）
            if (response.status().code() == 200) {
                addCorsHeaders(response);
                log.debug("为 HTTP 200 响应添加 CORS 头");
            }
            log.debug("响应状态码: {}", response.status().code());
        }
        // 传递给下一个 handler
        ctx.write(msg, promise);
    }

    private boolean isCorsPreflightRequest(FullHttpRequest req) {
        return req.method().name().equals("OPTIONS")
                && req.headers().contains("Origin");
    }

    private void handlePreflightRequest(ChannelHandlerContext ctx, FullHttpRequest req) {
        FullHttpResponse response = new DefaultFullHttpResponse(
                req.protocolVersion(),
                HttpResponseStatus.OK
        );

        addCorsHeaders(response);
        ctx.writeAndFlush(response);
    }

    private void addCorsHeaders(FullHttpResponse response) {
        response.headers().set("Access-Control-Allow-Origin", "*");
        response.headers().set("Access-Control-Allow-Methods", "GET, POST, PUT, DELETE, OPTIONS");
        response.headers().set("Access-Control-Allow-Headers", "*");
        response.headers().set("Access-Control-Max-Age", "86400");
        response.headers().set("Access-Control-Allow-Credentials", "true");
    }
}
