package com.mechat.user.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.user.entity.User;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

import java.util.List;
import java.util.Set;

@Mapper
public interface UserMapper extends BaseMapper<User> {

    @Select("SELECT id FROM user WHERE username = #{username} AND deleted = 0")
    Long findByUsername(@Param("username") String username);

    @Select("SELECT id FROM user WHERE phone = #{phone} AND deleted = 0")
    Long findByPhone(@Param("phone") String phone);

    @Select("SELECT id FROM user WHERE email = #{email} AND deleted = 0")
    Long findByEmail(@Param("email") String email);

    @Select("SELECT * FROM user WHERE id IN (#{userIds}) AND deleted = 0")
    List<User> findByIds(@Param("userIds") Set<Long> userIds);

    @Select("SELECT * FROM user WHERE (username LIKE CONCAT('%', #{keyword}, '%') OR nickname LIKE CONCAT('%', #{keyword}, '%') OR phone LIKE CONCAT('%', #{keyword}, '%')) AND deleted = 0 LIMIT 20")
    List<User> searchByKeyword(@Param("keyword") String keyword);
}
