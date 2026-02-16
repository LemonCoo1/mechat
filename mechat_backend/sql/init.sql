-- MeChat IM 数据库初始化脚本
-- 创建数据库
CREATE DATABASE IF NOT EXISTS mechat DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE mechat;

-- =====================================================
-- 用户模块
-- =====================================================

-- 用户表
DROP TABLE IF EXISTS user;
CREATE TABLE `user` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` VARCHAR(50) NOT NULL COMMENT '用户名',
  `password` VARCHAR(255) NOT NULL COMMENT '密码(BCrypt加密)',
  `phone` VARCHAR(20) DEFAULT NULL COMMENT '手机号',
  `email` VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  `nickname` VARCHAR(50) DEFAULT NULL COMMENT '昵称',
  `avatar` VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
  `gender` TINYINT DEFAULT 0 COMMENT '性别: 0未知 1男 2女',
  `birthday` DATE DEFAULT NULL COMMENT '生日',
  `signature` VARCHAR(200) DEFAULT NULL COMMENT '个性签名',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 0禁用 1正常',
  `last_login_time` DATETIME DEFAULT NULL COMMENT '最后登录时间',
  `last_login_ip` VARCHAR(50) DEFAULT NULL COMMENT '最后登录IP',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `deleted` TINYINT NOT NULL DEFAULT 0 COMMENT '软删除: 0正常 1删除',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_username` (`username`),
  KEY `idx_phone` (`phone`),
  KEY `idx_email` (`email`),
  KEY `idx_deleted` (`deleted`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- 用户第三方登录表
DROP TABLE IF EXISTS user_auth;
CREATE TABLE `user_auth` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `auth_type` VARCHAR(20) NOT NULL COMMENT '登录类型: wechat,qq,apple',
  `open_id` VARCHAR(100) NOT NULL COMMENT '第三方OpenID',
  `union_id` VARCHAR(100) DEFAULT NULL COMMENT '第三方UnionID',
  `access_token` VARCHAR(500) DEFAULT NULL COMMENT '访问令牌',
  `expires_at` DATETIME DEFAULT NULL COMMENT '过期时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  UNIQUE KEY `uk_auth_type_open_id` (`auth_type`, `open_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户第三方登录表';

-- =====================================================
-- 好友模块
-- =====================================================

-- 好友关系表
DROP TABLE IF EXISTS friendship;
CREATE TABLE `friendship` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `friend_id` BIGINT NOT NULL COMMENT '好友用户ID',
  `remark` VARCHAR(50) DEFAULT NULL COMMENT '好友备注',
  `special_mark` TINYINT NOT NULL DEFAULT 0 COMMENT '标记: 0无 1星标 2置顶',
  `is_blacklist` TINYINT NOT NULL DEFAULT 0 COMMENT '是否拉黑: 0否 1是',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_friend_id` (`friend_id`),
  UNIQUE KEY `uk_user_friend` (`user_id`, `friend_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='好友关系表';

-- 好友申请表
DROP TABLE IF EXISTS friend_request;
CREATE TABLE `friend_request` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `from_user_id` BIGINT NOT NULL COMMENT '发起人ID',
  `to_user_id` BIGINT NOT NULL COMMENT '接收人ID',
  `message` VARCHAR(200) DEFAULT NULL COMMENT '申请消息',
  `status` TINYINT NOT NULL DEFAULT 0 COMMENT '状态: 0待处理 1同意 2拒绝',
  `handle_time` DATETIME DEFAULT NULL COMMENT '处理时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_from_user` (`from_user_id`),
  KEY `idx_to_user` (`to_user_id`),
  KEY `idx_status` (`status`),
  KEY `idx_created_at` (`created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='好友申请表';

-- =====================================================
-- 群组模块
-- =====================================================

-- 群组表
DROP TABLE IF EXISTS chat_group;
CREATE TABLE `chat_group` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '群组ID',
  `group_no` VARCHAR(20) NOT NULL COMMENT '群号',
  `group_name` VARCHAR(100) NOT NULL COMMENT '群名称',
  `group_avatar` VARCHAR(500) DEFAULT NULL COMMENT '群头像',
  `owner_id` BIGINT NOT NULL COMMENT '群主ID',
  `group_type` TINYINT NOT NULL DEFAULT 1 COMMENT '类型: 1普通群 2企业群',
  `max_members` INT NOT NULL DEFAULT 500 COMMENT '最大成员数',
  `member_count` INT NOT NULL DEFAULT 1 COMMENT '当前成员数',
  `introduction` VARCHAR(500) DEFAULT NULL COMMENT '群简介',
  `announcement` TEXT DEFAULT NULL COMMENT '群公告',
  `join_type` TINYINT NOT NULL DEFAULT 1 COMMENT '入群方式: 1开放 2审核 3禁止',
  `invite_confirm` TINYINT NOT NULL DEFAULT 1 COMMENT '邀请确认: 1需要 2不需要',
  `mute_all` TINYINT NOT NULL DEFAULT 0 COMMENT '全员禁言: 0否 1是',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 0解散 1正常',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_group_no` (`group_no`),
  KEY `idx_owner_id` (`owner_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='群组表';

-- 群成员表
DROP TABLE IF EXISTS group_member;
CREATE TABLE `group_member` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `group_id` BIGINT NOT NULL COMMENT '群组ID',
  `user_id` BIGINT NOT NULL COMMENT '用户ID',
  `role` TINYINT NOT NULL DEFAULT 3 COMMENT '角色: 1群主 2管理员 3成员',
  `nickname` VARCHAR(50) DEFAULT NULL COMMENT '群昵称',
  `join_type` TINYINT NOT NULL DEFAULT 1 COMMENT '入群方式: 1主动 2邀请',
  `inviter_id` BIGINT DEFAULT NULL COMMENT '邀请人ID',
  `join_time` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '入群时间',
  `mute` TINYINT NOT NULL DEFAULT 0 COMMENT '禁言: 0否 1是',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `updated_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  KEY `idx_group_id` (`group_id`),
  KEY `idx_user_id` (`user_id`),
  KEY `idx_inviter_id` (`inviter_id`),
  UNIQUE KEY `uk_group_user` (`group_id`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='群成员表';

-- =====================================================
-- 消息模块
-- =====================================================

-- 单聊消息表
DROP TABLE IF EXISTS chat_message;
CREATE TABLE `chat_message` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `msg_id` BIGINT NOT NULL COMMENT '消息ID(雪花算法)',
  `conversation_id` BIGINT NOT NULL COMMENT '会话ID',
  `from_user_id` BIGINT NOT NULL COMMENT '发送人ID',
  `to_user_id` BIGINT NOT NULL COMMENT '接收人ID',
  `msg_type` TINYINT NOT NULL COMMENT '消息类型: 1文本 2图片 3语音 4视频 5文件 6位置',
  `content` JSON NOT NULL COMMENT '消息内容',
  `extra` JSON DEFAULT NULL COMMENT '扩展信息',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1正常 2撤回',
  `seq_id` BIGINT NOT NULL COMMENT '消息序列号',
  `send_time` DATETIME DEFAULT NULL COMMENT '发送时间',
  `recv_time` DATETIME DEFAULT NULL COMMENT '接收时间',
  `read_time` DATETIME DEFAULT NULL COMMENT '已读时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_id` (`msg_id`),
  KEY `idx_conversation_id` (`conversation_id`),
  KEY `idx_from_user_id` (`from_user_id`),
  KEY `idx_to_user_id` (`to_user_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_conversation_time` (`conversation_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='单聊消息表';

-- 群聊消息表
DROP TABLE IF EXISTS group_message;
CREATE TABLE `group_message` (
  `id` BIGINT NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `msg_id` BIGINT NOT NULL COMMENT '消息ID(雪花算法)',
  `group_id` BIGINT NOT NULL COMMENT '群组ID',
  `from_user_id` BIGINT NOT NULL COMMENT '发送人ID',
  `msg_type` TINYINT NOT NULL COMMENT '消息类型: 1文本 2图片 3语音 4视频 5文件 6位置',
  `content` JSON NOT NULL COMMENT '消息内容',
  `extra` JSON DEFAULT NULL COMMENT '扩展信息',
  `status` TINYINT NOT NULL DEFAULT 1 COMMENT '状态: 1正常 2撤回',
  `seq_id` BIGINT NOT NULL COMMENT '消息序列号',
  `send_time` DATETIME DEFAULT NULL COMMENT '发送时间',
  `created_at` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_msg_id` (`msg_id`),
  KEY `idx_group_id` (`group_id`),
  KEY `idx_from_user_id` (`from_user_id`),
  KEY `idx_created_at` (`created_at`),
  KEY `idx_group_time` (`group_id`, `created_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='群聊消息表';

-- =====================================================
-- 初始化测试数据
-- =====================================================

-- 插入测试用户
INSERT INTO `user` (`username`, `password`, `nickname`, `avatar`, `status`) VALUES
('test1', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKaWHNXOWe5MeDFu/p5WQQoTITNi', '测试用户1', 'https://avatar.example.com/1.png', 1),
('test2', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKaWHNXOWe5MeDFu/p5WQQoTITNi', '测试用户2', 'https://avatar.example.com/2.png', 1),
('test3', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iKaWHNXOWe5MeDFu/p5WQQoTITNi', '测试用户3', 'https://avatar.example.com/3.png', 1);

-- 创建测试群组
INSERT INTO `chat_group` (`group_no`, `group_name`, `owner_id`, `member_count`) VALUES
('1000000001', '测试群1', 1, 2),
('1000000002', '测试群2', 1, 3);

-- 添加群成员
INSERT INTO `group_member` (`group_id`, `user_id`, `role`, `join_type`) VALUES
(1, 1, 1, 1),
(1, 2, 3, 2),
(2, 1, 1, 1),
(2, 2, 3, 2),
(2, 3, 3, 2);

-- 更新群成员数量
UPDATE chat_group SET member_count = (SELECT COUNT(*) FROM group_member WHERE group_id = 1) WHERE id = 1;
UPDATE chat_group SET member_count = (SELECT COUNT(*) FROM group_member WHERE group_id = 2) WHERE id = 2;
