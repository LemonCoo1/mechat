# MeChat IM API 接口文档

## 1. 接口规范

### 1.1 基础信息

| 项目 | 说明 |
|------|------|
| 协议 | HTTPS / WSS (WebSocket Secure) |
| 数据格式 | JSON |
| 字符编码 | UTF-8 |
| API版本 | v1 |
| 基础路径 | `/api/v1` |

### 1.2 请求头

| Header | 类型 | 必填 | 说明 |
|--------|------|------|------|
| Content-Type | String | 是 | application/json |
| Authorization | String | 是 | Bearer {access_token} |
| X-Request-ID | String | 否 | 请求追踪ID |
| X-Device-ID | String | 是 | 设备唯一标识 |
| X-Client-Version | String | 是 | 客户端版本 |

### 1.3 响应码

| Code | Message | 说明 |
|------|---------|------|
| 200 | Success | 请求成功 |
| 400 | Bad Request | 请求参数错误 |
| 401 | Unauthorized | 未认证/Token失效 |
| 403 | Forbidden | 无权限访问 |
| 404 | Not Found | 资源不存在 |
| 429 | Too Many Requests | 请求过于频繁 |
| 500 | Internal Server Error | 服务器内部错误 |
| 503 | Service Unavailable | 服务暂不可用 |

### 1.4 响应格式

```json
// 成功响应
{
  "code": 200,
  "message": "success",
  "data": {},
  "timestamp": 1704448000000
}

// 错误响应
{
  "code": 400,
  "message": "参数错误",
  "errors": [
    {
      "field": "username",
      "message": "用户名不能为空"
    }
  ],
  "timestamp": 1704448000000
}

// 分页响应
{
  "code": 200,
  "message": "success",
  "data": {
    "items": [],
    "total": 100,
    "page": 1,
    "page_size": 20
  },
  "timestamp": 1704448000000
}
```

---

## 2. 认证接口

### 2.1 用户注册

```http
POST /api/v1/auth/register
```

**请求参数**
```json
{
  "username": "string",      // 必填，用户名，4-20字符
  "password": "string",      // 必填，密码，6-20字符
  "phone": "string",         // 可选，手机号
  "email": "string",         // 可选，邮箱
  "verify_code": "string"    // 必填，验证码
}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "user_id": 1001,
    "username": "mechat",
    "access_token": "eyJhbGciOiJIUzI1NiJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiJ9...",
    "expires_in": 7200
  }
}
```

### 2.2 用户登录

```http
POST /api/v1/auth/login
```

**请求参数**
```json
{
  "username": "string",      // 必填，用户名/手机号/邮箱
  "password": "string"       // 必填，密码
}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "user_id": 1001,
    "username": "mechat",
    "nickname": "MeChat用户",
    "avatar": "https://cdn.example.com/avatar/1001.jpg",
    "access_token": "eyJhbGciOiJIUzI1NiJ9...",
    "refresh_token": "eyJhbGciOiJIUzI1NiJ9...",
    "expires_in": 7200
  }
}
```

### 2.3 刷新Token

```http
POST /api/v1/auth/refresh
```

**请求参数**
```json
{
  "refresh_token": "string"  // 必填
}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "access_token": "eyJhbGciOiJIUzI1NiJ9...",
    "expires_in": 7200
  }
}
```

### 2.4 发送验证码

```http
POST /api/v1/auth/send-code
```

**请求参数**
```json
{
  "mobile": "string",        // 手机号或邮箱
  "code_type": 1             // 类型: 1注册 2登录 3找回密码
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "验证码已发送"
}
```

### 2.5 找回密码

```http
POST /api/v1/auth/reset-password
```

**请求参数**
```json
{
  "mobile": "string",
  "verify_code": "string",
  "new_password": "string"
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "密码重置成功"
}
```

### 2.6 退出登录

```http
POST /api/v1/auth/logout
```

**响应数据**
```json
{
  "code": 200,
  "message": "退出成功"
}
```

---

## 3. 用户接口

### 3.1 获取当前用户信息

```http
GET /api/v1/user/me
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "user_id": 1001,
    "username": "mechat",
    "nickname": "MeChat用户",
    "avatar": "https://cdn.example.com/avatar/1001.jpg",
    "gender": 1,
    "birthday": "1990-01-01",
    "signature": "这是我的个性签名",
    "phone": "138****8888",
    "email": "us***@example.com",
    "qr_code": "https://cdn.example.com/qrcode/1001.png"
  }
}
```

