package com.mechat.message.service;

import com.mechat.common.util.SnowFlakeGenerator;
import com.mechat.message.entity.ChatMessage;
import com.mechat.message.entity.GroupMessage;
import com.mechat.message.repository.ChatMessageMapper;
import com.mechat.message.repository.GroupMessageMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 消息服务
 * <p>提供消息保存、查询等功能</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class MessageService {

    /**
     * 私聊消息数据访问层
     */
    private final ChatMessageMapper chatMessageMapper;

    /**
     * 群聊消息数据访问层
     */
    private final GroupMessageMapper groupMessageMapper;

    /**
     * 保存私聊消息
     *
     * @param message 消息实体
     */
    public void saveChatMessage(ChatMessage message) {
        message.setMsgId(SnowFlakeGenerator.nextId());
        message.setCreatedAt(LocalDateTime.now());
        chatMessageMapper.insert(message);
        log.debug("保存私聊消息: msgId={}, from={}, to={}",
                message.getMsgId(), message.getFromUserId(), message.getToUserId());
    }

    /**
     * 保存群聊消息
     *
     * @param message 消息实体
     */
    public void saveGroupMessage(GroupMessage message) {
        message.setMsgId(SnowFlakeGenerator.nextId());
        message.setSeqId(SnowFlakeGenerator.nextId());
        message.setCreatedAt(LocalDateTime.now());
        groupMessageMapper.insert(message);
    }

    /**
     * 获取私聊历史消息（根据会话ID）
     *
     * @param conversationId 会话ID
     * @param limit 查询数量限制
     * @return 消息列表
     */
    public List<ChatMessage> getChatHistory(Long conversationId, Integer limit) {
        return chatMessageMapper.findByConversationId(conversationId, limit);
    }

    /**
     * 根据两个用户ID获取私聊历史消息
     *
     * @param userId1 用户ID1
     * @param userId2 用户ID2
     * @param limit 查询数量限制
     * @return 消息列表（按时间倒序）
     */
    public List<ChatMessage> getChatHistoryByUserIds(Long userId1, Long userId2, Integer limit) {
        return chatMessageMapper.findByUserIds(userId1, userId2, limit);
    }

    /**
     * 根据两个用户ID获取指定时间之前的私聊历史消息
     *
     * @param userId1 用户ID1
     * @param userId2 用户ID2
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表（按时间倒序）
     */
    public List<ChatMessage> getChatHistoryByUserIdsBefore(Long userId1, Long userId2,
                                                            LocalDateTime beforeTime, Integer limit) {
        return chatMessageMapper.findByUserIdsBefore(userId1, userId2, beforeTime, limit);
    }

    /**
     * 获取指定时间之前的私聊历史消息
     *
     * @param conversationId 会话ID
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     */
    public List<ChatMessage> getChatHistoryBefore(Long conversationId, LocalDateTime beforeTime, Integer limit) {
        return chatMessageMapper.findByConversationIdBefore(conversationId, beforeTime, limit);
    }

    /**
     * 获取群聊历史消息
     *
     * @param groupId 群组ID
     * @param limit 查询数量限制
     * @return 消息列表
     */
    public List<GroupMessage> getGroupHistory(Long groupId, Integer limit) {
        return groupMessageMapper.findByGroupId(groupId, limit);
    }

    /**
     * 获取指定时间之前的群聊历史消息
     *
     * @param groupId 群组ID
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     */
    public List<GroupMessage> getGroupHistoryBefore(Long groupId, LocalDateTime beforeTime, Integer limit) {
        return groupMessageMapper.findByGroupIdBefore(groupId, beforeTime, limit);
    }

    /**
     * 根据消息ID获取私聊消息
     *
     * @param messageId 消息ID
     * @return 消息详情
     */
    public ChatMessage getChatMessage(Long messageId) {
        return chatMessageMapper.findByMessageId(messageId);
    }

    /**
     * 根据消息ID获取群聊消息
     *
     * @param messageId 消息ID
     * @return 消息详情
     */
    public GroupMessage getGroupMessage(Long messageId) {
        return groupMessageMapper.findByMessageId(messageId);
    }
}
