package com.mechat.websocket.handler;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mechat.message.entity.ChatMessage;
import com.mechat.message.entity.GroupMessage;
import com.mechat.message.service.MessageService;
import com.mechat.websocket.manager.ConnectionManager;
import com.mechat.websocket.dto.WebSocketMessage;
import io.netty.channel.Channel;
import io.netty.channel.ChannelHandler;
import io.netty.channel.ChannelHandlerContext;
import io.netty.channel.SimpleChannelInboundHandler;
import io.netty.handler.codec.http.websocketx.TextWebSocketFrame;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Set;

@Slf4j
@Component
@ChannelHandler.Sharable
public class JsonWebSocketHandler extends SimpleChannelInboundHandler<TextWebSocketFrame> {

    private final ConnectionManager connectionManager;
    private final MessageService messageService;
    private final RabbitTemplate rabbitTemplate;

    public JsonWebSocketHandler(ConnectionManager connectionManager,
                                MessageService messageService,
                                RabbitTemplate rabbitTemplate) {
        this.connectionManager = connectionManager;
        this.messageService = messageService;
        this.rabbitTemplate = rabbitTemplate;
    }

    private final ObjectMapper objectMapper = new ObjectMapper();

    @Override
    protected void channelRead0(ChannelHandlerContext ctx, TextWebSocketFrame msg) {
        try {
            JsonNode json = objectMapper.readTree(msg.text());
            String type = json.has("type") ? json.get("type").asText() : "";

            switch (type) {
                case "chat":
                    handleChatMessage(ctx, json);
                    break;
                case "group_chat":
                    handleGroupMessage(ctx, json);
                    break;
                case "ack":
                    handleAck(ctx, json);
                    break;
                case "ping":
                    sendPong(ctx);
                    break;
                default:
                    log.warn("未知消息类型: {}", type);
            }
        } catch (Exception e) {
            log.error("JSON消息解析失败: {}", e.getMessage());
        }
    }

    private void handleChatMessage(ChannelHandlerContext ctx, JsonNode json) {
        Long fromUserId = json.has("fromUserId") ? json.get("fromUserId").asLong() : 0L;
        Long toUserId = json.has("toUserId") ? json.get("toUserId").asLong() : 0L;
        long msgId = System.currentTimeMillis();

        String content = json.has("content") ? json.get("content").toString() : "{}";

        ChatMessage message = ChatMessage.builder()
                .msgId(msgId)
                .conversationId(0L)
                .fromUserId(fromUserId)
                .toUserId(toUserId)
                .msgType(1)
                .content(content)
                .status(1)
                .build();

        messageService.saveChatMessage(message);

        Channel toChannel = connectionManager.getChannel(toUserId);
        if (toChannel != null && toChannel.isActive()) {
            toChannel.writeAndFlush(new TextWebSocketFrame(json.toString()));
            sendAck(ctx, fromUserId, msgId, 1);
        } else {
            rabbitTemplate.convertAndSend("msg.offline", String.valueOf(toUserId), json.toString());
        }

        sendAck(ctx, fromUserId, msgId, 0);
    }

    private void handleGroupMessage(ChannelHandlerContext ctx, JsonNode json) {
        Long groupId = json.has("groupId") ? json.get("groupId").asLong() : 0L;
        Long fromUserId = json.has("fromUserId") ? json.get("fromUserId").asLong() : 0L;
        long msgId = System.currentTimeMillis();

        String content = json.has("content") ? json.get("content").toString() : "{}";

        GroupMessage message = GroupMessage.builder()
                .msgId(msgId)
                .groupId(groupId)
                .fromUserId(fromUserId)
                .msgType(1)
                .content(content)
                .status(1)
                .build();

        messageService.saveGroupMessage(message);

        Set<Long> memberIds = connectionManager.getGroupMembers(groupId);
        for (Long memberId : memberIds) {
            if (memberId.equals(fromUserId)) continue;

            Channel memberChannel = connectionManager.getChannel(memberId);
            if (memberChannel != null && memberChannel.isActive()) {
                memberChannel.writeAndFlush(new TextWebSocketFrame(json.toString()));
            } else {
                rabbitTemplate.convertAndSend("msg.offline", String.valueOf(memberId), json.toString());
            }
        }
    }

    private void handleAck(ChannelHandlerContext ctx, JsonNode json) {
        Long userId = json.has("fromUserId") ? json.get("fromUserId").asLong() : 0L;
        Long msgId = json.has("targetMsgId") ? json.get("targetMsgId").asLong() : 0L;
        log.info("消息确认: userId={}, msgId={}", userId, msgId);
    }

    private void sendAck(ChannelHandlerContext ctx, Long userId, Long msgId, int ackType) {
        String ackJson = String.format(
                "{\"type\":\"ack\",\"fromUserId\":%d,\"targetMsgId\":%d,\"ackType\":%d,\"timestamp\":%d}",
                userId, msgId, ackType, System.currentTimeMillis()
        );
        ctx.writeAndFlush(new TextWebSocketFrame(ackJson));
    }

    private void sendPong(ChannelHandlerContext ctx) {
        String pongJson = String.format(
                "{\"type\":\"pong\",\"timestamp\":%d}",
                System.currentTimeMillis()
        );
        ctx.writeAndFlush(new TextWebSocketFrame(pongJson));
    }
}
