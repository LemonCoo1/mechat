package com.mechat.conversation.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 会话基础DTO
 * 
 * <p>用于会话的基本信息传输</p>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ConversationDto {

    /**
     * 会话记录ID
     */
    private Long id;

    /**
     * 会话ID（业务主键）
     */
    private String conversationId;

    /**
     * 会话类型（1单聊，2群聊）
     */
    private Integer conversationType;

    /**
     * 目标ID（好友ID或群ID）
     */
    private Long targetId;

    /**
     * 未读消息数
     */
    private Integer unreadCount;

    /**
     * 是否置顶
     */
    private Boolean isTop;

    /**
     * 是否免打扰
     */
    private Boolean isMute;

    /**
     * 最后消息信息
     */
    private LastMessageDto lastMessage;

    /**
     * 更新时间
     */
    private LocalDateTime updatedAt;

    /**
     * 最后消息DTO
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class LastMessageDto {
        
        /**
         * 消息ID
         */
        private Long msgId;

        /**
         * 消息内容（JSON格式）
         */
        private String content;

        /**
         * 消息类型
         */
        private Integer msgType;

        /**
         * 发送时间
         */
        private LocalDateTime sendTime;

        /**
         * 发送者ID
         */
        private Long senderId;
    }
}
