import 'dart:convert';

class ApiResponse<T> {
  final bool success;
  final String? message;
  final T? data;
  final int? code;

  ApiResponse({required this.success, this.message, this.data, this.code});

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? parser,
  ) {
    print('========== ApiResponse.fromJson 简化版 ==========');
    print('原始 JSON: $json');
    print('code: ${json['code']}');
    print('success: ${json['success']}');
    print('data: ${json['data']}');

    final code = json['code'] as int?;
    final success = (code == 200) || json['success'] == true;

    // 如果提供了 parser，使用它解析 data
    final parsedData = parser != null && json['data'] != null
        ? parser(json['data'])
        : json['data'];

    return ApiResponse<T>(
      success: success,
      message: json['message'],
      data: parsedData as T?,
      code: code,
    );
  }
}

// ==================== 登录请求模型 ====================

/// 登录请求模型
class LoginRequest {
  final String phone;
  final String password;

  LoginRequest({required this.phone, required this.password});

  Map<String, dynamic> toJson() {
    return {'phone': phone, 'password': password};
  }
}

// ==================== 注册请求模型 ====================

/// 注册请求模型
class RegisterRequest {
  final String phone;
  final String code;
  final String password;
  final String nickname;

  RegisterRequest({
    required this.phone,
    required this.code,
    required this.password,
    required this.nickname,
  });

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'code': code,
      'password': password,
      'nickname': nickname,
    };
  }
}

// ==================== 登录响应模型 ====================

/// 登录/注册响应模型
class AuthResponse {
  final bool success;
  final String? message;
  final String? token;
  final User? user;

  AuthResponse({required this.success, this.message, this.token, this.user});

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    print('========== AuthResponse.fromJson ==========');
    print('原始 JSON: $json');
    print('JSON keys: ${json.keys.toList()}');

    // json 参数已经是 response.data 了，不需要再访问 json['data']
    // 直接从 json 中提取 token 和 user
    final token = json['token'];
    final userJson = json['user'];

    print('提取的 token: ${token ?? "null"}');
    print('提取的 user: ${userJson?.toString() ?? "null"}');

    return AuthResponse(
      success: true, // 能到这里说明成功解析了
      token: token,
      user: userJson != null ? User.fromJson(userJson) : null,
    );
  }
}

// ==================== 用户模型 ====================

/// 用户信息模型
class User {
  final int id;
  final String username;
  final String? nickname;
  final String? phone;
  final String? avatar;
  final int? gender;
  final String? birthday;
  final String? bio;
  final int? onlineStatus;
  final DateTime createdAt;
  final DateTime updatedAt;

