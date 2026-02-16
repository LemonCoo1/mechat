package com.mechat.conversation.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * 会话列表DTO
 * 
 * <p>用于会话列表展示，包含目标用户/群组的详细信息</p>
 * 
 * <h3>使用场景：</h3>
 * <ul>
 *   <li>会话列表页面展示</li>
 *   <li>包含目标对象的名称、头像等信息</li>
 *   <li>支持单聊和群聊两种类型</li>
 * </ul>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ConversationListDto {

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
     * 目标名称
     * - 单聊：好友昵称或备注
     * - 群聊：群名称
     */
    private String targetName;

    /**
     * 目标头像URL
     * - 单聊：好友头像
     * - 群聊：群头像
     */
    private String targetAvatar;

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
    private LastMessageInfo lastMessage;

    /**
     * 会话更新时间（用于排序）
     */
    private LocalDateTime updatedAt;

    /**
     * 最后消息信息
     */
    @Data
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class LastMessageInfo {
        
        /**
         * 消息ID
         */
        private Long msgId;

        /**
         * 消息内容（JSON格式）
         * 根据msgType解析不同类型的消息内容
         */
        private String content;

        /**
         * 消息类型
         * 1: 文本
         * 2: 图片
         * 3: 语音
         * 4: 视频
         * 5: 文件
         * 6: 位置
         */
        private Integer msgType;

        /**
         * 消息发送时间
         */
        private LocalDateTime sendTime;

        /**
         * 消息发送者ID
         */
        private Long senderId;

        /**
         * 消息发送者名称（用于群聊显示）
         */
        private String senderName;

        /**
         * 获取消息预览文本
         * 
         * <p>根据消息类型返回不同的预览文本：</p>
         * <ul>
         *   <li>文本：直接返回内容</li>
         *   <li>图片：[图片]</li>
         *   <li>语音：[语音]</li>
         *   <li>视频：[视频]</li>
         *   <li>文件：[文件]</li>
         *   <li>位置：[位置]</li>
         * </ul>
         * 
         * @return 消息预览文本
         */
        public String getPreviewText() {
            if (msgType == null) {
                return "";
            }
            
            switch (msgType) {
                case 1: // 文本
                    // 尝试从JSON中提取文本内容
                    if (content != null && content.contains("text")) {
                        try {
                            // 简单提取文本内容（实际应该用JSON解析）
                            int start = content.indexOf("\"text\":\"") + 8;
                            int end = content.indexOf("\"", start);
                            if (start > 7 && end > start) {
                                return content.substring(start, end);
                            }
                        } catch (Exception e) {
                            // 解析失败，返回默认文本
                        }
                    }
                    return content != null ? content : "";
                    
                case 2: // 图片
                    return "[图片]";
                    
                case 3: // 语音
                    return "[语音]";
                    
                case 4: // 视频
                    return "[视频]";
                    
                case 5: // 文件
                    return "[文件]";
                    
                case 6: // 位置
                    return "[位置]";
                    
                default:
                    return "[消息]";
            }
        }
    }

    /**
     * 判断是否有未读消息
     */
    public boolean hasUnread() {
        return unreadCount != null && unreadCount > 0;
    }

    /**
     * 判断是否为置顶会话
     */
    public boolean isTopConversation() {
        return isTop != null && isTop;
    }

    /**
     * 判断是否为免打扰会话
     */
    public boolean isMuteConversation() {
        return isMute != null && isMute;
    }
}
