package com.mechat.websocket.config;

import com.corundumstudio.socketio.SocketConfig;
import com.corundumstudio.socketio.SocketIOServer;
import com.corundumstudio.socketio.Transport;
import com.corundumstudio.socketio.annotation.SpringAnnotationScanner;
import com.mechat.websocket.handler.SocketIONamespaceHandler;
import com.mechat.websocket.handler.SocketIOAuthHandler;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;

@Slf4j
@org.springframework.context.annotation.Configuration
@RequiredArgsConstructor
public class SocketIOConfig {

    @Value("${socketio.host}")
    private String host;

    @Value("${socketio.port}")
    private int port;

    @Value("${socketio.context-path}")
    private String contextPath;

    @Value("${socketio.origin}")
    private String origin;

    private final SocketIONamespaceHandler namespaceHandler;
    private final SocketIOAuthHandler authHandler;

    @Bean
    public SocketIOServer socketIOServer() {
        log.info("Creating SocketIOServer bean...");
        try {
            SocketConfig socketConfig = new SocketConfig();
            socketConfig.setSoLinger(0);
            socketConfig.setTcpNoDelay(true);

            com.corundumstudio.socketio.Configuration config = new com.corundumstudio.socketio.Configuration();
            config.setHostname(host);
            config.setPort(port);
            config.setContext(contextPath);
            config.setSocketConfig(socketConfig);

            config.setOrigin(origin);
            config.setTransports(Transport.WEBSOCKET, Transport.POLLING);

            config.setAuthorizationListener(authHandler);

            config.setPingInterval(30000);
            config.setPingTimeout(60000);

            config.setBossThreads(1);
            config.setWorkerThreads(Runtime.getRuntime().availableProcessors() * 2);

            config.setMaxFramePayloadLength(1024 * 1024 * 10);
            config.setMaxHttpContentLength(1024 * 1024 * 10);

            SocketIOServer server = new SocketIOServer(config);

            server.addNamespace("/chat").addListeners(namespaceHandler);
            log.info("SocketIOServer bean created successfully");
            return server;
        } catch (Exception e) {
            log.error("Failed to create SocketIOServer bean", e);
            throw e;
        }
    }
}
