package com.mechat.user.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.user.entity.UserAuth;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.Optional;

/**
 * 用户认证数据访问层
 * <p>处理用户认证相关的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface UserAuthMapper extends BaseMapper<UserAuth> {

    /**
     * 查询用户的认证信息
     *
     * @param userId 用户ID
     * @return 认证信息
     */
    @Select("SELECT * FROM user_auth WHERE user_id = #{userId}")
    Optional<UserAuth> findByUserId(@Param("userId") Long userId);

    /**
     * 根据认证类型和开放ID查询认证信息
     *
     * @param authType 认证类型
     * @param openId 第三方开放ID
     * @return 认证信息
     */
    @Select("SELECT * FROM user_auth WHERE auth_type = #{authType} AND open_id = #{openId}")
    Optional<UserAuth> findByAuthTypeAndOpenId(@Param("authType") String authType, @Param("openId") String openId);
}
