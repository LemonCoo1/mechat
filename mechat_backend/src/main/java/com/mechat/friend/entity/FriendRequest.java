package com.mechat.friend.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 好友请求实体
 * <p>记录用户之间的好友请求</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("friend_request")
public class FriendRequest implements Serializable {

    /**
     * 请求ID（主键）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 发起请求的用户ID
     */
    private Long fromUserId;

    /**
     * 目标用户ID
     */
    private Long toUserId;

    /**
     * 验证消息
     */
    private String message;

    /**
     * 请求状态（0:待处理 1:已接受 2:已拒绝）
     */
    private Integer status;

    /**
     * 处理时间
     */
    private LocalDateTime handleTime;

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
}
