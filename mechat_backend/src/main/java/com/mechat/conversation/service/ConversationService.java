package com.mechat.conversation.service;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.baomidou.mybatisplus.core.conditions.update.LambdaUpdateWrapper;
import com.mechat.conversation.dto.ConversationListDto;
import com.mechat.conversation.entity.Conversation;
import com.mechat.conversation.repository.ConversationMapper;
import com.mechat.friend.entity.Friendship;
import com.mechat.friend.repository.FriendshipMapper;
import com.mechat.group.entity.ChatGroup;
import com.mechat.group.repository.ChatGroupMapper;
import com.mechat.user.entity.User;
import com.mechat.user.repository.UserMapper;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.stream.Collectors;

/**
 * 会话业务逻辑层
 * 
 * <p>提供会话管理的核心业务功能，使用 MyBatis-Plus 优化数据库查询</p>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class ConversationService {

    private final ConversationMapper conversationMapper;
    private final UserMapper userMapper;
    private final FriendshipMapper friendshipMapper;
    private final ChatGroupMapper chatGroupMapper;

    /**
     * 获取或创建会话
     */
    @Transactional(rollbackFor = Exception.class)
    public Conversation getOrCreateConversation(Long userId, Long targetId, Integer conversationType) {
        String conversationId = generateConversationId(userId, targetId, conversationType);
        
        // 使用 MyBatis-Plus LambdaQueryWrapper 查询
        Conversation conversation = selectByUserIdAndConversationId(userId, conversationId);
        
        if (conversation != null) {
            if (conversation.isHidden()) {
                updateHidden(userId, conversationId, 0);
                conversation.setIsHidden(0);
            }
            return conversation;
        }
        
        conversation = Conversation.builder()
                .conversationId(conversationId)
                .userId(userId)
                .conversationType(conversationType)
                .targetId(targetId)
                .unreadCount(0)
                .isTop(0)
                .isMute(0)
                .isHidden(0)
                .build();
        
        conversationMapper.insert(conversation);
        log.info("创建新会话: userId={}, conversationId={}, type={}", userId, conversationId, conversationType);
        
        return conversation;
    }

    /**
     * 获取用户的会话列表
     */
    public List<ConversationListDto> getConversationList(Long userId) {
        // 使用 MyBatis-Plus 查询
        LambdaQueryWrapper<Conversation> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getIsHidden, 0)
                .orderByDesc(Conversation::getIsTop)
                .orderByDesc(Conversation::getUpdatedAt);
        
        List<Conversation> conversations = conversationMapper.selectList(queryWrapper);
        
        if (conversations.isEmpty()) {
            return new ArrayList<>();
        }
        
        return conversations.stream()
                .map(this::convertToListDto)
                .collect(Collectors.toList());
    }

    /**
     * 更新会话的最后消息信息（发送消息时调用）
     *
     * 如果会话不存在，会自动创建
     */
    @Transactional(rollbackFor = Exception.class)
    public void updateConversationOnSendMessage(
            String conversationId,
            Long messageId,
            String messageContent,
            Integer messageType,
            Long senderId) {

        Conversation conversation = selectByUserIdAndConversationId(senderId, conversationId);

        // 如果会话不存在，自动创建
        if (conversation == null) {
            log.info("发送方会话不存在，自动创建: conversationId={}, senderId={}", conversationId, senderId);

            // 解析 conversationId 获取 targetId
            // 格式: 单聊 "1_id1_id2"，群聊 "2_groupId"
            String[] parts = conversationId.split("_");
            if (parts.length >= 2) {
                Integer type = Integer.parseInt(parts[0]);
                Long targetId;

                if (type == Conversation.TYPE_PRIVATE && parts.length >= 3) {
                    // 单聊: 找出对方的ID
                    Long id1 = Long.parseLong(parts[1]);
                    Long id2 = Long.parseLong(parts[2]);
                    targetId = id1.equals(senderId) ? id2 : id1;
                } else if (type == Conversation.TYPE_GROUP) {
                    // 群聊: targetId 就是 groupId
                    targetId = Long.parseLong(parts[1]);
                } else {
                    log.warn("无法解析会话ID，跳过创建: conversationId={}", conversationId);
                    return;
                }

                // 创建会话
                conversation = Conversation.builder()
                        .conversationId(conversationId)
                        .userId(senderId)
                        .conversationType(type)
                        .targetId(targetId)
                        .unreadCount(0)
                        .isTop(0)
                        .isMute(0)
                        .isHidden(0)
                        .build();

                conversationMapper.insert(conversation);
                log.info("创建发送方会话成功: userId={}, conversationId={}, type={}, targetId={}", 
                        senderId, conversationId, type, targetId);
            } else {
                log.warn("无法解析会话ID，跳过创建: conversationId={}", conversationId);
                return;
            }
        }

        // 使用 MyBatis-Plus updateById 更新
        conversation.setLastMessageId(messageId);
        conversation.setLastMessageContent(messageContent);
        conversation.setLastMessageType(messageType);
        conversation.setLastMessageTime(LocalDateTime.now());
        conversation.setLastMessageSenderId(senderId);

        conversationMapper.updateById(conversation);
        log.debug("更新会话最后消息: conversationId={}, messageId={}", conversationId, messageId);
    }

    /**
     * 更新会话的最后消息信息并增加未读数（接收消息时调用）
     */
    @Transactional(rollbackFor = Exception.class)
    public void updateConversationOnReceiveMessage(
            Long receiverId,
            String conversationId,
            Long messageId,
            String messageContent,
            Integer messageType,
            Long senderId) {
        
        Conversation conversation = getOrCreateConversationByConversationId(
                receiverId, conversationId, messageType);
        
        if (conversation == null) {
            log.warn("无法创建或获取会话: receiverId={}, conversationId={}", receiverId, conversationId);
            return;
        }
        
        // 使用 MyBatis-Plus updateById 更新
        conversation.setLastMessageId(messageId);
        conversation.setLastMessageContent(messageContent);
        conversation.setLastMessageType(messageType);
        conversation.setLastMessageTime(LocalDateTime.now());
        conversation.setLastMessageSenderId(senderId);
        
        conversationMapper.updateById(conversation);
        
        // 使用 MyBatis-Plus 原子增加未读数
        incrementUnreadCount(receiverId, conversationId);
        
        log.debug("更新会话并增加未读: receiverId={}, conversationId={}, messageId={}", 
                receiverId, conversationId, messageId);
    }

    /**
     * 清除会话的未读消息数
     */
    @Transactional(rollbackFor = Exception.class)
    public boolean clearUnreadCount(Long userId, String conversationId) {
        // 使用 MyBatis-Plus LambdaUpdateWrapper
        LambdaUpdateWrapper<Conversation> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId)
                .set(Conversation::getUnreadCount, 0);
        
        int rows = conversationMapper.update(null, updateWrapper);
        boolean success = rows > 0;
        
        if (success) {
            log.info("清除未读消息数: userId={}, conversationId={}", userId, conversationId);
        }
        
        return success;
    }

    /**
     * 设置会话置顶状态
     */
    @Transactional(rollbackFor = Exception.class)
    public boolean setTop(Long userId, String conversationId, Boolean isTop) {
        // 使用 MyBatis-Plus LambdaUpdateWrapper
        LambdaUpdateWrapper<Conversation> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId)
                .set(Conversation::getIsTop, isTop ? 1 : 0);
        
        int rows = conversationMapper.update(null, updateWrapper);
        boolean success = rows > 0;
        
        if (success) {
            log.info("设置会话置顶: userId={}, conversationId={}, isTop={}", userId, conversationId, isTop);
        }
        
        return success;
    }

    /**
     * 设置会话免打扰状态
     */
    @Transactional(rollbackFor = Exception.class)
    public boolean setMute(Long userId, String conversationId, Boolean isMute) {
        // 使用 MyBatis-Plus LambdaUpdateWrapper
        LambdaUpdateWrapper<Conversation> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId)
                .set(Conversation::getIsMute, isMute ? 1 : 0);
        
        int rows = conversationMapper.update(null, updateWrapper);
        boolean success = rows > 0;
        
        if (success) {
            log.info("设置会话免打扰: userId={}, conversationId={}, isMute={}", userId, conversationId, isMute);
        }
        
        return success;
    }

    /**
     * 删除会话
     */
    @Transactional(rollbackFor = Exception.class)
    public boolean deleteConversation(Long userId, String conversationId) {
        // 使用 MyBatis-Plus LambdaQueryWrapper 删除
        LambdaQueryWrapper<Conversation> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId);
        
        int rows = conversationMapper.delete(queryWrapper);
        boolean success = rows > 0;
        
        if (success) {
            log.info("删除会话: userId={}, conversationId={}", userId, conversationId);
        }
        
        return success;
    }

    /**
     * 获取用户所有会话的总未读消息数
     */
    public int getTotalUnreadCount(Long userId) {
        // 使用 MyBatis-Plus LambdaQueryWrapper 查询总和
        LambdaQueryWrapper<Conversation> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getIsHidden, 0)
                .select(Conversation::getUnreadCount);
        
        List<Conversation> conversations = conversationMapper.selectList(queryWrapper);
        
        return conversations.stream()
                .mapToInt(c -> c.getUnreadCount() != null ? c.getUnreadCount() : 0)
                .sum();
    }

    // ==================== 私有辅助方法 ====================

    /**
     * 根据用户ID和会话ID查询会话（使用 MyBatis-Plus）
     */
    private Conversation selectByUserIdAndConversationId(Long userId, String conversationId) {
        LambdaQueryWrapper<Conversation> queryWrapper = new LambdaQueryWrapper<>();
        queryWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId);
        return conversationMapper.selectOne(queryWrapper);
    }

    /**
     * 更新隐藏状态（使用 MyBatis-Plus）
     */
    private void updateHidden(Long userId, String conversationId, Integer isHidden) {
        LambdaUpdateWrapper<Conversation> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId)
                .set(Conversation::getIsHidden, isHidden);
        conversationMapper.update(null, updateWrapper);
    }

    /**
     * 原子增加未读数（使用 MyBatis-Plus）
     * 注：由于需要 +1 操作，保留 XML 中的自定义 SQL 或使用 setSql
     */
    private void incrementUnreadCount(Long userId, String conversationId) {
        LambdaUpdateWrapper<Conversation> updateWrapper = new LambdaUpdateWrapper<>();
        updateWrapper.eq(Conversation::getUserId, userId)
                .eq(Conversation::getConversationId, conversationId)
                .setSql("unread_count = unread_count + 1");
        conversationMapper.update(null, updateWrapper);
    }

    /**
     * 生成会话ID
     */
    private String generateConversationId(Long userId, Long targetId, Integer conversationType) {
        return Conversation.generateConversationId(conversationType, userId, targetId, targetId);
    }

    /**
     * 根据会话ID获取或创建会话
     */
    private Conversation getOrCreateConversationByConversationId(
            Long userId, String conversationId, Integer messageType) {
        
        Conversation conversation = selectByUserIdAndConversationId(userId, conversationId);
        
        if (conversation != null) {
            if (conversation.isHidden()) {
                updateHidden(userId, conversationId, 0);
                conversation.setIsHidden(0);
            }
            return conversation;
        }
        
        String[] parts = conversationId.split("_");
        if (parts.length < 2) {
            log.error("无效的会话ID格式: {}", conversationId);
            return null;
        }
        
        int type = Integer.parseInt(parts[0]);
        Long targetId;
        
        if (type == Conversation.TYPE_PRIVATE) {
            Long id1 = Long.parseLong(parts[1]);
            Long id2 = Long.parseLong(parts[2]);
            targetId = id1.equals(userId) ? id2 : id1;
        } else {
            targetId = Long.parseLong(parts[1]);
        }
        
        return getOrCreateConversation(userId, targetId, type);
    }

    /**
     * 将Conversation实体转换为ConversationListDto
     */
    private ConversationListDto convertToListDto(Conversation conversation) {
        ConversationListDto dto = ConversationListDto.builder()
                .id(conversation.getId())
                .conversationId(conversation.getConversationId())
                .conversationType(conversation.getConversationType())
                .targetId(conversation.getTargetId())
                .unreadCount(conversation.getUnreadCount())
                .isTop(conversation.isTop())
                .isMute(conversation.isMute())
                .updatedAt(conversation.getUpdatedAt())
                .build();
        
        if (conversation.getConversationType() == Conversation.TYPE_PRIVATE) {
            User targetUser = userMapper.selectById(conversation.getTargetId());
            if (targetUser != null) {
                Friendship friendship = friendshipMapper.findByUserIdAndFriendId(
                        conversation.getUserId(), conversation.getTargetId());
                
                dto.setTargetName(friendship != null && friendship.getRemark() != null 
                        ? friendship.getRemark() 
                        : targetUser.getNickname());
                dto.setTargetAvatar(targetUser.getAvatar());
            }
        } else {
            ChatGroup group = chatGroupMapper.selectById(conversation.getTargetId());
            if (group != null) {
                dto.setTargetName(group.getGroupName());
                dto.setTargetAvatar(group.getGroupAvatar());
            }
        }
        
        if (conversation.getLastMessageId() != null) {
            ConversationListDto.LastMessageInfo lastMessage = ConversationListDto.LastMessageInfo.builder()
                    .msgId(conversation.getLastMessageId())
                    .content(conversation.getLastMessageContent())
                    .msgType(conversation.getLastMessageType())
                    .sendTime(conversation.getLastMessageTime())
                    .senderId(conversation.getLastMessageSenderId())
                    .build();
            
            if (conversation.getConversationType() == Conversation.TYPE_GROUP 
                    && conversation.getLastMessageSenderId() != null) {
                User sender = userMapper.selectById(conversation.getLastMessageSenderId());
                if (sender != null) {
                    lastMessage.setSenderName(sender.getNickname());
                }
            }
            
            dto.setLastMessage(lastMessage);
        }
        
        return dto;
    }
}
