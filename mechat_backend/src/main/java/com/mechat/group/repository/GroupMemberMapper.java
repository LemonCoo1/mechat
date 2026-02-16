package com.mechat.group.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.group.entity.GroupMember;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Set;

/**
 * 群成员数据访问层
 * <p>处理群组成员的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface GroupMemberMapper extends BaseMapper<GroupMember> {

    /**
     * 查询群组成员ID集合
     *
     * @param groupId 群组ID
     * @return 成员ID集合
     */
    @Select("SELECT user_id FROM group_member WHERE group_id = #{groupId}")
    Set<Long> findUserIdsByGroupId(@Param("groupId") Long groupId);

    /**
     * 查询群组成员详细信息
     *
     * @param groupId 群组ID
     * @return 群成员列表
     */
    @Select("SELECT * FROM group_member WHERE group_id = #{groupId}")
    List<GroupMember> findByGroupId(@Param("groupId") Long groupId);

    /**
     * 查询特定群成员信息
     *
     * @param groupId 群组ID
     * @param userId 用户ID
     * @return 群成员信息
     */
    @Select("SELECT * FROM group_member WHERE group_id = #{groupId} AND user_id = #{userId}")
    GroupMember findByGroupAndUser(@Param("groupId") Long groupId, @Param("userId") Long userId);

    /**
     * 查询用户所在的所有群组ID
     *
     * @param userId 用户ID
     * @return 群组ID集合
     */
    @Select("SELECT group_id FROM group_member WHERE user_id = #{userId}")
    Set<Long> findGroupIdsByUserId(@Param("userId") Long userId);

    /**
     * 删除群成员
     *
     * @param groupId 群组ID
     * @param userId 用户ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM group_member WHERE group_id = #{groupId} AND user_id = #{userId}")
    int deleteByGroupAndUser(@Param("groupId") Long groupId, @Param("userId") Long userId);

    /**
     * 删除群成员（通过群组ID）
     *
     * @param groupId 群组ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM group_member WHERE group_id = #{groupId}")
    int deleteByGroupId(@Param("groupId") Long groupId);

    /**
     * 统计群成员数量
     *
     * @param groupId 群组ID
     * @return 成员数量
     */
    @Select("SELECT COUNT(*) FROM group_member WHERE group_id = #{groupId}")
    int countByGroupId(@Param("groupId") Long groupId);
}
