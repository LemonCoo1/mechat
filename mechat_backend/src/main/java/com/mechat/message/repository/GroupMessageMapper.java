package com.mechat.message.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.message.entity.GroupMessage;
import org.apache.ibatis.annotations.*;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 群聊消息数据访问层
 * <p>处理群聊消息的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface GroupMessageMapper extends BaseMapper<GroupMessage> {

    /**
     * 查询群聊历史消息
     *
     * @param groupId 群组ID
     * @param limit 查询数量限制
     * @return 消息列表
     */
    @Select("SELECT * FROM group_message WHERE group_id = #{groupId} ORDER BY created_at DESC LIMIT #{limit}")
    List<GroupMessage> findByGroupId(@Param("groupId") Long groupId, @Param("limit") Integer limit);

    /**
     * 查询指定时间之前的群聊历史消息
     *
     * @param groupId 群组ID
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     */
    @Select("SELECT * FROM group_message WHERE group_id = #{groupId} AND created_at < #{beforeTime} ORDER BY created_at DESC LIMIT #{limit}")
    List<GroupMessage> findByGroupIdBefore(@Param("groupId") Long groupId,
                                              @Param("beforeTime") LocalDateTime beforeTime,
                                              @Param("limit") Integer limit);

    /**
     * 根据消息ID查询群聊消息
     *
     * @param messageId 消息ID
     * @return 消息详情
     */
    @Select("SELECT * FROM group_message WHERE id = #{messageId}")
    GroupMessage findByMessageId(@Param("messageId") Long messageId);

    /**
     * 删除群组所有消息
     *
     * @param groupId 群组ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM group_message WHERE group_id = #{groupId}")
    int deleteByGroupId(@Param("groupId") Long groupId);
}
