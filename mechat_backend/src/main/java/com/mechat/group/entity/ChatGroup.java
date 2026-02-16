package com.mechat.group.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 群组实体
 * <p>存储聊天群组的基本信息</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("chat_group")
public class ChatGroup implements Serializable {

    /**
     * 群组ID（主键）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 群组编号
     */
    private String groupNo;

    /**
     * 群组名称
     */
    private String groupName;

    /**
     * 群组头像
     */
    private String groupAvatar;

    /**
     * 群主用户ID
     */
    private Long ownerId;

    /**
     * 群组类型（1:普通群 2:企业群）
     */
    private Integer groupType;

    /**
     * 最大成员数量
     */
    private Integer maxMembers;

    /**
     * 当前成员数量
     */
    private Integer memberCount;

    /**
     * 群组介绍
     */
    private String introduction;

    /**
     * 群公告
     */
    private String announcement;

    /**
     * 加群方式（1:直接加 2:邀请加 3:需要审批）
     */
    private Integer joinType;

    /**
     * 入群邀请确认（0:不需要 1:需要）
     */
    private Integer inviteConfirm;

    /**
     * 全员禁言（0:否 1:是）
     */
    private Integer muteAll;

    /**
     * 群组状态（0:已解散 1:正常）
     */
    private Integer status;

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
