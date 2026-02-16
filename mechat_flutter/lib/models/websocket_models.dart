import 'dart:convert';
import 'api_models.dart';

enum MessageType {
  auth('auth'),
  ping('ping'),
  pong('pong'),
  chat('chat'),
  groupChat('group_chat'),
  ack('ack'),
  friendRequest('friend_request');

  final String value;
  const MessageType(this.value);

  static MessageType fromString(String value) {
    return MessageType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MessageType.chat,
    );
  }
}

/// 消息类型枚举
enum MsgType {
  text(1),
  image(2),
  voice(3),
  video(4),
  file(5);

  final int value;
  const MsgType(this.value);

  static MsgType fromValue(int? value) {
    if (value == null) return MsgType.text;
    return MsgType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MsgType.text,
    );
  }
}

/// 确认类型枚举
enum AckType {
  delivered(1),
  read(2);

  final int value;
  const AckType(this.value);

  static AckType fromValue(int? value) {
    if (value == null) return AckType.delivered;
    return AckType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => AckType.delivered,
    );
  }
}

// ==================== WebSocket 消息模型 ====================

/// WebSocket 消息模型
class WebSocketMessage {
  final MessageType type;
  final int? fromUserId;
  final int? toUserId;
  final int? groupId;
  final int? targetId;
  final MessageContent? content;
  final AckInfo? ack;
  final int? timestamp;

  WebSocketMessage({
    required this.type,
    this.fromUserId,
    this.toUserId,
    this.groupId,
    this.targetId,
    this.content,
    this.ack,
    this.timestamp,
  });

  factory WebSocketMessage.fromJson(Map<String, dynamic> json) {
    return WebSocketMessage(
      type: MessageType.fromString(json['type'] ?? 'MT_CHAT'),
      fromUserId: json['fromUserId'],
      toUserId: json['toUserId'],
      groupId: json['groupId'],
      targetId: json['targetId'],
      content: json['content'] != null
          ? MessageContent.fromJson(json['content'])
          : null,
      ack: json['ack'] != null ? AckInfo.fromJson(json['ack']) : null,
      timestamp: json['timestamp'],
    );
  }

