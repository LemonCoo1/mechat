package com.mechat.websocket.config;

import com.corundumstudio.socketio.SocketIOServer;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.boot.CommandLineRunner;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Lazy;

import javax.annotation.PreDestroy;

@Slf4j
@Configuration
public class SocketIOServerRunner {

    private final SocketIOServer socketIOServer;

    public SocketIOServerRunner(@Lazy SocketIOServer socketIOServer) {
        this.socketIOServer = socketIOServer;
    }

    @Bean
    public CommandLineRunner startSocketIOServer() {
        return args -> {
            socketIOServer.start();
            log.info("Socket.IO server started on {}:{}", 
                    socketIOServer.getConfiguration().getHostname(),
                    socketIOServer.getConfiguration().getPort());
        };
    }

    @PreDestroy
    public void stopServer() {
        if (socketIOServer != null) {
            log.info("Stopping Socket.IO server...");
            socketIOServer.stop();
            log.info("Socket.IO server stopped");
        }
    }
}