### 3.2 更新用户信息

```http
PUT /api/v1/user/profile
```

**请求参数**
```json
{
  "nickname": "string",      // 可选
  "avatar": "string",        // 可选，文件ID
  "gender": 1,               // 可选，0未知 1男 2女
  "birthday": "1990-01-01",  // 可选
  "signature": "string"      // 可选
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "更新成功"
}
```

### 3.3 获取用户信息

```http
GET /api/v1/user/{user_id}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "user_id": 1002,
    "username": "alice",
    "nickname": "Alice",
    "avatar": "https://cdn.example.com/avatar/1002.jpg",
    "gender": 2,
    "signature": "Hello World",
    "is_friend": true,       // 是否是好友
    "remark": "小爱"         // 好友备注
  }
}
```

### 3.4 搜索用户

```http
GET /api/v1/user/search?keyword=xxx
```

**查询参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | String | 是 | 搜索关键字(用户ID/手机号/昵称) |
| page | Int | 否 | 页码，默认1 |
| page_size | Int | 否 | 每页数量，默认20 |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "user_id": 1002,
        "username": "alice",
        "nickname": "Alice",
        "avatar": "https://cdn.example.com/avatar/1002.jpg"
      }
    ],
    "total": 10,
    "page": 1,
    "page_size": 20
  }
}
```

### 3.5 上传头像

```http
POST /api/v1/user/avatar
Content-Type: multipart/form-data
```

**请求参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| file | File | 是 | 图片文件，支持jpg/png，最大5MB |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "file_id": "f_1704448000000",
    "url": "https://cdn.example.com/avatar/1001.jpg",
    "thumbnail_url": "https://cdn.example.com/avatar/1001_thumb.jpg"
  }
}
```

---

## 4. 好友接口

### 4.1 获取好友列表

```http
GET /api/v1/friend/list
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "user_id": 1002,
        "nickname": "Alice",
        "avatar": "https://cdn.example.com/avatar/1002.jpg",
        "remark": "小爱",
        "online_status": 1,
        "signature": "Hello World"
      }
    ],
    "total": 10
  }
}
```

### 4.2 发送好友申请

```http
POST /api/v1/friend/request
```

**请求参数**
```json
{
  "user_id": 1002,            // 必填，目标用户ID
  "message": "你好，我是..."  // 可选，申请消息
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "好友申请已发送"
}
```

### 4.3 处理好友申请

```http
PUT /api/v1/friend/request/{request_id}
```

**请求参数**
```json
{
  "action": "accept",         // 必填，accept同意 / reject拒绝
  "remark": "小爱"           // 可选，好友备注
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "已添加好友"
}
```

### 4.4 获取好友申请列表

```http
GET /api/v1/friend/requests
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "request_id": 1,
        "from_user_id": 1002,
        "nickname": "Alice",
        "avatar": "https://cdn.example.com/avatar/1002.jpg",
        "message": "你好，我是...",
        "created_at": "2024-01-01 12:00:00"
      }
    ],
    "total": 5,
    "unread": 2
  }
}
```

### 4.5 删除好友

```http
DELETE /api/v1/friend/{friend_id}
```

**响应数据**
```json
{
  "code": 200,
  "message": "好友已删除"
}
```

### 4.6 修改好友备注

```http
PUT /api/v1/friend/{friend_id}/remark
```

**请求参数**
```json
{
  "remark": "新备注"
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "备注已更新"
}
```

### 4.7 黑名单管理

```http
# 添加到黑名单
POST /api/v1/blacklist/add
{
  "user_id": 1002
}

# 移出黑名单
DELETE /api/v1/blacklist/{user_id}

# 获取黑名单
GET /api/v1/blacklist/list
```

---

## 5. 消息接口

### 5.1 WebSocket 连接

```http
wss://api.example.com/ws?token={access_token}
```

**客户端心跳**
```json
{
  "type": "ping",
  "timestamp": 1704448000000
}
```

**服务端心跳响应**
```json
{
  "type": "pong",
  "timestamp": 1704448000000
}
```

### 5.2 发送消息

```http
POST /api/v1/message/send
```

**请求参数**
```json
{
  "conversation_type": 1,   // 必填，1单聊 2群聊
  "target_id": 1002,        // 必填，好友ID或群ID
  "msg_type": 1,            // 必填，消息类型
  "content": {              // 必填，消息内容
    "text": "你好"
  },
  "extra": {                // 可选，扩展信息
    "reply_to": 12345       // 回复的消息ID
  }
}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "msg_id": 100001,
    "conversation_id": 2001,
    "seq_id": 1,
    "send_time": "2024-01-01 12:00:00"
  }
}
```

