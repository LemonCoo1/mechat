package com.mechat.friend.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.friend.entity.Friendship;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Set;

/**
 * 好友关系数据访问层
 * <p>处理好友关系的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface FriendshipMapper extends BaseMapper<Friendship> {

    /**
     * 查询用户的好友ID集合
     *
     * @param userId 用户ID
     * @return 好友ID集合
     */
    @Select("SELECT friend_id FROM friendship WHERE user_id = #{userId} AND is_blacklist = 0")
    Set<Long> findFriendIdsByUserId(@Param("userId") Long userId);

    /**
     * 查询特定好友关系
     *
     * @param userId 用户ID
     * @param friendId 好友用户ID
     * @return 好友关系
     */
    @Select("SELECT * FROM friendship WHERE user_id = #{userId} AND friend_id = #{friendId}")
    Friendship findByUserAndFriend(@Param("userId") Long userId, @Param("friendId") Long friendId);

    /**
     * 查询用户的所有好友关系
     *
     * @param userId 用户ID
     * @return 好友关系列表
     */
    @Select("SELECT f.* FROM friendship f WHERE f.user_id = #{userId} AND f.is_blacklist = 0 ORDER BY f.created_at DESC")
    List<Friendship> findByUserId(@Param("userId") Long userId);

    /**
     * 删除好友关系
     *
     * @param userId 用户ID
     * @param friendId 好友用户ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM friendship WHERE user_id = #{userId} AND friend_id = #{friendId}")
    int deleteByUserAndFriend(@Param("userId") Long userId, @Param("friendId") Long friendId);

    /**
     * 查询特定好友关系（包含黑名单检查）
     *
     * @param userId 用户ID
     * @param friendId 好友用户ID
     * @return 好友关系
     */
    @Select("SELECT * FROM friendship WHERE user_id = #{userId} AND friend_id = #{friendId}")
    Friendship findByUserIdAndFriendId(@Param("userId") Long userId, @Param("friendId") Long friendId);
}
