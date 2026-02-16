package com.mechat.websocket.config;

import com.mechat.websocket.handler.*;
import io.netty.channel.ChannelInitializer;
import io.netty.channel.ChannelPipeline;
import io.netty.channel.socket.nio.NioSocketChannel;
import io.netty.handler.codec.http.HttpObjectAggregator;
import io.netty.handler.codec.http.HttpServerCodec;
import io.netty.handler.codec.http.websocketx.WebSocketServerProtocolHandler;
import io.netty.handler.timeout.IdleStateHandler;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

@Component
public class WebSocketChannelInitializer extends ChannelInitializer<NioSocketChannel> {

    @Value("${netty.websocket.path}")
    private String path;

    @Value("${netty.websocket.max-frame-size}")
    private int maxFrameSize;

    @Value("${netty.websocket.heartbeat.interval}")
    private int heartbeatInterval;

    @Value("${netty.websocket.heartbeat.timeout}")
    private int heartbeatTimeout;

    @Autowired
    private WebSocketIndexPageHandler webSocketIndexPageHandler;

    @Autowired
    private AuthHandler authHandler;

    @Autowired
    private HeartbeatHandler heartbeatHandler;

    @Autowired
    private ConnectionHandler connectionHandler;

    @Autowired
    private JsonWebSocketHandler jsonWebSocketHandler;

    @Autowired
    private CorsHandler corsHandler;

    @Autowired
    private WebSocketUpgradeHandler upgradeHandler;

    @Override
    protected void initChannel(NioSocketChannel ch) {
        ChannelPipeline pipeline = ch.pipeline();

        pipeline.addLast(new HttpServerCodec());
        pipeline.addLast(new HttpObjectAggregator(maxFrameSize));
        pipeline.addLast("cors", corsHandler);  // 恢复 CORS 处理
        pipeline.addLast("indexPage", webSocketIndexPageHandler);
        pipeline.addLast(new WebSocketServerProtocolHandler(path, null, true));
        pipeline.addLast(upgradeHandler);  // 监控协议升级

        // 心跳检测: 只检测读超时，由客户端主动发送 ping
        // readerIdleTime: 超时时间(秒), writerIdleTime: 0(不检测), allIdleTime: 0
        pipeline.addLast(new IdleStateHandler(heartbeatTimeout, 0, 0));

        pipeline.addLast(authHandler);
        pipeline.addLast(heartbeatHandler);
        pipeline.addLast(connectionHandler);
        pipeline.addLast(jsonWebSocketHandler);
    }
}