  User({
    required this.id,
    required this.username,
    this.nickname,
    this.phone,
    this.avatar,
    this.gender,
    this.birthday,
    this.bio,
    this.onlineStatus,
    required this.createdAt,
    required this.updatedAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int,
      username: json['username'] ?? '',
      nickname: json['nickname'],
      phone: json['phone'],
      avatar: json['avatar'],
      gender: json['gender'] as int?,
      birthday: json['birthday'],
      bio: json['bio'],
      onlineStatus: json['onlineStatus'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'nickname': nickname,
      'phone': phone,
      'avatar': avatar,
      'gender': gender,
      'birthday': birthday,
      'bio': bio,
      'onlineStatus': onlineStatus,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

// ==================== 好友模型 ====================

/// 好友信息模型
class Friend {
  final int? id;
  final User? user;
  final int? userId;
  final int? friendId;
  final String? remark;
  final int? status;
  final DateTime? createdAt;

  Friend({
    this.id,
    this.user,
    this.userId,
    this.friendId,
    this.remark,
    this.status,
    this.createdAt,
  });

  factory Friend.fromJson(Map<String, dynamic> json) {
    return Friend(
      id: json['id'] as int?,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
      userId: json['userId'] as int?,
      friendId: json['friendId'] as int?,
      remark: json['remark'],
      status: json['status'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : null,
    );
  }
}

// ==================== 好友请求模型 ====================

/// 好友请求模型
class FriendRequest {
  final int id;
  final User? fromUser;
  final String? message;
  final int? status;
  final DateTime createdAt;

  FriendRequest({
    required this.id,
    this.fromUser,
    this.message,
    this.status,
    required this.createdAt,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    return FriendRequest(
      id: json['id'] as int,
      fromUser: json['fromUser'] != null
          ? User.fromJson(json['fromUser'])
          : null,
      message: json['message'],
      status: json['status'] as int?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
    );
  }
}

// ==================== 群组模型 ====================

/// 聊天群组模型
class ChatGroup {
  final int id;
  final String name;
  final String? description;
  final int? ownerId;
  final int? memberCount;
  final String? avatar;
  final DateTime createdAt;
  final DateTime updatedAt;

  ChatGroup({
    required this.id,
    required this.name,
    this.description,
    this.ownerId,
    this.memberCount,
    this.avatar,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatGroup.fromJson(Map<String, dynamic> json) {
    return ChatGroup(
      id: json['id'] as int,
      name: json['groupName'] ?? json['name'] ?? '',
      description: json['introduction'] ?? json['description'],
      ownerId: json['ownerId'] as int?,
      memberCount: json['memberCount'] as int?,
      avatar: json['groupAvatar'] ?? json['avatar'],
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }
}

// ==================== 群成员模型 ====================

/// 群组成员模型
class GroupMember {
  final int id;
  final int groupId;
  final int userId;
  final String? role;
  final DateTime? joinedAt;
  final User? user;

  GroupMember({
    required this.id,
    required this.groupId,
    required this.userId,
    this.role,
    this.joinedAt,
    this.user,
  });

  factory GroupMember.fromJson(Map<String, dynamic> json) {
    return GroupMember(
      id: json['id'] as int,
      groupId: json['groupId'] as int,
      userId: json['userId'] as int,
      role: json['role'],
      joinedAt: json['joinedAt'] != null
          ? DateTime.parse(json['joinedAt'])
          : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }
}

// ==================== 聊天消息模型 ====================

/// 聊天消息模型
class ChatMessage {
  final int id;
  final int fromUserId;
  final int? toUserId;
  final String? content;
  final int? msgType;
  final DateTime? timestamp;
  final int? status;
  final User? fromUser;

  ChatMessage({
    required this.id,
    required this.fromUserId,
    this.toUserId,
    this.content,
    this.msgType,
    this.timestamp,
    this.status,
    this.fromUser,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['id'] as int,
      fromUserId: json['fromUserId'] as int,
      toUserId: json['toUserId'] as int?,
      content: json['content']?.toString(),
      msgType: json['msgType'] as int?,
      timestamp: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : (json['timestamp'] != null
                ? DateTime.parse(json['timestamp'])
                : DateTime.now()),
      status: json['status'] as int?,
      fromUser: json['fromUser'] != null
          ? User.fromJson(json['fromUser'])
          : null,
    );
  }

  /// 解析消息内容，从 JSON 中提取文本
  String _parseContent() {
    if (content == null || content!.isEmpty) {
      return '';
    }

    // 尝试解析 JSON 格式的内容
    try {
      final decoded = jsonDecode(content!);
      if (decoded is Map && decoded['text'] != null) {
        return decoded['text'].toString();
      }
    } catch (e) {
      // 不是 JSON 格式，直接返回原内容
    }

    return content!;
  }

  // Convert to UiMessage for display
  UiMessage toUiMessage(int currentUserId) {
    return UiMessage(
      id: id.toString(),
      content: _parseContent(),
      timestamp: timestamp ?? DateTime.now(),
      isSelf: fromUserId == currentUserId,
      senderName: fromUser?.nickname ?? fromUser?.username ?? '用户$fromUserId',
      msgType: msgType,
    );
  }
}

// ==================== 群组消息模型 ====================

/// 群组消息模型
class GroupMessage {
  final int id;
  final int groupId;
  final int fromUserId;
  final String? content;
  final int? msgType;
  final DateTime? timestamp;
  final User? fromUser;

  GroupMessage({
    required this.id,
    required this.groupId,
    required this.fromUserId,
    this.content,
    this.msgType,
    this.timestamp,
    this.fromUser,
  });

  factory GroupMessage.fromJson(Map<String, dynamic> json) {
    return GroupMessage(
      id: json['id'] as int,
      groupId: json['groupId'] as int,
      fromUserId: json['fromUserId'] as int,
      content: json['content']?.toString(),
      msgType: json['msgType'] as int?,
      timestamp: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : (json['timestamp'] != null
                ? DateTime.parse(json['timestamp'])
                : DateTime.now()),
      fromUser: json['fromUser'] != null
          ? User.fromJson(json['fromUser'])
          : null,
    );
  }

  /// 解析消息内容，从 JSON 中提取文本
  String _parseContent() {
    if (content == null || content!.isEmpty) {
      return '';
    }

    // 尝试解析 JSON 格式的内容
    try {
      final decoded = jsonDecode(content!);
      if (decoded is Map && decoded['text'] != null) {
        return decoded['text'].toString();
      }
    } catch (e) {
      // 不是 JSON 格式，直接返回原内容
    }

    return content!;
  }

  // Convert to UiMessage for display
  UiMessage toUiMessage(String currentUserIdStr) {
    final currentUserId = int.tryParse(currentUserIdStr) ?? 0;
    return UiMessage(
      id: id.toString(),
      content: _parseContent(),
      timestamp: timestamp ?? DateTime.now(),
      isSelf: fromUserId == currentUserId,
      senderName: fromUser?.nickname ?? fromUser?.username ?? '用户$fromUserId',
      msgType: msgType,
      isGroupMessage: true,
    );
  }
}

// ==================== UI 消息模型 ====================

/// UI显示消息模型
class UiMessage {
  final String id;
  final String content;
  final DateTime timestamp;
  final bool isSelf;
  final String senderName;
  final int? msgType;
  final bool isGroupMessage;
  final String? avatarUrl;

  UiMessage({
    required this.id,
    required this.content,
    required this.timestamp,
    required this.isSelf,
    required this.senderName,
    this.msgType,
    this.isGroupMessage = false,
    this.avatarUrl,
  });
}

// ==================== 分页模型 ====================

/// 分页信息模型
class PageInfo {
  final int page;
  final int size;
  final int total;
  final int totalPages;

  PageInfo({
    required this.page,
    required this.size,
    required this.total,
    required this.totalPages,
  });

  factory PageInfo.fromJson(Map<String, dynamic> json) {
    return PageInfo(
      page: json['page'] ?? 1,
      size: json['size'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }
}

// ==================== 分页响应模型 ====================

/// 分页响应模型
class PagedResponse<T> {
  final List<T> list;
  final PageInfo pageInfo;

  PagedResponse({required this.list, required this.pageInfo});

  factory PagedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic)? itemParser,
  ) {
    final listJson = json['list'] as List?;
    final items = listJson != null && itemParser != null
        ? listJson.map((item) => itemParser(item)).toList()
        : listJson as List<T>? ?? [];

    return PagedResponse<T>(list: items, pageInfo: PageInfo.fromJson(json));
  }
}

// ==================== 会话模型 ====================

/// 会话列表项模型
///
/// 用于展示会话列表，包含目标用户/群组信息和最后消息
class Conversation {
  /// 会话记录ID
  final int id;

  /// 会话ID（业务主键）
  /// 格式：单聊 "1_minUserId_maxUserId"，群聊 "2_groupId"
  final String conversationId;

  /// 会话类型：1单聊，2群聊
  final int conversationType;

  /// 目标ID（好友ID或群ID）
  final int targetId;

  /// 目标名称（好友昵称/备注 或 群名称）
  final String? targetName;

  /// 目标头像URL
  final String? targetAvatar;

  /// 未读消息数
  final int unreadCount;

  /// 是否置顶
  final bool isTop;

  /// 是否免打扰
  final bool isMute;

  /// 最后消息信息
  final LastMessage? lastMessage;

  /// 更新时间（用于排序）
  final DateTime updatedAt;

  Conversation({
    required this.id,
    required this.conversationId,
    required this.conversationType,
    required this.targetId,
    this.targetName,
    this.targetAvatar,
    required this.unreadCount,
    required this.isTop,
    required this.isMute,
    this.lastMessage,
    required this.updatedAt,
  });

  /// 从JSON解析
  factory Conversation.fromJson(Map<String, dynamic> json) {
    return Conversation(
      id: json['id'] as int,
      conversationId: json['conversationId'] as String,
      conversationType: json['conversationType'] as int,
      targetId: json['targetId'] as int,
      targetName: json['targetName'] as String?,
      targetAvatar: json['targetAvatar'] as String?,
      unreadCount: json['unreadCount'] as int? ?? 0,
      isTop: (json['isTop'] is bool)
          ? json['isTop'] as bool
          : (json['isTop'] as int?) == 1,
      isMute: (json['isMute'] is bool)
          ? json['isMute'] as bool
          : (json['isMute'] as int?) == 1,
      lastMessage: json['lastMessage'] != null
          ? LastMessage.fromJson(json['lastMessage'])
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'])
          : DateTime.now(),
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'conversationId': conversationId,
      'conversationType': conversationType,
      'targetId': targetId,
      'targetName': targetName,
      'targetAvatar': targetAvatar,
      'unreadCount': unreadCount,
      'isTop': isTop,
      'isMute': isMute,
      'lastMessage': lastMessage?.toJson(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// 是否有未读消息
  bool get hasUnread => unreadCount > 0;

  /// 是否为单聊
  bool get isPrivateChat => conversationType == 1;

  /// 是否为群聊
  bool get isGroupChat => conversationType == 2;

  /// 生成会话ID（静态方法）
  ///
  /// 单聊: "1_" + min(userId, targetId) + "_" + max(userId, targetId)
  /// 群聊: "2_" + groupId
  static String generateConversationId({
    required int conversationType,
    required int currentUserId,
    int? targetUserId,
    int? groupId,
  }) {
    if (conversationType == 1) {
      // 单聊
      final minId = currentUserId < targetUserId!
          ? currentUserId
          : targetUserId;
      final maxId = currentUserId > targetUserId ? currentUserId : targetUserId;
      return '1_${minId}_$maxId';
    } else {
      // 群聊
      return '2_$groupId';
    }
  }

  @override
  String toString() {
    return 'Conversation(id: $id, conversationId: $conversationId, targetName: $targetName, unreadCount: $unreadCount)';
  }
}

/// 最后消息模型
///
/// 用于会话列表中显示最后一条消息的预览
class LastMessage {
  /// 消息ID
  final int msgId;

  /// 消息内容（JSON格式）
  final String? content;

  /// 消息类型：1文本，2图片，3语音，4视频，5文件，6位置
  final int? msgType;

  /// 发送时间
  final DateTime? sendTime;

  /// 发送者ID
  final int? senderId;

  /// 发送者名称（群聊中使用）
  final String? senderName;

  LastMessage({
    required this.msgId,
    this.content,
    this.msgType,
    this.sendTime,
    this.senderId,
    this.senderName,
  });

  /// 从JSON解析
  factory LastMessage.fromJson(Map<String, dynamic> json) {
    return LastMessage(
      msgId: json['msgId'] as int,
      content: json['content'] as String?,
      msgType: json['msgType'] as int?,
      sendTime: json['sendTime'] != null
          ? DateTime.parse(json['sendTime'])
          : null,
      senderId: json['senderId'] as int?,
      senderName: json['senderName'] as String?,
    );
  }

  /// 转换为JSON
  Map<String, dynamic> toJson() {
    return {
      'msgId': msgId,
      'content': content,
      'msgType': msgType,
      'sendTime': sendTime?.toIso8601String(),
      'senderId': senderId,
      'senderName': senderName,
    };
  }

  /// 获取消息预览文本
  ///
  /// 根据消息类型返回不同的预览：
  /// - 文本：返回文本内容
  /// - 图片：[图片]
  /// - 语音：[语音]
  /// - 视频：[视频]
  /// - 文件：[文件]
  /// - 位置：[位置]
  String get previewText {
    if (msgType == null) return '';

    switch (msgType) {
      case 1: // 文本
        if (content != null && content!.isNotEmpty) {
          // 尝试从JSON中提取文本
          try {
            // 简单提取（实际应该用JSON解析）
            if (content!.contains('"text"')) {
              final start = content!.indexOf('"text":"') + 8;
              final end = content!.indexOf('"', start);
              if (start > 7 && end > start) {
                return content!.substring(start, end);
              }
            }
            return content!;
          } catch (e) {
            return content!;
          }
        }
        return '';

      case 2: // 图片
        return '[图片]';

      case 3: // 语音
        return '[语音]';

      case 4: // 视频
        return '[视频]';

      case 5: // 文件
        return '[文件]';

      case 6: // 位置
        return '[位置]';

      default:
        return '[消息]';
    }
  }

  @override
  String toString() {
    return 'LastMessage(msgId: $msgId, msgType: $msgType, previewText: $previewText)';
  }
}
