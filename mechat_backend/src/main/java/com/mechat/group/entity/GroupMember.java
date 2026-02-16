package com.mechat.group.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 群成员实体
 * <p>存储群组成员信息</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("group_member")
public class GroupMember implements Serializable {

    /**
     * 成员ID（主键）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 群组ID
     */
    private Long groupId;

    /**
     * 用户ID
     */
    private Long userId;

    /**
     * 成员角色（1:普通成员 2:管理员 3:群主）
     */
    private Integer role;

    /**
     * 群昵称
     */
    private String nickname;

    /**
     * 加群方式（1:直接加 2:邀请加）
     */
    private Integer joinType;

    /**
     * 邀请人ID
     */
    private Long inviterId;

    /**
     * 加群时间
     */
    private LocalDateTime joinTime;

    /**
     * 禁言标记（0:未禁言 1:已禁言）
     */
    private Integer mute;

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