**WebSocket 推送格式**
```json
{
  "type": "message",
  "data": {
    "msg_id": 100001,
    "conversation_id": 2001,
    "conversation_type": 1,
    "from_user_id": 1001,
    "from_nickname": "Bob",
    "from_avatar": "https://cdn.example.com/avatar/1001.jpg",
    "msg_type": 1,
    "content": {
      "text": "你好"
    },
    "send_time": "2024-01-01 12:00:00"
  }
}
```

### 5.3 获取历史消息

```http
GET /api/v1/message/history
```

**查询参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| conversation_id | Long | 是 | 会话ID |
| before_msg_id | Long | 否 | 获取此消息之前的消息 |
| limit | Int | 否 | 数量，默认20，最大100 |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "conversation_id": 2001,
    "has_more": true,
    "messages": [
      {
        "msg_id": 100001,
        "from_user_id": 1001,
        "to_user_id": 1002,
        "msg_type": 1,
        "content": {
          "text": "你好"
        },
        "status": 1,
        "send_time": "2024-01-01 12:00:00",
        "is_read": true
      }
    ]
  }
}
```

### 5.4 撤回消息

```http
POST /api/v1/message/recall
```

**请求参数**
```json
{
  "msg_id": 100001
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "消息已撤回"
}
```

### 5.5 消息已读

```http
POST /api/v1/message/read
```

**请求参数**
```json
{
  "conversation_id": 2001,
  "msg_id": 100001         // 已读到的最后一条消息ID
}
```

**响应数据**
```json
{
  "code": 200,
  "message": "success"
}
```

### 5.6 搜索消息

```http
GET /api/v1/message/search
```

**查询参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| keyword | String | 是 | 搜索关键字 |
| conversation_id | Long | 否 | 会话ID，不传则搜索所有会话 |
| msg_type | Int | 否 | 消息类型 |
| page | Int | 否 | 页码 |
| page_size | Int | 否 | 每页数量 |

---

## 6. 会话接口

### 6.1 获取会话列表

```http
GET /api/v1/conversation/list
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "conversations": [
      {
        "conversation_id": 2001,
        "conversation_type": 1,
        "target_id": 1002,
        "target_name": "Alice",
        "target_avatar": "https://cdn.example.com/avatar/1002.jpg",
        "last_message": {
          "msg_id": 100001,
          "content": {
            "text": "你好"
          },
          "msg_type": 1,
          "send_time": "2024-01-01 12:00:00",
          "from_user_id": 1001
        },
        "unread_count": 5,
        "is_top": false,
        "is_mute": false,
        "updated_at": "2024-01-01 12:00:00"
      }
    ],
    "total_unread": 50
  }
}
```

### 6.2 删除会话

```http
DELETE /api/v1/conversation/{conversation_id}
```

**响应数据**
```json
{
  "code": 200,
  "message": "会话已删除"
}
```

### 6.3 会话置顶

```http
PUT /api/v1/conversation/{conversation_id}/top
```

**请求参数**
```json
{
  "is_top": true
}
```

### 6.4 会话免打扰

```http
PUT /api/v1/conversation/{conversation_id}/mute
```

**请求参数**
```json
{
  "is_mute": true
}
```

---

## 7. 群组接口

### 7.1 创建群组

```http
POST /api/v1/group/create
```

**请求参数**
```json
{
  "group_name": "聊天群",     // 必填
  "group_avatar": "string",   // 可选，文件ID
  "introduction": "string",   // 可选
  "member_ids": [1002, 1003]  // 可选，初始成员
}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "group_id": 5001,
    "group_no": "G8392102",
    "group_name": "聊天群",
    "create_time": "2024-01-01 12:00:00"
  }
}
```

### 7.2 获取群组信息

```http
GET /api/v1/group/{group_id}
```

**响应数据**
```json
{
  "code": 200,
  "data": {
    "group_id": 5001,
    "group_no": "G8392102",
    "group_name": "聊天群",
    "group_avatar": "https://cdn.example.com/group/5001.jpg",
    "owner_id": 1001,
    "member_count": 50,
    "max_members": 500,
    "introduction": "群简介",
    "announcement": "群公告",
    "join_type": 1,
    "my_role": 1,              // 我在群里的角色
    "is_mute": false,          // 我是否被禁言
    "created_at": "2024-01-01 12:00:00"
  }
}
```

### 7.3 获取群成员列表

```http
GET /api/v1/group/{group_id}/members
```

**查询参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| page | Int | 否 | 页码 |
| page_size | Int | 否 | 每页数量 |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "user_id": 1001,
        "nickname": "Bob",
        "avatar": "https://cdn.example.com/avatar/1001.jpg",
        "role": 1,              // 1群主 2管理员 3成员
        "join_time": "2024-01-01 12:00:00"
      }
    ],
    "total": 50,
    "page": 1,
    "page_size": 20
  }
}
```

