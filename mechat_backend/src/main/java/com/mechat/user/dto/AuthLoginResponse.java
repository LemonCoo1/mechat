package com.mechat.user.dto;

import com.mechat.user.entity.User;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

/**
 * 登录响应DTO
 * <p>登录成功后返回的数据格式</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AuthLoginResponse {

    /**
     * 访问Token
     */
    private String token;

    /**
     * 用户信息
     */
    private User user;
}
