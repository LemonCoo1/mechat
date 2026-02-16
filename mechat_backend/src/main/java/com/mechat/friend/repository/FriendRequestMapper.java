package com.mechat.friend.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.friend.entity.FriendRequest;
import org.apache.ibatis.annotations.*;

import java.util.List;

/**
 * 好友请求数据访问层
 * <p>处理好友请求的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface FriendRequestMapper extends BaseMapper<FriendRequest> {

    /**
     * 查询用户的待处理好友请求
     *
     * @param userId 用户ID
     * @return 待处理的好友请求列表
     */
    @Select("SELECT * FROM friend_request WHERE to_user_id = #{userId} AND status = 0 ORDER BY created_at DESC")
    List<FriendRequest> findPendingRequestsByUserId(@Param("userId") Long userId);

    /**
     * 查询用户的所有好友请求（所有状态）
     *
     * @param userId 用户ID
     * @return 所有好友请求列表
     */
    @Select("SELECT * FROM friend_request WHERE to_user_id = #{userId} ORDER BY created_at DESC")
    List<FriendRequest> findAllRequestsByUserId(@Param("userId") Long userId);

    /**
     * 查询两个用户之间的所有好友请求
     *
     * @param userId1 用户ID1
     * @param userId2 用户ID2
     * @return 好友请求列表
     */
    @Select("SELECT * FROM friend_request WHERE (from_user_id = #{userId1} AND to_user_id = #{userId2}) " +
            "OR (from_user_id = #{userId2} AND to_user_id = #{userId1}) ORDER BY created_at DESC")
    List<FriendRequest> findBetweenUsers(@Param("userId1") Long userId1, @Param("userId2") Long userId2);

    /**
     * 删除两个用户之间的所有好友请求
     *
     * @param fromUserId 发起请求的用户ID
     * @param toUserId 接收请求的用户ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM friend_request WHERE from_user_id = #{fromUserId} AND to_user_id = #{toUserId}")
    int deleteBetweenUsers(@Param("fromUserId") Long fromUserId, @Param("toUserId") Long toUserId);
}