### 7.4 邀请入群

```http
POST /api/v1/group/{group_id}/invite
```

**请求参数**
```json
{
  "user_ids": [1002, 1003]
}
```

### 7.5 移出群组

```http
DELETE /api/v1/group/{group_id}/members/{user_id}
```

### 7.6 退出群组

```http
POST /api/v1/group/{group_id}/quit
```

### 7.7 更新群信息

```http
PUT /api/v1/group/{group_id}
```

**请求参数**
```json
{
  "group_name": "string",
  "group_avatar": "string",
  "introduction": "string",
  "announcement": "string",
  "join_type": 1
}
```

### 7.8 设置群管理员

```http
PUT /api/v1/group/{group_id}/admin
```

**请求参数**
```json
{
  "user_id": 1002,
  "action": "add"    // add / remove
}
```

---

## 8. 文件接口

### 8.1 上传文件

```http
POST /api/v1/file/upload
Content-Type: multipart/form-data
```

**请求参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| file | File | 是 | 文件 |
| file_type | Int | 否 | 文件类型: 1图片 2语音 3视频 4文件 |
| thumb | File | 否 | 缩略图（图片时可选） |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "file_id": "f_1704448000000",
    "file_name": "photo.jpg",
    "file_size": 102400,
    "file_type": "image/jpeg",
    "url": "https://cdn.example.com/files/xxx.jpg",
    "thumbnail_url": "https://cdn.example.com/files/xxx_thumb.jpg",
    "width": 1920,
    "height": 1080
  }
}
```

### 8.2 下载文件

```http
GET /api/v1/file/download/{file_id}
```

重定向到文件实际地址

---

## 9. 系统通知接口

### 9.1 获取通知列表

```http
GET /api/v1/notification/list
```

**查询参数**
| 参数 | 类型 | 必填 | 说明 |
|------|------|------|------|
| page | Int | 否 | 页码 |
| page_size | Int | 否 | 每页数量 |

**响应数据**
```json
{
  "code": 200,
  "data": {
    "items": [
      {
        "id": 1,
        "title": "好友申请",
        "content": "Alice 请求添加你为好友",
        "notify_type": 1,
        "link_type": 1,
        "link_id": 1002,
        "is_read": false,
        "created_at": "2024-01-01 12:00:00"
      }
    ],
    "total": 10,
    "unread": 5
  }
}
```

### 9.2 标记通知已读

```http
PUT /api/v1/notification/{notification_id}/read
```

### 9.3 全部已读

```http
PUT /api/v1/notification/read-all
```

---

## 10. WebSocket 消息类型

### 10.1 消息类型枚举

| Type | 说明 |
|------|------|
| ping | 心跳检测 |
| pong | 心跳响应 |
| message | 新消息 |
| message_ack | 消息确认 |
| message_recall | 消息撤回 |
| notification | 系统通知 |
| friend_online | 好友上线 |
| friend_offline | 好友离线 |
| typing_event | 正在输入 |

### 10.2 消息推送示例

**新消息推送**
```json
{
  "type": "message",
  "data": {
    "msg_id": 100001,
    "conversation_id": 2001,
    "from_user_id": 1001,
    "msg_type": 1,
    "content": {"text": "你好"},
    "send_time": "2024-01-01 12:00:00"
  }
}
```

**消息已读推送**
```json
{
  "type": "message_ack",
  "data": {
    "msg_id": 100001,
    "user_id": 1002,
    "ack_type": 2,
    "read_time": "2024-01-01 12:00:01"
  }
}
```

**系统通知推送**
```json
{
  "type": "notification",
  "data": {
    "id": 1,
    "title": "好友申请",
    "content": "Alice 请求添加你为好友",
    "notify_type": 1
  }
}
```

**正在输入事件**
```json
{
  "type": "typing_event",
  "data": {
    "conversation_id": 2001,
    "user_id": 1002,
    "is_typing": true
  }
}
```
