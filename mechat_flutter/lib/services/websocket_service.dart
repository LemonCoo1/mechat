import 'dart:async';
import 'dart:convert';
import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../models/websocket_models.dart';
import '../models/api_models.dart';
import '../repositories/auth_repository.dart';
import '../utils/app_navigator.dart';

/// WebSocket 服务类（单例）
///
/// 基于 Socket.IO 实现实时通信功能，包括私聊、群聊、好友请求等
class WebSocketService {
  static final WebSocketService _instance = WebSocketService._internal();
  factory WebSocketService() => _instance;
  WebSocketService._internal();

  IO.Socket? _socket;
  String? _baseUrl;
  String? _token;
  int? _currentUserId;

  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  static const int _maxReconnectAttempts = 10;
  static const int _initialReconnectDelay = 3000;
  static const int _maxReconnectDelay = 30000;

  final _messageController = StreamController<dynamic>.broadcast();
  final _connectionController = StreamController<bool>.broadcast();
  final _typingController = StreamController<TypingEvent>.broadcast();
  final _onlineStatusController =
      StreamController<OnlineStatusEvent>.broadcast();
  final _friendRequestController =
      StreamController<FriendRequestEvent>.broadcast();

  Stream<dynamic> get messageStream => _messageController.stream;
  Stream<bool> get connectionStream => _connectionController.stream;
  Stream<TypingEvent> get typingStream => _typingController.stream;
  Stream<OnlineStatusEvent> get onlineStatusStream =>
      _onlineStatusController.stream;
  Stream<FriendRequestEvent> get friendRequestStream =>
      _friendRequestController.stream;

  bool get isConnected => _socket?.connected ?? false;

  /// 初始化 WebSocket 服务
  void init(String baseUrl) {
    _baseUrl = baseUrl;
    print('WebSocket initialized with base URL: $baseUrl');
  }

  /// 连接 WebSocket 服务器
  Future<void> connect(String token) async {
    print('=== WebSocketService.connect() START ===');
    final tokenPreview = token.length > 20 ? token.substring(0, 20) : token;
    print('Token: $tokenPreview...');

    if (_baseUrl == null) {
      print('ERROR: WebSocket not initialized');
      throw Exception('WebSocket not initialized');
    }

    if (isConnected) {
      print('Disconnecting existing connection...');
      disconnect();
    }

    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;

    _token = token;
    _currentUserId = await AuthRepository().getUserId();
    print('Current userId: $_currentUserId');

    try {
      // 连接到 /chat namespace（与后端配置一致）
      _socket = IO.io(
        'http://localhost:9092/chat',
        IO.OptionBuilder()
            .setTransports(['websocket'])
            .disableAutoConnect()
            .setPath('/socket.io')
            .setQuery({'token': token})
            .build(),
      );

      _setupEventHandlers();

      _socket!.connect();

      print('✓ Socket.IO 连接已建立');
    } catch (e, stackTrace) {
      print('WebSocket connection EXCEPTION: $e');
      print('Stack trace: $stackTrace');
      _connectionController.add(false);
      _scheduleReconnect();
    }
  }

  /// 设置 WebSocket 事件处理器
  void _setupEventHandlers() {
    _socket!.onConnect((_) {
      print('✓ Socket.IO 已连接: ${_socket!.id}');
      _reconnectAttempts = 0;
      _reconnectTimer?.cancel();
      _connectionController.add(true);
    });

    _socket!.onDisconnect((_) {
      print('✗ Socket.IO 已断开连接');
      _connectionController.add(false);
      _scheduleReconnect();
    });

    _socket!.onConnectError((data) {
      print('✗ Socket.IO 连接错误: $data');
      _handleConnectError(data);
    });

    _socket!.onConnectTimeout((_) {
      print('✗ Socket.IO 连接超时');
      _connectionController.add(false);
      _scheduleReconnect();
    });

    _socket!.onError((data) {
      print('✗ Socket.IO 错误: $data');
      _handleSocketError(data);
    });

    _socket!.on('auth', (data) {
      print('收到认证消息: $data');
      if (data is Map && data['success'] == false) {
        print('✗ 认证失败: ${data['message']}');
        _handleAuthError();
      }
    });

    _socket!.on('private_message', (data) {
      print('收到私聊消息: $data');
      _handlePrivateMessage(data);
    });

    _socket!.on('group_message', (data) {
      print('收到群聊消息: $data');
      _handleGroupMessage(data);
    });

    _socket!.on('typing', (data) {
      print('收到输入状态: $data');
      _handleTypingEvent(data);
    });

    _socket!.on('friend_request', (data) {
      print('收到好友请求: $data');
      _handleFriendRequestEvent(data);
    });
  }

