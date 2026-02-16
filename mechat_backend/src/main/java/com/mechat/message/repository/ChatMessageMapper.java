package com.mechat.message.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.message.entity.ChatMessage;
import org.apache.ibatis.annotations.*;

import java.time.LocalDateTime;
import java.util.List;

/**
 * 私聊消息数据访问层
 * <p>处理私聊消息的数据库操作</p>
 *
 * @author MeChat
 * @since 1.0.0
 */
@Mapper
public interface ChatMessageMapper extends BaseMapper<ChatMessage> {

    /**
     * 查询会话的消息历史记录
     *
     * @param conversationId 会话ID
     * @param limit 查询数量限制
     * @return 消息列表
     */
    @Select("SELECT * FROM chat_message WHERE conversation_id = #{conversationId} ORDER BY created_at DESC LIMIT #{limit}")
    List<ChatMessage> findByConversationId(@Param("conversationId") Long conversationId, @Param("limit") Integer limit);

    /**
     * 根据两个用户ID查询私聊消息历史
     *
     * @param userId1 用户ID1
     * @param userId2 用户ID2
     * @param limit 查询数量限制
     * @return 消息列表（按时间倒序）
     */
    @Select("SELECT * FROM chat_message " +
            "WHERE (from_user_id = #{userId1} AND to_user_id = #{userId2}) " +
            "   OR (from_user_id = #{userId2} AND to_user_id = #{userId1}) " +
            "ORDER BY created_at DESC LIMIT #{limit}")
    List<ChatMessage> findByUserIds(@Param("userId1") Long userId1,
                                    @Param("userId2") Long userId2,
                                    @Param("limit") Integer limit);

    /**
     * 根据两个用户ID查询指定时间之前的私聊消息
     *
     * @param userId1 用户ID1
     * @param userId2 用户ID2
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表（按时间倒序）
     */
    @Select("SELECT * FROM chat_message " +
            "WHERE ((from_user_id = #{userId1} AND to_user_id = #{userId2}) " +
            "   OR (from_user_id = #{userId2} AND to_user_id = #{userId1})) " +
            "AND created_at < #{beforeTime} " +
            "ORDER BY created_at DESC LIMIT #{limit}")
    List<ChatMessage> findByUserIdsBefore(@Param("userId1") Long userId1,
                                          @Param("userId2") Long userId2,
                                          @Param("beforeTime") LocalDateTime beforeTime,
                                          @Param("limit") Integer limit);

    /**
     * 查询指定时间之前的消息记录
     *
     * @param conversationId 会话ID
     * @param beforeTime 时间边界
     * @param limit 查询数量限制
     * @return 消息列表
     */
    @Select("SELECT * FROM chat_message WHERE conversation_id = #{conversationId} AND created_at < #{beforeTime} ORDER BY created_at DESC LIMIT #{limit}")
    List<ChatMessage> findByConversationIdBefore(@Param("conversationId") Long conversationId,
                                                  @Param("beforeTime") java.time.LocalDateTime beforeTime,
                                                  @Param("limit") Integer limit);

    /**
     * 根据消息ID查询消息详情
     *
     * @param messageId 消息ID
     * @return 消息详情
     */
    @Select("SELECT * FROM chat_message WHERE id = #{messageId}")
    ChatMessage findByMessageId(@Param("messageId") Long messageId);

    /**
     * 删除会话的所有消息
     *
     * @param conversationId 会话ID
     * @return 删除的记录数
     */
    @Delete("DELETE FROM chat_message WHERE conversation_id = #{conversationId}")
    int deleteByConversationId(@Param("conversationId") Long conversationId);
}
