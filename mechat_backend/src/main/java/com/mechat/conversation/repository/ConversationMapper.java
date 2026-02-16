package com.mechat.conversation.repository;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.mechat.conversation.entity.Conversation;
import org.apache.ibatis.annotations.Mapper;

/**
 * 会话数据访问层接口
 * 
 * <p>继承 MyBatis-Plus BaseMapper，提供基础 CRUD 操作</p>
 * <p>复杂查询使用 LambdaQueryWrapper/LambdaUpdateWrapper 在 Service 层实现</p>
 * 
 * @author MeChat Team
 * @since 2026-02-13
 */
@Mapper
public interface ConversationMapper extends BaseMapper<Conversation> {
    // 所有操作通过 MyBatis-Plus BaseMapper 和 LambdaWrapper 实现
    // 无需自定义 XML 方法
}
