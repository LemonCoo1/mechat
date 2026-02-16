package com.mechat.message.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 群聊消息实体
 * <p>存储群组内的聊天消息记录</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("group_message")
public class GroupMessage implements Serializable {

    /**
     * 消息ID（主键）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 业务消息ID（雪花算法生成）
     */
    private Long msgId;

    /**
     * 群组ID
     */
    private Long groupId;

    /**
     * 发送者用户ID
     */
    private Long fromUserId;

    /**
     * 消息类型（1:文本 2:图片 3:语音 4:视频 5:文件 6:位置）
     */
    private Integer msgType;

    /**
     * 消息内容
     */
    private String content;

    /**
     * 扩展信息（JSON格式）
     */
    private String extra;

    /**
     * 消息状态（0:已删除 1:正常）
     */
    private Integer status;

    /**
     * 消息序列ID
     */
    private Long seqId;

    /**
     * 发送时间
     */
    private LocalDateTime sendTime;

    /**
     * 创建时间
     */
    @TableField(fill = FieldFill.INSERT)
    private LocalDateTime createdAt;
}
