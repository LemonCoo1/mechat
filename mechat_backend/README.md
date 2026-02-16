# MeChat IM 后端服务

## 项目状态

### 已完成 ✅

| 模块 | 功能 | 状态 |
|------|------|------|
| 基础架构 | Spring Boot 3.2 + MyBatis-Plus | ✅ |
| 用户模块 | 注册、登录、JWT认证 | ✅ |
| 好友模块 | 好友关系、好友申请 | ✅ |
| 群组模块 | 群组CRUD、成员管理 | ✅ |
| 消息模块 | 消息存储、历史查询 | ✅ |
| WebSocket | Netty原生实现、心跳、路由 | ✅ |
| 安全模块 | Spring Security + JWT | ✅ |
| 消息队列 | RabbitMQ配置 | ✅ |

### 待完成 ⏳

| 模块 | 功能 | 优先级 |
|------|------|--------|
| 文件服务 | OSS/MinIO集成 | 高 |
| 推送服务 | APNs/FCM离线推送 | 高 |
| 缓存优化 | Redis缓存层 | 中 |
| 接口限流 | 限流机制 | 中 |
| 单元测试 | 测试用例覆盖 | 低 |

## 项目简介

MeChat 是一款即时通讯应用的后端服务，采用 Spring Boot 3.2 + Netty 4.1 技术栈实现。

## 技术栈

| 技术 | 版本 | 用途 |
|------|------|------|
| Java | 17 | 开发语言 |
| Spring Boot | 3.2.0 | 应用框架 |
| Spring Security | 6.x | 安全认证 |
| MyBatis Plus | 3.5.5 | ORM框架（仅使用此框架） |
| Netty | 4.1.100.Final | WebSocket服务 |
| Redis | 7.x | 缓存/分布式 |
| RabbitMQ | 3.12+ | 消息队列 |
| MySQL | 8.0+ | 关系数据库 |
| JWT | 0.12.3 | Token认证 |
| Protobuf | 3.25.1 | 消息协议 |

## 项目结构

```
mechat_backend/
├── pom.xml                          # Maven 配置
├── README.md                         # 项目说明
└── src/main/
    ├── java/com/mechat/
    │   ├── MeChatApplication.java    # 启动类
    │   ├── common/                   # 公共模块
    │   │   ├── util/                 # 工具类
    │   │   │   ├── JwtUtil.java      # JWT 工具
    │   │   │   └── SnowFlakeGenerator.java  # 雪花算法
    │   │   ├── filter/              # 过滤器
    │   │   │   └── JwtAuthenticationFilter.java  # JWT 认证
    │   │   └── result/              # 统一响应
    │   │       └── Result.java
    │   ├── config/                   # 配置类
    │   │   ├── SecurityConfig.java   # Spring Security
    │   │   ├── MybatisConfig.java    # MyBatis Plus
    │   │   ├── RedisConfig.java     # Redis 模板
    │   │   ├── RedissonConfig.java   # 分布式锁
    │   │   └── RabbitMQConfig.java   # 消息队列
    │   ├── user/                     # 用户模块
    │   │   ├── entity/
    │   │   │   ├── User.java         # 用户实体
    │   │   │   └── UserAuth.java     # 第三方登录
    │   │   ├── repository/
    │   │   │   ├── UserMapper.java
    │   │   │   └── UserAuthMapper.java
    │   │   ├── service/
    │   │   │   └── UserService.java
    │   │   ├── controller/
    │   │   │   ├── AuthController.java   # 注册/登录
    │   │   │   └── UserController.java   # 用户管理
    │   │   └── dto/
    │   │       ├── LoginRequest.java
    │   │       ├── RegisterRequest.java
    │   │       └── LoginResponse.java
    │   ├── friend/                   # 好友模块
    │   │   ├── entity/
    │   │   │   ├── Friendship.java    # 好友关系
    │   │   │   └── FriendRequest.java # 好友申请
    │   │   ├── repository/
    │   │   ├── service/
    │   │   │   └── FriendService.java
    │   │   └── controller/
    │   │       └── FriendController.java
    │   ├── group/                    # 群组模块
    │   │   ├── entity/
    │   │   │   ├── ChatGroup.java     # 群组
    │   │   │   └── GroupMember.java   # 群成员
    │   │   ├── repository/
    │   │   ├── service/
    │   │   │   └── GroupService.java
    │   │   └── controller/
    │   │       └── GroupController.java
    │   ├── message/                  # 消息模块
    │   │   ├── entity/
    │   │   │   ├── ChatMessage.java   # 单聊消息
    │   │   │   └── GroupMessage.java # 群聊消息
    │   │   ├── repository/
    │   │   ├── service/
    │   │   │   └── MessageService.java
    │   │   └── controller/
    │   │       └── MessageController.java
    │   └── websocket/                # WebSocket 模块
    │       ├── config/
    │       │   ├── NettyWebSocketConfig.java    # Netty 配置
    │       │   └── WebSocketChannelInitializer.java  # 管道初始化
    │       ├── handler/
    │       │   ├── AuthHandler.java     # 认证处理器
    │       │   ├── HeartbeatHandler.java # 心跳处理器
    │       │   ├── ConnectionHandler.java # 连接管理
    │       │   ├── RouterHandler.java    # 消息路由
    │       │   └── WebSocketIndexPageHandler.java
    │       └── manager/
    │           └── ConnectionManager.java  # 连接管理器
    ├── resources/
    │   ├── application.yml            # 主配置
    │   └── application-dev.yml        # 开发环境
    └── proto/
        └── im_message.proto           # Protobuf 消息协议
```

