package com.mechat.group.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.group.entity.ChatGroup;
import org.apache.ibatis.annotations.*;

import java.util.List;
import java.util.Set;

/**
 * 群组数据访问层
 * <p>处理群组信息的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface ChatGroupMapper extends BaseMapper<ChatGroup> {

    /**
     * 根据群组ID查询群组信息
     *
     * @param groupId 群组ID
     * @return 群组信息
     */
    @Select("SELECT * FROM chat_group WHERE id = #{groupId} AND status = 1")
    ChatGroup findById(@Param("groupId") Long groupId);

    /**
     * 查询用户创建的群组
     *
     * @param userId 用户ID
     * @return 群组列表
     */
    @Select("SELECT * FROM chat_group WHERE owner_id = #{userId} AND status = 1")
    List<ChatGroup> findByOwnerId(@Param("userId") Long userId);

    /**
     * 根据群组编号查询群组信息
     *
     * @param groupNo 群组编号
     * @return 群组信息
     */
    @Select("SELECT * FROM chat_group WHERE group_no = #{groupNo} AND status = 1")
    ChatGroup findByGroupNo(@Param("groupNo") String groupNo);

    /**
     * 增加群成员数量
     *
     * @param groupId 群组ID
     * @return 更新行数
     */
    @Update("UPDATE chat_group SET member_count = member_count + 1 WHERE id = #{groupId}")
    int incrementMemberCount(@Param("groupId") Long groupId);

    /**
     * 减少群成员数量
     *
     * @param groupId 群组ID
     * @return 更新行数
     */
    @Update("UPDATE chat_group SET member_count = member_count - 1 WHERE id = #{groupId}")
    int decrementMemberCount(@Param("groupId") Long groupId);

    /**
     * 根据群组ID集合批量查询群组信息
     *
     * @param groupIds 群组ID集合
     * @return 群组列表
     */
    @Select("<script>" +
            "SELECT * FROM chat_group WHERE id IN " +
            "<foreach item='id' collection='groupIds' open='(' separator=',' close=')'>" +
            "#{id}" +
            "</foreach>" +
            " AND status = 1" +
            "</script>")
    List<ChatGroup> findByIds(@Param("groupIds") Set<Long> groupIds);
}
