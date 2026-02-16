package com.mechat.websocket.handler;

import com.corundumstudio.socketio.AckRequest;
import com.corundumstudio.socketio.SocketIOClient;
import com.corundumstudio.socketio.SocketIONamespace;
import com.corundumstudio.socketio.annotation.OnConnect;
import com.corundumstudio.socketio.annotation.OnDisconnect;
import com.corundumstudio.socketio.annotation.OnEvent;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.mechat.common.util.JwtUtil;
import com.mechat.conversation.entity.Conversation;
import com.mechat.conversation.service.ConversationService;
import com.mechat.message.entity.ChatMessage;
import com.mechat.message.entity.GroupMessage;
import com.mechat.message.service.MessageService;
import com.mechat.user.entity.User;
import com.mechat.user.repository.UserMapper;
import com.mechat.websocket.manager.SocketIOConnectionManager;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.amqp.rabbit.core.RabbitTemplate;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.Set;

/**
 * Socket.IO 命名空间处理器
 * <p>处理WebSocket连接和消息事件</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class SocketIONamespaceHandler {

    /**
     * JWT工具类
     */
    private final JwtUtil jwtUtil;

    /**
     * WebSocket连接管理器
     */
    private final SocketIOConnectionManager connectionManager;

    /**
     * 消息服务
     */
    private final MessageService messageService;

    /**
     * 会话服务
     */
    private final ConversationService conversationService;

    /**
     * 用户数据访问
     */
    private final UserMapper userMapper;

    /**
     * RabbitMQ模板（用于离线消息推送）
     */
    private final RabbitTemplate rabbitTemplate;

    /**
     * JSON对象映射器
     */
    private final ObjectMapper objectMapper = new ObjectMapper();

    /**
     * 客户端连接事件
     *
     * @param client Socket.IO客户端
     */
    @OnConnect
    public void onConnect(SocketIOClient client) {
        String token = client.getHandshakeData().getSingleUrlParam("token");
        Long userId = null;

        if (token != null) {
            try {
                userId = jwtUtil.getUserIdFromToken(token);
            } catch (Exception e) {
                log.error("获取 userId 失败", e);
            }
        }

        if (userId != null) {
            connectionManager.online(userId, client);
            client.set("userId", userId);
            log.info("Socket.IO 客户端连接: sessionId={}, userId={}", client.getSessionId(), userId);
        } else {
            log.warn("Socket.IO 客户端连接但无法获取 userId: sessionId={}", client.getSessionId());
        }
    }

    /**
     * 客户端断开连接事件
     *
     * @param client Socket.IO客户端
     */
    @OnDisconnect
    public void onDisconnect(SocketIOClient client) {
        Long userId = client.get("userId");
        if (userId != null) {
            connectionManager.offline(userId);
            log.info("Socket.IO 客户端断开: sessionId={}, userId={}", client.getSessionId(), userId);
        }
    }

    /**
     * 处理私聊消息
     *
     * 消息处理流程：
     * <ol>
     *   <li>保存消息到数据库</li>
     *   <li>创建/更新发送方的会话</li>
     *   <li>创建/更新接收方的会话（增加未读数）</li>
     *   <li>通过WebSocket推送给接收方</li>
     *   <li>发送ACK确认给发送方</li>
     * </ol>
     *
     * @param client Socket.IO客户端
     * @param data 消息数据
     * @param ackRequest ACK确认请求
     */
    @OnEvent("private_message")
    public void onPrivateMessage(SocketIOClient client, JsonNode data, AckRequest ackRequest) {
        try {
            Long fromUserId = client.get("userId");
            Long toUserId = data.has("toUserId") ? data.get("toUserId").asLong() : 0L;
            long msgId = System.currentTimeMillis();

            String content = data.has("content") ? data.get("content").toString() : "{}";
            Integer msgType = data.has("msgType") ? data.get("msgType").asInt() : 1;

            // 生成会话ID（格式: "1_minId_maxId"）
            String conversationId = Conversation.generateConversationId(
                    Conversation.TYPE_PRIVATE, fromUserId, toUserId, toUserId);

            // 保存消息（不再使用硬编码的 conversationId=0L）
            // 消息通过 fromUserId 和 toUserId 关联，conversationId 保留为 0 或不使用
            ChatMessage message = ChatMessage.builder()
                    .msgId(msgId)
                    .conversationId(0L) // 保留字段，查询时通过 fromUserId/toUserId 查询
                    .fromUserId(fromUserId)
                    .toUserId(toUserId)
                    .msgType(msgType)
                    .content(content)
                    .status(1)
                    .seqId(0L) // 消息序列号，初始为0
                    .build();

            messageService.saveChatMessage(message);

            // 创建/更新发送方的会话（首次发消息时会自动创建）
            conversationService.updateConversationOnSendMessage(
                    conversationId, msgId, content, msgType, fromUserId);

            // 创建/更新接收方的会话（增加未读数，首次接收时会自动创建）
            conversationService.updateConversationOnReceiveMessage(
                    toUserId, conversationId, msgId, content, msgType, fromUserId);

            // 构造推送给接收方的消息数据（包含 fromUserId）
            com.fasterxml.jackson.databind.node.ObjectNode pushData = data.deepCopy();
            pushData.put("fromUserId", fromUserId);
            pushData.put("msgId", msgId);

            // 推送消息给接收方
            connectionManager.sendToUser(toUserId, "private_message", pushData);

            // 发送ACK确认
            if (ackRequest.isAckRequested()) {
                ackRequest.sendAckData(msgId, 1);
            }

            log.info("私聊消息处理成功: from={}, to={}, msgId={}, conversationId={}",
                    fromUserId, toUserId, msgId, conversationId);
        } catch (Exception e) {
            log.error("处理私聊消息失败", e);
        }
    }

    /**
     * 处理群聊消息
     *
     * 消息处理流程：
     * <ol>
     *   <li>保存消息到数据库</li>
     *   <li>更新发送方的会话</li>
     *   <li>更新所有群成员的会话（增加未读数）</li>
     *   <li>通过WebSocket推送给在线群成员</li>
     *   <li>离线消息推送到RabbitMQ</li>
     *   <li>发送ACK确认给发送方</li>
     * </ol>
     *
     * @param client Socket.IO客户端
     * @param data 消息数据
     * @param ackRequest ACK确认请求
     */
    @OnEvent("group_message")
    public void onGroupMessage(SocketIOClient client, JsonNode data, AckRequest ackRequest) {
        try {
            Long fromUserId = client.get("userId");
            Long groupId = data.has("groupId") ? data.get("groupId").asLong() : 0L;
            long msgId = System.currentTimeMillis();

            String content = data.has("content") ? data.get("content").toString() : "{}";
            Integer msgType = data.has("msgType") ? data.get("msgType").asInt() : 1;

            // 获取发送者昵称
            User sender = userMapper.selectById(fromUserId);
            String fromNickname = sender != null ? sender.getNickname() : "用户";

            // 生成会话ID
            String conversationId = Conversation.generateConversationId(
                    Conversation.TYPE_GROUP, fromUserId, fromUserId, groupId);

            // 保存消息
            GroupMessage message = GroupMessage.builder()
                    .msgId(msgId)
                    .groupId(groupId)
                    .fromUserId(fromUserId)
                    .msgType(msgType)
                    .content(content)
                    .status(1)
                    .build();

            messageService.saveGroupMessage(message);

            // 更新发送方的会话
            conversationService.updateConversationOnSendMessage(
                    conversationId, msgId, content, msgType, fromUserId);

            // 更新所有群成员的会话
            Set<Long> memberIds = connectionManager.getGroupMembers(groupId);
            for (Long memberId : memberIds) {
                if (memberId.equals(fromUserId)) continue;

                // 更新接收方的会话（增加未读数）
                conversationService.updateConversationOnReceiveMessage(
                        memberId, conversationId, msgId, content, msgType, fromUserId);

                // 离线消息推送到RabbitMQ
                if (connectionManager.getClient(memberId) == null) {
                    rabbitTemplate.convertAndSend("msg.offline", String.valueOf(memberId), data.toString());
                }
            }

            // 构造推送数据，添加发送者信息
            com.fasterxml.jackson.databind.node.ObjectNode pushData = data.deepCopy();
            pushData.put("fromUserId", fromUserId);
            pushData.put("fromNickname", fromNickname);
            pushData.put("msgId", msgId);

            // 推送消息给群组房间
            client.getNamespace().getRoomOperations("group:" + groupId).sendEvent("group_message", pushData);

            // 发送ACK确认
            if (ackRequest.isAckRequested()) {
                ackRequest.sendAckData(msgId, 1);
            }

            log.info("群聊消息处理成功: from={}, groupId={}, msgId={}", fromUserId, groupId, msgId);
        } catch (Exception e) {
            log.error("处理群聊消息失败", e);
        }
    }

    /**
     * 处理加入群组事件
     *
     * @param client Socket.IO客户端
     * @param data 事件数据
     */
    @OnEvent("join_group")
    public void onJoinGroup(SocketIOClient client, JsonNode data) {
        try {
            Long userId = client.get("userId");
            Long groupId = data.has("groupId") ? data.get("groupId").asLong() : 0L;

            client.joinRoom("group:" + groupId);
            log.info("用户加入群组: userId={}, groupId={}", userId, groupId);
        } catch (Exception e) {
            log.error("加入群组失败", e);
        }
    }

    /**
     * 处理离开群组事件
     *
     * @param client Socket.IO客户端
     * @param data 事件数据
     */
    @OnEvent("leave_group")
    public void onLeaveGroup(SocketIOClient client, JsonNode data) {
        try {
            Long userId = client.get("userId");
            Long groupId = data.has("groupId") ? data.get("groupId").asLong() : 0L;

            client.leaveRoom("group:" + groupId);
            log.info("用户离开群组: userId={}, groupId={}", userId, groupId);
        } catch (Exception e) {
            log.error("离开群组失败", e);
        }
    }

    /**
     * 处理正在输入状态事件
     *
     * @param client Socket.IO客户端
     * @param data 事件数据
     */
    @OnEvent("typing")
    public void onTyping(SocketIOClient client, JsonNode data) {
        try {
            Long userId = client.get("userId");
            Long toUserId = data.has("toUserId") ? data.get("toUserId").asLong() : 0L;
            boolean isTyping = data.has("isTyping") ? data.get("isTyping").asBoolean() : false;

            connectionManager.sendToUser(toUserId, "typing", data);
        } catch (Exception e) {
            log.error("处理正在输入状态失败", e);
        }
    }
}