  /// 处理私聊消息
  void _handlePrivateMessage(dynamic data) {
    try {
      print('==================== WebSocket 收到私聊消息 ====================');
      print('原始数据: $data');

      final jsonData = data is Map<String, dynamic>
          ? data
          : json.decode(data.toString());

      // 处理类型转换（后端可能是 int 或 Long）
      final fromUserId = jsonData['fromUserId'] is int
          ? jsonData['fromUserId'] as int
          : (jsonData['fromUserId'] as num?)?.toInt();
      final toUserId = jsonData['toUserId'] is int
          ? jsonData['toUserId'] as int
          : (jsonData['toUserId'] as num?)?.toInt();
      final fromNickname = jsonData['fromNickname']?.toString() ?? '用户';
      final msgType = jsonData['msgType'] ?? 1;

      print(
        'fromUserId: $fromUserId, toUserId: $toUserId, currentUserId: $_currentUserId',
      );

      // 解析消息内容
      String contentText = '';
      final contentData = jsonData['content'];

      if (contentData != null && contentData is Map) {
        // content 是对象格式
        final content = MessageContent.fromJson(
          Map<String, dynamic>.from(contentData),
        );
        contentText = content.text ?? '[非文本消息]';
      } else if (contentData != null && contentData is String) {
        // content 是字符串，尝试解析为 JSON
        try {
          final parsed = json.decode(contentData);
          if (parsed is Map && parsed['text'] != null) {
            contentText = parsed['text'].toString();
          } else {
            contentText = contentData;
          }
        } catch (e) {
          // 不是 JSON，直接使用字符串
          contentText = contentData;
        }
      }

      print('解析后的消息内容: $contentText');

      final msg = UiMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: contentText,
        timestamp: DateTime.now(),
        isSelf: fromUserId == _currentUserId,
        senderName: fromNickname,
        msgType: msgType is int ? msgType : 1,
      );

      final conversationId = _getConversationId(fromUserId, toUserId);
      print('生成的会话ID: $conversationId');
      print('===============================================================');

      _messageController.add(
        ChatMessageEvent(conversationId: conversationId, message: msg),
      );
    } catch (e) {
      print('Private message handle error: $e');
    }
  }

  /// 处理群聊消息
  void _handleGroupMessage(dynamic data) {
    try {
      final jsonData = data is Map<String, dynamic>
          ? data
          : json.decode(data.toString());
      final groupId = jsonData['groupId'];
      final fromUserId = jsonData['fromUserId'] is int
          ? jsonData['fromUserId'] as int
          : (jsonData['fromUserId'] as num?)?.toInt();
      final fromNickname = jsonData['fromNickname']?.toString() ?? '用户';
      final msgType = jsonData['msgType'] ?? 1;
      final contentData = jsonData['content'];

      String contentText = '';
      if (contentData != null && contentData is Map) {
        final content = MessageContent.fromJson(
          Map<String, dynamic>.from(contentData),
        );
        contentText = content.text ?? '[非文本消息]';
      } else if (contentData != null && contentData is String) {
        try {
          final parsed = json.decode(contentData);
          if (parsed is Map && parsed['text'] != null) {
            contentText = parsed['text'].toString();
          } else {
            contentText = contentData;
          }
        } catch (e) {
          contentText = contentData;
        }
      }

      final msg = UiMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        content: contentText,
        timestamp: DateTime.now(),
        isSelf: fromUserId == _currentUserId,
        senderName: fromNickname,
        msgType: msgType is int ? msgType : 1,
        isGroupMessage: true,
      );

      _messageController.add(
        GroupMessageEvent(groupId: groupId.toString(), message: msg),
      );
    } catch (e) {
      print('Group message handle error: $e');
    }
  }

  /// 处理输入状态事件
  void _handleTypingEvent(dynamic data) {
    try {
      final jsonData = data is Map<String, dynamic>
          ? data
          : json.decode(data.toString());
      final toUserId = jsonData['toUserId'];
      final isTyping = jsonData['isTyping'] ?? false;

      _typingController.add(
        TypingEvent(
          conversationId: _getConversationId(_currentUserId, toUserId),
          userId: jsonData['fromUserId']?.toString() ?? '',
          isTyping: isTyping,
        ),
      );
    } catch (e) {
      print('Typing event handle error: $e');
    }
  }

  /// 处理好友请求事件
  void _handleFriendRequestEvent(dynamic data) {
    try {
      final jsonData = data is Map<String, dynamic>
          ? data
          : json.decode(data.toString());

      _friendRequestController.add(
        FriendRequestEvent(
          requestId: jsonData['requestId']?.toString() ?? '',
          fromUserId: jsonData['fromUserId'] as int?,
          fromUsername: jsonData['fromUsername']?.toString(),
          fromNickname: jsonData['fromNickname']?.toString(),
          message: jsonData['message']?.toString(),
          avatar: jsonData['avatar']?.toString(),
        ),
      );
    } catch (e) {
      print('Friend request event handle error: $e');
    }
  }

  /// 生成会话ID（私聊）
  /// 格式: "1_" + min(userId, targetId) + "_" + max(userId, targetId)
  String _getConversationId(int? userId1, int? userId2) {
    if (userId1 == null || userId2 == null) {
      return 'unknown';
    }
    final ids = [userId1, userId2]..sort();
    return '1_${ids[0]}_${ids[1]}';
  }

  /// 确保连接状态，如果未连接则尝试重连
  Future<bool> _ensureConnected() async {
    if (isConnected) {
      return true;
    }

    print('WebSocket 未连接，尝试重连...');

    if (_token == null) {
      print('无法重连：token 为空');
      return false;
    }

    try {
      // 尝试重连
      await connect(_token!);

      // 等待连接建立（最多等待 3 秒）
      for (int i = 0; i < 30; i++) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (isConnected) {
          print('WebSocket 重连成功');
          return true;
        }
      }

      print('WebSocket 重连超时');
      return false;
    } catch (e) {
      print('WebSocket 重连失败: $e');
      return false;
    }
  }

  /// 发送私聊消息
  Future<void> sendChatMessage(int toUserId, String text) async {
    // 确保连接状态
    if (!await _ensureConnected()) {
      print('无法发送消息：WebSocket 连接失败');
      return;
    }

    try {
      final chatMessage = {
        'toUserId': toUserId,
        'msgType': MsgType.text.value,
        'content': {'msgType': MsgType.text.value, 'text': text},
        'timestamp': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };

      _socket!.emit('private_message', chatMessage);
      print('私聊消息已发送给 $toUserId');
    } catch (e) {
      print('发送私聊消息错误: $e');
    }
  }

  /// 发送群聊消息
  Future<void> sendGroupChatMessage(int groupId, String text) async {
    // 确保连接状态
    if (!await _ensureConnected()) {
      print('无法发送消息：WebSocket 连接失败');
      return;
    }

    try {
      final groupChatMessage = {
        'groupId': groupId,
        'content': {'msgType': MsgType.text.value, 'text': text},
        'timestamp': DateTime.now().millisecondsSinceEpoch ~/ 1000,
      };

      _socket!.emit('group_message', groupChatMessage);
      print('群聊消息已发送给群组 $groupId');
    } catch (e) {
      print('发送群聊消息错误: $e');
    }
  }

  /// 加入群组
  void joinGroup(int groupId) {
    if (!isConnected) return;

    try {
      _socket!.emit('join_group', {'groupId': groupId});
      print('加入群组: $groupId');
    } catch (e) {
      print('加入群组错误: $e');
    }
  }

  /// 离开群组
  void leaveGroup(int groupId) {
    if (!isConnected) return;

    try {
      _socket!.emit('leave_group', {'groupId': groupId});
      print('离开群组: $groupId');
    } catch (e) {
      print('离开群组错误: $e');
    }
  }

  /// 发送输入状态
  void sendTyping(int toUserId, bool isTyping) {
    if (!isConnected) return;

    try {
      _socket!.emit('typing', {'toUserId': toUserId, 'isTyping': isTyping});
    } catch (e) {
      print('发送输入状态错误: $e');
    }
  }

  /// 计划重连
  void _scheduleReconnect() {
    if (_reconnectAttempts >= _maxReconnectAttempts) {
      print('已达到最大重连次数（$_maxReconnectAttempts），停止重连');
      return;
    }

    _reconnectAttempts++;

    final delay = _getReconnectDelay();
    print(
      '${delay ~/ 1000}秒后尝试重连（第$_reconnectAttempts/$_maxReconnectAttempts次）...',
    );

    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(Duration(milliseconds: delay), () {
      if (!isConnected &&
          _token != null &&
          _reconnectAttempts <= _maxReconnectAttempts) {
        connect(_token!);
      }
    });
  }

  int _getReconnectDelay() {
    final delay = _initialReconnectDelay * (1 << (_reconnectAttempts - 1));
    return delay > _maxReconnectDelay ? _maxReconnectDelay : delay;
  }

  /// 断开 WebSocket 连接
  void disconnect() {
    print('=== WebSocketService.disconnect() START ===');

    _reconnectTimer?.cancel();
    _reconnectAttempts = 0;

    _socket?.disconnect();
    _socket?.dispose();
    _socket = null;

    _connectionController.add(false);

    print('=== WebSocketService.disconnect() END ===');
  }

  /// 处理Socket错误
  void _handleSocketError(dynamic data) {
    print('Socket error data: $data');

    if (data is Map) {
      final errorData = data as Map<String, dynamic>;
      if (errorData['status'] == 401 || errorData['code'] == 401) {
        _handleAuthError();
      }
    } else if (data is String) {
      final errorStr = data as String;
      if (errorStr.contains('401') ||
          errorStr.contains('unauthorized') ||
          errorStr.contains('token')) {
        _handleAuthError();
      }
    }
  }

  /// 处理连接错误
  void _handleConnectError(dynamic data) {
    print('Connect error data: $data');

    if (data is Map) {
      final errorData = data as Map<String, dynamic>;
      if (errorData['status'] == 401 || errorData['code'] == 401) {
        _handleAuthError();
        return;
      }
    } else if (data is String) {
      final errorStr = data as String;
      if (errorStr.contains('401') ||
          errorStr.contains('unauthorized') ||
          errorStr.contains('token')) {
        _handleAuthError();
        return;
      }
    }

    _connectionController.add(false);
    _scheduleReconnect();
  }

  /// 处理认证错误
  void _handleAuthError() {
    print(
      'WebSocket authentication error, clearing token and navigating to login',
    );
    AuthRepository().clear();
    disconnect();
    AppNavigator.showSnackBar('登录已过期，请重新登录');
    AppNavigator.navigateToLogin();
  }

  /// 释放资源
  void dispose() {
    disconnect();
    _messageController.close();
    _connectionController.close();
    _typingController.close();
    _onlineStatusController.close();
    _friendRequestController.close();
  }
}
