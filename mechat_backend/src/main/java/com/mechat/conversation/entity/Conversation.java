package com.mechat.conversation.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 会话实体类
 * 
 * <p>会话表用于存储用户的聊天会话列表，支持单聊和群聊。
 * 每个用户都有独立的会话记录，通过user_id区分。</p>
 * 
 * <h3>会话ID生成规则：</h3>
 * <ul>
 *   <li>单聊: "1_" + min(userId, targetId) + "_" + max(userId, targetId)</li>
 *   <li>群聊: "2_" + groupId</li>
 * </ul>
 * 
 * <h3>会话类型：</h3>
 * <ul>
 *   <li>1: 单聊</li>
 *   <li>2: 群聊</li>
 * </ul>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("conversation")
public class Conversation implements Serializable {

    private static final long serialVersionUID = 1L;

    /**
     * 主键ID（自增）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 会话ID（业务主键）
     * 格式：
     * - 单聊: "1_" + min(userId, targetId) + "_" + max(userId, targetId)
     * - 群聊: "2_" + groupId
     */
    private String conversationId;

    /**
     * 会话所属用户ID
     * 每个用户都有独立的会话记录
     */
    private Long userId;

    /**
     * 会话类型
     * 1: 单聊
     * 2: 群聊
     */
    private Integer conversationType;

    /**
     * 目标ID
     * - 单聊: 好友的用户ID
     * - 群聊: 群组ID
     */
    private Long targetId;

    /**
     * 最后一条消息ID
     */
    private Long lastMessageId;

    /**
     * 最后一条消息内容（JSON格式）
     * 存储消息的详细内容，支持多种消息类型
     */
    private String lastMessageContent;

    /**
     * 最后一条消息类型
     * 1: 文本
     * 2: 图片
     * 3: 语音
     * 4: 视频
     * 5: 文件
     * 6: 位置
     */
    private Integer lastMessageType;

    /**
     * 最后一条消息时间
     */
    private LocalDateTime lastMessageTime;

    /**
     * 最后一条消息发送者ID
     */
    private Long lastMessageSenderId;

    /**
     * 未读消息数量
     */
    private Integer unreadCount;

    /**
     * 是否置顶
     * 0: 否
     * 1: 是
     */
    private Integer isTop;

    /**
     * 是否免打扰
     * 0: 否
     * 1: 是
     */
    private Integer isMute;

    /**
     * 是否隐藏
     * 0: 否
     * 1: 是（隐藏的会话不在列表显示）
     */
    private Integer isHidden;

    /**
     * 创建时间
     */
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;

    /**
     * 更新时间
     */
    @TableField(fill = FieldFill.INSERT_UPDATE)
    private LocalDateTime updatedAt;

    /**
     * 会话类型常量 - 单聊
     */
    public static final int TYPE_PRIVATE = 1;

    /**
     * 会话类型常量 - 群聊
     */
    public static final int TYPE_GROUP = 2;

    /**
     * 生成会话ID
     * 
     * @param type 会话类型（1单聊，2群聊）
     * @param userId1 用户ID1（单聊时使用）
     * @param userId2 用户ID2（单聊时使用）
     * @param groupId 群组ID（群聊时使用）
     * @return 会话ID字符串
     */
    public static String generateConversationId(int type, Long userId1, Long userId2, Long groupId) {
        if (type == TYPE_PRIVATE) {
            // 单聊：确保ID有序，便于查询和去重
            long minId = Math.min(userId1, userId2);
            long maxId = Math.max(userId1, userId2);
            return "1_" + minId + "_" + maxId;
        } else {
            // 群聊
            return "2_" + groupId;
        }
    }

    /**
     * 判断是否为置顶状态
     */
    public boolean isTop() {
        return this.isTop != null && this.isTop == 1;
    }

    /**
     * 判断是否为免打扰状态
     */
    public boolean isMute() {
        return this.isMute != null && this.isMute == 1;
    }

    /**
     * 判断是否为隐藏状态
     */
    public boolean isHidden() {
        return this.isHidden != null && this.isHidden == 1;
    }

    /**
     * 判断是否有未读消息
     */
    public boolean hasUnread() {
        return this.unreadCount != null && this.unreadCount > 0;
    }
}
