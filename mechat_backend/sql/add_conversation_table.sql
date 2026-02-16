-- =====================================================
-- 会话表创建脚本
-- 创建时间: 2026-02-13
-- 说明: 支持单聊和群聊会话管理
-- =====================================================

USE mechat;

-- 会话表
DROP TABLE IF EXISTS `conversation`;
CREATE TABLE `conversation` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  
  -- 会话标识
  `conversation_id` VARCHAR(50) NOT NULL COMMENT '会话ID(格式: type_targetId 或 小userId_大userId)',
  `user_id` BIGINT NOT NULL COMMENT '会话所属用户ID',
  `conversation_type` TINYINT NOT NULL COMMENT '会话类型: 1单聊 2群聊',
  `target_id` BIGINT NOT NULL COMMENT '目标ID(单聊为好友ID，群聊为群ID)',
  
  -- 最后消息信息
  `last_message_id` BIGINT DEFAULT NULL COMMENT '最后一条消息ID',
  `last_message_content` TEXT DEFAULT NULL COMMENT '最后一条消息内容(JSON格式)',
  `last_message_type` TINYINT DEFAULT NULL COMMENT '最后一条消息类型: 1文本 2图片 3语音 4视频 5文件 6位置',
  `last_message_time` DATETIME DEFAULT NULL COMMENT '最后一条消息时间',
  `last_message_sender_id` BIGINT DEFAULT NULL COMMENT '最后一条消息发送者ID',
  
  -- 未读消息
  `unread_count` INT NOT NULL DEFAULT 0 COMMENT '未读消息数量',
  
  -- 会话状态
  `is_top` TINYINT NOT NULL DEFAULT 0 COMMENT '是否置顶: 0否 1是',
  `is_mute` TINYINT NOT NULL DEFAULT 0 COMMENT '是否免打扰: 0否 1是',
  `is_hidden` TINYINT NOT NULL DEFAULT 0 COMMENT '是否隐藏: 0否 1是',
  
  -- 时间戳
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_user_conversation` (`user_id`, `conversation_id`),
  KEY `idx_user_updated` (`user_id`, `updated_at`),
  KEY `idx_conversation_id` (`conversation_id`),
  KEY `idx_target_id` (`target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='会话表';

-- 添加说明注释
-- conversation_id 生成规则：
-- 单聊: "1_" + min(userId, targetId) + "_" + max(userId, targetId)
-- 例如: 用户1和用户2的会话 -> "1_1_2"
-- 群聊: "2_" + groupId
-- 例如: 群组5001 -> "2_5001"

-- 会话同步策略说明：
-- 1. 每个用户都有独立的会话记录（通过user_id区分）
-- 2. 单聊会话会在两个用户的记录中分别创建
-- 3. 发送消息时更新发送方会话，接收消息时更新接收方会话并增加未读数
-- 4. 会话列表按 is_top DESC, updated_at DESC 排序