## 核心功能

| 模块 | 功能描述 |
|------|----------|
| **用户模块** | 用户注册、登录、JWT Token 认证、第三方登录 |
| **好友模块** | 好友关系管理、好友申请、好友列表、黑名单 |
| **群组模块** | 创建群、群成员管理、群权限控制 |
| **消息模块** | 单聊消息、群聊消息、消息历史、ACK 确认 |
| **WebSocket** | Netty 原生实现、心跳检测、消息路由 |
| **安全模块** | JWT 认证、BCrypt 加密、接口限流 |

## 消息协议

采用 Protobuf 定义消息格式，支持：

- **认证消息**：WebSocket 连接认证
- **心跳检测**：PING/PONG 机制
- **单聊消息**：文本、图片、语音、视频、文件、位置
- **群聊消息**：群消息广播
- **消息确认**：已送达、已读状态

## 快速开始

### 环境要求

- JDK 17+
- Maven 3.8+
- MySQL 8.0+
- Redis 7.x
- RabbitMQ 3.12+

### 配置文件

修改 `src/main/resources/application.yml`：

```yaml
spring:
  datasource:
    url: jdbc:mysql://localhost:3306/mechat
    username: root
    password: root

  data:
    redis:
      host: localhost
      port: 6379

  rabbitmq:
    host: localhost
    port: 5672
```

### 构建运行

```bash
# 构建项目
cd mechat_backend
mvn clean install

# 启动服务
mvn spring-boot:run
```

### 服务端口

| 服务 | 端口 | 协议 |
|------|------|------|
| REST API | 8080 | HTTP |
| WebSocket | 8081 | TCP/WS |

## API 接口

### 认证接口

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/auth/register | 用户注册 |
| POST | /api/auth/login | 用户登录 |
| POST | /api/auth/refresh | 刷新 Token |

### 用户接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/users/{userId} | 获取用户信息 |
| GET | /api/users/friends/{userId} | 获取好友列表 |

### 好友接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/friends | 获取好友列表 |
| POST | /api/friends/request | 发送好友申请 |
| POST | /api/friends/request/{id}/accept | 接受申请 |
| POST | /api/friends/request/{id}/reject | 拒绝申请 |

### 群组接口

| 方法 | 路径 | 说明 |
|------|------|------|
| POST | /api/groups | 创建群组 |
| GET | /api/groups/{groupId} | 获取群信息 |
| GET | /api/groups/{groupId}/members | 获取群成员 |
| POST | /api/groups/{groupId}/members/{userId} | 添加成员 |
| DELETE | /api/groups/{groupId}/members/{userId} | 移除成员 |

### 消息接口

| 方法 | 路径 | 说明 |
|------|------|------|
| GET | /api/messages/chat/{conversationId} | 获取聊天记录 |
| GET | /api/messages/group/{groupId} | 获取群聊记录 |

## WebSocket 连接

### 连接地址

```
ws://localhost:8081/ws
```

### 认证流程

```protobuf
// 1. 客户端发送认证消息
IMMessage {
  header: {
    type: MT_AUTH
    timestamp: 1234567890
  }
  auth: {
    token: "your-jwt-token"
    device_id: "device-001"
  }
}

// 2. 服务端返回认证结果
IMMessage {
  header: {
    type: MT_AUTH
    timestamp: 1234567890
  }
}
```

### 心跳机制

- 客户端每 30 秒发送一次 PING
- 服务端 60 秒未收到消息则断开连接

## 数据库设计

### 核心表

| 表名 | 说明 |
|------|------|
| user | 用户表 |
| user_auth | 第三方登录 |
| friendship | 好友关系 |
| friend_request | 好友申请 |
| chat_group | 群组 |
| group_member | 群成员 |
| chat_message | 单聊消息 |
| group_message | 群聊消息 |

### 索引策略

- 用户表：username 唯一索引、phone 索引
- 好友关系：(user_id, friend_id) 联合唯一索引
- 消息表：(conversation_id, created_at) 复合索引

## 消息队列

### RabbitMQ 队列

| 队列 | 用途 |
|------|------|
| msg.push | 消息推送 |
| msg.offline | 离线消息 |
| msg.group | 群消息分发 |

## License

MIT License