  factory WebSocketMessage.auth({
    required String token,
    required String deviceId,
  }) {
    return WebSocketMessage(
      type: MessageType.auth,
      content: MessageContent(
        msgType: MsgType.text.value,
        text: jsonEncode({'token': token, 'device_id': deviceId}),
      ),
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  factory WebSocketMessage.chat({
    required int fromUserId,
    required int toUserId,
    required String text,
    int? msgType,
  }) {
    return WebSocketMessage(
      type: MessageType.chat,
      fromUserId: fromUserId,
      toUserId: toUserId,
      content: MessageContent(
        msgType: msgType ?? MsgType.text.value,
        text: text,
      ),
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  factory WebSocketMessage.groupChat({
    required int fromUserId,
    required int groupId,
    required String text,
    int? msgType,
  }) {
    return WebSocketMessage(
      type: MessageType.groupChat,
      fromUserId: fromUserId,
      groupId: groupId,
      content: MessageContent(
        msgType: msgType ?? MsgType.text.value,
        text: text,
      ),
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  factory WebSocketMessage.ack({
    required int fromUserId,
    required int targetMsgId,
    required AckType ackType,
  }) {
    return WebSocketMessage(
      type: MessageType.ack,
      fromUserId: fromUserId,
      targetId: targetMsgId,
      ack: AckInfo(targetMsgId: targetMsgId, ackType: ackType.value),
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  factory WebSocketMessage.ping() {
    return WebSocketMessage(
      type: MessageType.ping,
      timestamp: DateTime.now().millisecondsSinceEpoch ~/ 1000,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{
      'type': type.value,
      'timestamp': timestamp ?? DateTime.now().millisecondsSinceEpoch ~/ 1000,
    };

    if (fromUserId != null) json['fromUserId'] = fromUserId;
    if (toUserId != null) json['toUserId'] = toUserId;
    if (groupId != null) json['groupId'] = groupId;
    if (targetId != null) json['targetId'] = targetId;
    if (content != null) json['content'] = content!.toJson();
    if (ack != null) json['ack'] = ack!.toJson();

    return json;
  }

  String toJsonString() => jsonEncode(toJson());
}

// ==================== 消息内容 ====================

/// 消息内容模型
class MessageContent {
  final int? msgType;
  final String? text;
  final String? image;
  final String? voice;
  final String? video;
  final String? file;
  final Map<String, dynamic>? extra;

  MessageContent({
    this.msgType,
    this.text,
    this.image,
    this.voice,
    this.video,
    this.file,
    this.extra,
  });

  factory MessageContent.fromJson(Map<String, dynamic> json) {
    // Try to parse text as JSON for structured content
    Map<String, dynamic>? extra;
    String? text = json['text'];

    if (text != null && text!.startsWith('{')) {
      try {
        extra = jsonDecode(text!);
      } catch (e) {
        // If parsing fails, treat as plain text
      }
    }

    return MessageContent(
      msgType: json['msgType'],
      text: text,
      image: json['image'],
      voice: json['voice'],
      video: json['video'],
      file: json['file'],
      extra: extra,
    );
  }

  Map<String, dynamic> toJson() {
    final json = <String, dynamic>{};

    if (msgType != null) json['msgType'] = msgType;
    if (text != null) json['text'] = text;
    if (image != null) json['image'] = image;
    if (voice != null) json['voice'] = voice;
    if (video != null) json['video'] = video;
    if (file != null) json['file'] = file;
    if (extra != null) json['extra'] = extra;

    return json;
  }

  // Create text message content
  factory MessageContent.textMessage(String text) {
    return MessageContent(msgType: MsgType.text.value, text: text);
  }

  // Create image message content
  factory MessageContent.imageMessage(String imageUrl) {
    return MessageContent(msgType: MsgType.image.value, image: imageUrl);
  }
}

// ==================== 好友请求事件 ====================

/// 好友请求事件
class FriendRequestEvent {
  final String requestId;
  final int? fromUserId;
  final String? fromUsername;
  final String? fromNickname;
  final String? message;
  final String? avatar;

  FriendRequestEvent({
    required this.requestId,
    this.fromUserId,
    this.fromUsername,
    this.fromNickname,
    this.message,
    this.avatar,
  });
}

// ==================== ACK 信息 ====================

/// ACK 信息模型
class AckInfo {
  final int targetMsgId;
  final int ackType;

  AckInfo({required this.targetMsgId, required this.ackType});

  factory AckInfo.fromJson(Map<String, dynamic> json) {
    return AckInfo(
      targetMsgId: json['targetMsgId'] ?? 0,
      ackType: json['ackType'] ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {'targetMsgId': targetMsgId, 'ackType': ackType};
  }
}

// ==================== WebSocket 事件 ====================

/// WebSocket 事件模型
class WebSocketEvent {
  final WebSocketEventType type;
  final dynamic data;

  WebSocketEvent({required this.type, this.data});
}

/// WebSocket 事件类型枚举
enum WebSocketEventType {
  connected,
  disconnected,
  messageReceived,
  authSuccess,
  authFailed,
  error,
}

/// 聊天消息事件
class ChatMessageEvent {
  final String conversationId;
  final UiMessage message;

  ChatMessageEvent({required this.conversationId, required this.message});
}

/// 群聊消息事件
class GroupMessageEvent {
  final String groupId;
  final UiMessage message;

  GroupMessageEvent({required this.groupId, required this.message});
}

/// ACK 事件
class AckEvent {
  final int targetMsgId;
  final AckType ackType;

  AckEvent({required this.targetMsgId, required this.ackType});
}

/// 输入状态事件
class TypingEvent {
  final String conversationId;
  final String userId;
  final bool isTyping;

  TypingEvent({
    required this.conversationId,
    required this.userId,
    required this.isTyping,
  });
}

/// 在线状态事件
class OnlineStatusEvent {
  final int userId;
  final bool isOnline;

  OnlineStatusEvent({required this.userId, required this.isOnline});
}
