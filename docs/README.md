# MeChat IM 项目文档

## 项目概述

MeChat 是一款基于 **Spring Boot** + **Flutter** 技术栈的即时通讯(IM)应用，提供稳定、安全、高效的实时通信服务。

### 技术架构

```
┌─────────────────┐
│  Flutter Client │  iOS / Android
└────────┬────────┘
         │ HTTPS / WebSocket
┌────────▼────────┐
│ Spring Boot     │  Java 17
│   Backend       │  Spring Boot 3.x
└────────┬────────┘
         │
┌────────▼─────────────────────────────┐
│  MySQL  │  MongoDB  │  Redis  │  MQ  │
└──────────────────────────────────────┘
```

### 技术选型

| 模块 | 技术栈 | 版本 |
|------|--------|------|
| 后端 | Spring Boot | 3.2.x |
| 数据库 | MySQL | 8.0+ |
| 文档数据库 | MongoDB | 6.0+ |
| 缓存 | Redis | 7.x |
| 消息队列 | RabbitMQ | 3.12+ |
| 客户端 | Flutter | 3.x |
| 状态管理 | Riverpod | 2.x |

---

## 文档目录

| 文档 | 说明 |
|------|------|
| [01-项目需求文档.md](./01-项目需求文档.md) | 功能需求、非功能需求、业务流程 |
| [02-系统架构设计.md](./02-系统架构设计.md) | 整体架构、服务模块、缓存设计、安全设计 |
| [03-数据库设计.md](./03-数据库设计.md) | MySQL表结构、MongoDB集合、Redis数据结构 |
| [04-API接口文档.md](./04-API接口文档.md) | RESTful API、WebSocket协议 |
| [05-Flutter客户端架构设计.md](./05-Flutter客户端架构设计.md) | 客户端架构、状态管理、UI组件 |
| [06-开发指南.md](./06-开发指南.md) | 环境配置、开发流程、部署 |

---

## 核心功能

### V1.0 MVP
- [x] 用户注册登录
- [x] 好友管理
- [x] 单聊功能（文本消息）

### V1.1
- [ ] 多媒体消息（图片、语音、文件）
- [ ] 会话管理
- [ ] 消息状态（已读/未读）

### V1.2
- [ ] 群聊功能
- [ ] 消息撤回、转发
- [ ] 离线推送

### V2.0
- [ ] 语音/视频通话
- [ ] 朋友圈
- [ ] 端到端加密

---

## 快速开始

### 后端启动

```bash
# 1. 启动依赖服务 (MySQL, Redis, MongoDB, RabbitMQ)
docker-compose up -d

# 2. 初始化数据库
mysql -u root -p < scripts/init.sql

# 3. 启动后端服务
cd mechat_backend
mvn spring-boot:run
```

### 前端启动

```bash
# 1. 获取依赖
cd mechat_flutter
flutter pub get

# 2. 运行应用
flutter run
```

---

## 项目结构

```
mechat/
├── docs/                    # 项目文档
├── mechat_backend/          # Spring Boot后端
│   ├── src/
│   │   └── com/mechat/
│   │       ├── controller/   # 控制器
│   │       ├── service/     # 业务逻辑
│   │       ├── repository/  # 数据访问
│   │       ├── entity/      # 实体类
│   │       └── config/      # 配置类
│   └── pom.xml
│
└── mechat_flutter/          # Flutter客户端
    ├── lib/
    │   ├── core/           # 核心模块
    │   ├── data/           # 数据层
    │   ├── domain/         # 业务层
    │   └── presentation/   # UI层
    └── pubspec.yaml
```

---

## API接口

### RESTful API

| 模块 | 基础路径 |
|------|----------|
| 认证 | `/api/v1/auth` |
| 用户 | `/api/v1/user` |
| 好友 | `/api/v1/friend` |
| 消息 | `/api/v1/message` |
| 会话 | `/api/v1/conversation` |
| 群组 | `/api/v1/group` |
| 文件 | `/api/v1/file` |

### WebSocket

```
wss://api.example.com/ws?token={access_token}
```

---

## 性能指标

| 指标 | 目标值 |
|------|--------|
| 消息延迟 | < 200ms |
| 在线用户数 | 10万+ |
| 消息吞吐 | 1万+/秒 |
| 系统可用性 | 99.9% |

---

## 开发团队

- 后端开发: Spring Boot + MySQL/Redis/MongoDB
- 前端开发: Flutter + Riverpod
- 运维部署: Docker + Kubernetes

---

## 许可证

本项目仅供学习交流使用。
