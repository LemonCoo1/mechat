package com.mechat.user.entity;

import com.baomidou.mybatisplus.annotation.*;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.io.Serializable;
import java.time.LocalDateTime;

/**
 * 用户认证实体
 * <p>存储用户的登录信息，支持多种登录方式</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@TableName("user_auth")
public class UserAuth implements Serializable {

    /**
     * 认证ID（主键）
     */
    @TableId(type = IdType.AUTO)
    private Long id;

    /**
     * 用户ID
     */
    private Long userId;

    /**
     * 认证类型（phone:手机号 wx:微信 qq:QQ）
     */
    private String authType;

    /**
     * 第三方开放ID（微信openid、QQ openid等）
     */
    private String openId;

    /**
     * 联合ID（QQ互联、微信开放平台等）
     */
    private String unionId;

    /**
     * 访问Token
     */
    private String accessToken;

    /**
     * Token过期时间
     */
    private LocalDateTime expiresAt;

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
