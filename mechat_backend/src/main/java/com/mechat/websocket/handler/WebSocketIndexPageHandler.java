package com.mechat.websocket.handler;

import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.ChannelHandler;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.handler.codec.http.FullHttpRequest;
import io.netty.handler.codec.http.DefaultFullHttpResponse;
import io.netty.handler.codec.http.HttpResponseStatus;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Slf4j
@Component
@ChannelHandler.Sharable
public class WebSocketIndexPageHandler extends SimpleChannelInboundHandler<FullHttpRequest> {

    @Value("${netty.websocket.path}")
    private String websocketPath;

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, FullHttpRequest req) throws Exception {
        log.info("========== HTTP 请求 ==========");
        log.info("请求 URI: {}", req.uri());
        log.info("请求方法: {}", req.method());
        String uri = req.uri();

        if (uri.equals("/") || uri.equals("/index.html")) {
            String html = getWebSocketIndexPage();
            DefaultFullHttpResponse response =
                new DefaultFullHttpResponse(
                    req.protocolVersion(),
                    HttpResponseStatus.OK);
            response.content().writeBytes(html.getBytes());
            response.headers().set("Content-Type", "text/html; charset=utf-8");
            addCorsHeaders(response);
            ctx.writeAndFlush(response);
        } else {
            // Not handled, pass to next handler
            ctx.fireChannelRead(req.retain());
        }
    }

    private void addCorsHeaders(DefaultFullHttpResponse response) {
        response.headers().set("Access-Control-Allow-Origin", "*");
        response.headers().set("Access-Control-Allow-Methods", "GET, POST, OPTIONS");
        response.headers().set("Access-Control-Allow-Headers", "*");
        response.headers().set("Access-Control-Max-Age", "86400");
    }

    private String getWebSocketIndexPage() {
        return "<!DOCTYPE html>\n" +
                "<html>\n" +
                "<head>\n" +
                "    <meta charset=\"UTF-8\">\n" +
                "    <title>MeChat WebSocket</title>\n" +
                "</head>\n" +
                "<body>\n" +
                "    <h1>MeChat WebSocket Server</h1>\n" +
                "    <p>连接地址: ws://localhost:8081/ws</p>\n" +
                "</body>\n" +
                "</html>";
    }
}
