# MeChat Flutter 客户端架构设计

## 1. 整体架构

### 1.1 架构分层

```
┌─────────────────────────────────────────────────────────┐
│                      Presentation Layer                  │
│                    (UI - Widgets & Screens)              │
├─────────────────────────────────────────────────────────┤
│                      Application Layer                   │
│                 (Controllers - Page/Widget)              │
├─────────────────────────────────────────────────────────┤
│                      Domain Layer                        │
│            (Providers - State Management)                │
├─────────────────────────────────────────────────────────┤
│                      Infrastructure Layer                │
│         (Repositories - Data Sources & Services)          │
├─────────────────────────────────────────────────────────┤
│                      Data Layer                          │
│            (Models - DTO & Entities)                     │
└─────────────────────────────────────────────────────────┘
```

### 1.2 项目目录结构

```
lib/
├── main.dart                    # 应用入口
├── app.dart                     # App根组件
│
├── core/                        # 核心模块
│   ├── constants/              # 常量定义
│   │   ├── app_constants.dart
│   │   ├── api_constants.dart
│   │   └── storage_constants.dart
│   ├── theme/                  # 主题配置
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   ├── router/                 # 路由管理
│   │   └── app_router.dart
│   ├── utils/                  # 工具类
│   │   ├── date_utils.dart
│   │   ├── string_utils.dart
│   │   ├── validator.dart
│   │   └── logger.dart
│   └── widgets/                # 通用组件
│       ├── stateless/
│       └── stateful/
│
├── data/                       # 数据层
│   ├── models/                 # 数据模型
│   │   ├── user/
│   │   │   ├── user.dart
│   │   │   └── user_profile_dto.dart
│   │   ├── message/
│   │   │   ├── chat_message.dart
│   │   │   └── conversation.dart
│   │   ├── friend/
│   │   └── group/
│   ├── repositories/           # 数据仓库
│   │   ├── auth_repository.dart
│   │   ├── user_repository.dart
│   │   ├── message_repository.dart
│   │   ├── friend_repository.dart
│   │   └── group_repository.dart
│   └── services/               # 网络服务
│       ├── api_service.dart
│       ├── websocket_service.dart
│       └── storage_service.dart
│
├── domain/                     # 领域层(业务逻辑)
│   ├── providers/              # Riverpod Providers
│   │   ├── auth_provider.dart
│   │   ├── user_provider.dart
│   │   ├── message_provider.dart
│   │   ├── friend_provider.dart
│   │   ├── group_provider.dart
│   │   └── websocket_provider.dart
│   └── usecases/               # 用例
│
└── presentation/                # 表现层
    ├── screens/                 # 页面
    │   ├── auth/               # 认证相关
    │   │   ├── login_screen.dart
    │   │   ├── register_screen.dart
    │   │   └── forgot_password_screen.dart
    │   ├── home/               # 首页
    │   │   ├── home_screen.dart
    │   │   └── main_page.dart
    │   ├── chat/               # 聊天相关
    │   │   ├── chat_list_screen.dart
    │   │   ├── chat_detail_screen.dart
    │   │   └── group_chat_screen.dart
    │   ├── contact/            # 通讯录
    │   │   ├── contact_screen.dart
    │   │   ├── friend_list_screen.dart
    │   │   └── group_list_screen.dart
    │   ├── profile/            # 个人中心
    │   │   ├── profile_screen.dart
    │   │   ├── edit_profile_screen.dart
    │   │   └── settings_screen.dart
    │   └── friend/             # 好友相关
    │       ├── add_friend_screen.dart
    │       ├── friend_request_screen.dart
    │       └── friend_info_screen.dart
    │
    ├── controllers/            # 页面控制器
    │   ├── auth_controller.dart
    │   ├── chat_controller.dart
    │   └── profile_controller.dart
    │
    └── widgets/                # 页面组件
        ├── chat/
        │   ├── message_item_widget.dart
        │   ├── input_bar_widget.dart
        │   └── voice_record_widget.dart
        ├── common/
        │   ├── avatar_widget.dart
        │   ├── image_preview_widget.dart
        │   └── loading_widget.dart
        └── contact/
            ├── contact_item_widget.dart
            └── group_item_widget.dart

assets/                         # 资源文件
├── images/                     # 图片
├── icons/                      # 图标
└── animations/                 # 动画
```

---

## 2. 状态管理

### 2.1 Riverpod 架构

使用 `Riverpod` 2.x 作为状态管理方案。

#### Provider 类型

| Provider类型 | 用途 | 示例 |
|------------|------|------|
| Provider | 只读不可变 | App配置、常量 |
| StateProvider | 简单状态 | UI状态、筛选条件 |
| StateNotifierProvider | 复杂状态 | 用户状态、消息列表 |
| FutureProvider | 异步数据 | API请求结果 |
| StreamProvider | 流式数据 | WebSocket消息流 |
| AsyncNotifierProvider | 异步状态管理 | 登录、数据加载 |

### 2.2 核心Provider示例

#### 认证Provider

```dart
// lib/domain/providers/auth_provider.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_provider.g.dart';

@riverpod
class AuthState {
  final bool isAuthenticated;
  final User? currentUser;
  final String? accessToken;

  AuthState({
    required this.isAuthenticated,
    this.currentUser,
    this.accessToken,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    User? currentUser,
    String? accessToken,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      currentUser: currentUser ?? this.currentUser,
      accessToken: accessToken ?? this.accessToken,
    );
  }
}

@riverpod
class AuthNotifier extends _$AuthNotifier {
  @override
  AuthState build() {
    return AuthState(isAuthenticated: false);
  }

  Future<void> login(String username, String password) async {
    state = state.copyWith(isAuthenticated: false);
    try {
      final authRepository = ref.read(authRepositoryProvider);
      final result = await authRepository.login(username, password);
      state = AuthState(
        isAuthenticated: true,
        currentUser: result.user,
        accessToken: result.accessToken,
      );
    } catch (e) {
      // 处理错误
    }
  }

  Future<void> logout() async {
    final authRepository = ref.read(authRepositoryProvider);
    await authRepository.logout();
    state = AuthState(isAuthenticated: false);
  }
}
```

#### 消息Provider

```dart
@riverpod
class ChatNotifier extends _$ChatNotifier {
  @override
  AsyncValue<List<ChatMessage>> build(long conversationId) {
    _loadMessages();
    return const AsyncValue.loading();
  }

  Future<void> _loadMessages() async {
    state = const AsyncValue.loading();
    try {
      final messageRepo = ref.read(messageRepositoryProvider);
      final messages = await messageRepo.getMessages(conversationId);
      state = AsyncValue.data(messages);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> sendMessage({
    required MessageType type,
    required Map<String, dynamic> content,
  }) async {
    final messageRepo = ref.read(messageRepositoryProvider);
    await messageRepo.sendMessage(
      conversationId: conversationId,
      type: type,
      content: content,
    );
    // 刷新消息列表
    _loadMessages();
  }

  Future<void> loadMoreMessages() async {
    // 加载更多历史消息
  }
}
```

### 2.3 Provider组织结构

```dart
// lib/domain/providers/providers.dart
// 导出所有Provider
export 'auth_provider.dart';
export 'user_provider.dart';
export 'message_provider.dart';
export 'friend_provider.dart';
export 'group_provider.dart';
export 'websocket_provider.dart';
```

---

## 3. 网络层设计

### 3.1 API服务

```dart
// lib/data/services/api_service.dart
import 'package:dio/dio.dart';

class ApiService {
  late final Dio _dio;

  ApiService() {
    _dio = Dio(BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
      },
    ));

    _setupInterceptors();
  }

  void _setupInterceptors() {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // 添加Token
          final token = StorageService.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (error, handler) {
          // Token过期处理
          if (error.response?.statusCode == 401) {
            _handleTokenExpired();
          }
          return handler.next(error);
        },
      ),
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) {
    return _dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data}) {
    return _dio.post(path, data: data);
  }

  Future<Response> put(String path, {dynamic data}) {
    return _dio.put(path, data: data);
  }

  Future<Response> delete(String path) {
    return _dio.delete(path);
  }
}
```

### 3.2 WebSocket服务

```dart
// lib/data/services/websocket_service.dart
import 'dart:async';
import 'package:web_socket_channel/web_socket_channel.dart';

class WebSocketService {
  WebSocketChannel? _channel;
  final StreamController<WsMessage> _messageController =
      StreamController<WsMessage>.broadcast();

  Stream<WsMessage> get messageStream => _messageController.stream;

  Future<void> connect(String token) async {
    final wsUrl = Uri.parse('${ApiConstants.wsUrl}?token=$token');
    _channel = WebSocketChannel.connect(wsUrl);

    _channel!.stream.listen(
      (data) {
        final message = WsMessage.fromJson(jsonDecode(data));
        _messageController.add(message);
      },
      onError: (error) {
        AppLogger.error('WebSocket error: $error');
      },
      onDone: () {
        AppLogger.info('WebSocket connection closed');
        // 尝试重连
      },
    );

    // 启动心跳
    _startHeartbeat();
  }

  void send(WsMessage message) {
    if (_channel != null) {
      _channel!.sink.add(jsonEncode(message.toJson()));
    }
  }

  void disconnect() {
    _channel?.sink.close();
    _heartbeatTimer?.cancel();
  }

  Timer? _heartbeatTimer;

  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => send(WsMessage(type: 'ping')),
    );
  }
}
```

### 3.3 存储服务

```dart
// lib/data/services/storage_service.dart
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _tokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _userInfoKey = 'user_info';

  // SharedPreferences存储轻量数据
  static Future<SharedPreferences> get _prefs async =>
      await SharedPreferences.getInstance();

  // Hive存储复杂对象
  static late Box _messageBox;
  static late Box _userBox;

  static Future<void> init() async {
    await Hive.initFlutter();
    _messageBox = await Hive.openBox('messages');
    _userBox = await Hive.openBox('users');
  }

  // Token操作
  static Future<void> setToken(String token) async {
    final prefs = await _prefs;
    await prefs.setString(_tokenKey, token);
  }

  static Future<String?> getToken() async {
    final prefs = await _prefs;
    return prefs.getString(_tokenKey);
  }

  static Future<void> removeToken() async {
    final prefs = await _prefs;
    await prefs.remove(_tokenKey);
  }

  // 消息缓存
  static Future<void> cacheMessages(String conversationId, List<ChatMessage> messages) async {
    await _messageBox.put(conversationId, messages);
  }

  static Future<List<ChatMessage>> getCachedMessages(String conversationId) async {
    return await _messageBox.get(conversationId, defaultValue: []);
  }
}
```

---

## 4. UI组件设计

### 4.1 页面结构

#### 主页面框架

```dart
// lib/presentation/screens/home/main_page.dart
class MainPage extends ConsumerStatefulWidget {
  @override
  ConsumerState<MainPage> createState() => _MainPageState();
}

class _MainPageState extends ConsumerState<MainPage> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const ChatListScreen(),
    const ContactScreen(),
    const DiscoverScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline),
            activeIcon: Icon(Icons.chat_bubble),
            label: '聊天',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.contacts_outlined),
            activeIcon: Icon(Icons.contacts),
            label: '通讯录',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.explore_outlined),
            activeIcon: Icon(Icons.explore),
            label: '发现',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person),
            label: '我的',
          ),
        ],
      ),
    );
  }
}
```

#### 聊天详情页

```dart
// lib/presentation/screens/chat/chat_detail_screen.dart
class ChatDetailScreen extends ConsumerStatefulWidget {
  final long conversationId;
  final String? targetName;

  const ChatDetailScreen({
    required this.conversationId,
    this.targetName,
    super.key,
  });

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _textController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final messagesAsync = ref.watch(chatNotifierProvider(widget.conversationId));

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.targetName ?? '聊天'),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.more_horiz)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: messagesAsync.when(
              data: (messages) => ListView.builder(
                controller: _scrollController,
                reverse: true,
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return MessageItemWidget(message: messages[index]);
                },
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, st) => Center(child: Text('加载失败: $e')),
            ),
          ),
          MessageInputBar(
            controller: _textController,
            onSend: _handleSendMessage,
          ),
        ],
      ),
    );
  }

  void _handleSendMessage(String text) {
    ref.read(chatNotifierProvider(widget.conversationId).notifier).sendMessage(
      type: MessageType.text,
      content: {'text': text},
    );
    _textController.clear();
  }
}
```

### 4.2 通用组件

#### 头像组件

```dart
// lib/presentation/widgets/common/avatar_widget.dart
class AvatarWidget extends StatelessWidget {
  final String? url;
  final String? name;
  final double size;

  const AvatarWidget({
    this.url,
    this.name,
    this.size = 40,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.primary.withOpacity(0.1),
      ),
      child: url != null && url!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(size / 2),
              child: CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (context, url) => _buildPlaceholder(),
                errorWidget: (context, url, error) => _buildPlaceholder(),
              ),
            )
          : _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Center(
      child: Text(
        name?.substring(0, 1).toUpperCase() ?? '?',
        style: TextStyle(
          color: AppColors.primary,
          fontSize: size / 2,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
```

#### 消息输入组件

```dart
// lib/presentation/widgets/chat/input_bar_widget.dart
class MessageInputBar extends StatefulWidget {
  final TextEditingController controller;
  final Function(String) onSend;

  const MessageInputBar({
    required this.controller,
    required this.onSend,
    super.key,
  });

  @override
  State<MessageInputBar> createState() => _MessageInputBarState();
}

class _MessageInputBarState extends State<MessageInputBar> {
  bool _isKeyboardVisible = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade300)),
      ),
      child: SafeArea(
        child: Row(
          children: [
            IconButton(
              onPressed: _handleVoiceInput,
              icon: const Icon(Icons.mic),
            ),
            Expanded(
              child: TextField(
                controller: widget.controller,
                decoration: const InputDecoration(
                  hintText: '输入消息...',
                  border: InputBorder.none,
                ),
                maxLines: 4,
                minLines: 1,
              ),
            ),
            IconButton(
              onPressed: _handleEmoji,
              icon: const Icon(Icons.emoji_emotions_outlined),
            ),
            IconButton(
              onPressed: _handleMore,
              icon: const Icon(Icons.add_circle_outline),
            ),
            IconButton(
              onPressed: widget.controller.text.isNotEmpty
                  ? () => widget.onSend(widget.controller.text)
                  : null,
              icon: const Icon(Icons.send),
            ),
          ],
        ),
      ),
    );
  }

  void _handleVoiceInput() {}
  void _handleEmoji() {}
  void _handleMore() {}
}
```

---

## 5. 路由管理

### 5.1 路由配置

```dart
// lib/core/router/app_router.dart
import 'package:go_router/go_router.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/login',
    redirect: (context, state) {
      final isAuthenticated = false; // 从Provider获取
      final isLoginRoute = state.matchedLocation == '/login';

      if (!isAuthenticated && !isLoginRoute) {
        return '/login';
      }
      if (isAuthenticated && isLoginRoute) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        name: 'register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const MainPage(),
        routes: [
          GoRoute(
            path: 'chat/:id',
            name: 'chat_detail',
            builder: (context, state) {
              final id = long.parse(state.pathParameters['id']!);
              return ChatDetailScreen(conversationId: id);
            },
          ),
          GoRoute(
            path: 'profile/:id',
            name: 'user_profile',
            builder: (context, state) {
              final id = long.parse(state.pathParameters['id']!);
              return UserProfileScreen(userId: id);
            },
          ),
        ],
      ),
    ],
  );
}
```

---

## 6. 主题设计

### 6.1 颜色规范

```dart
// lib/core/theme/app_colors.dart
class AppColors {
  // 主色调
  static const Color primary = Color(0xFF007AFF);
  static const Color primaryDark = Color(0xFF0051D5);
  static const Color primaryLight = Color(0xFF5AC8FA);

  // 背景色
  static const Color background = Color(0xFFF5F5F5);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color chatBackground = Color(0xFFEFEFEF);

  // 文字颜色
  static const Color textPrimary = Color(0xFF000000);
  static const Color textSecondary = Color(0xFF666666);
  static const Color textHint = Color(0xFF999999);

  // 消息气泡颜色
  static const Color messageSelf = Color(0xFF95EC69);
  static const Color messageOther = Color(0xFFFFFFFF);

  // 状态颜色
  static const Color success = Color(0xFF34C759);
  static const Color warning = Color(0xFFFF9500);
  static const Color error = Color(0xFFFF3B30);
  static const Color info = Color(0xFF5AC8FA);
}
```

### 6.2 主题配置

```dart
// lib/core/theme/app_theme.dart
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.background,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.cardBackground,
        foregroundColor: AppColors.textPrimary,
        elevation: 0,
      ),
      textTheme: _textTheme,
    );
  }

  static TextTheme get _textTheme => const TextTheme(
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
        bodyMedium: TextStyle(
          fontSize: 14,
          color: AppColors.textPrimary,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          color: AppColors.textSecondary,
        ),
      );
}
```

---

## 7. 数据模型

### 7.1 用户模型

```dart
// lib/data/models/user/user.dart
class User {
  final long userId;
  final String username;
  final String? nickname;
  final String? avatar;
  final int? gender;
  final String? signature;

  User({
    required this.userId,
    required this.username,
    this.nickname,
    this.avatar,
    this.gender,
    this.signature,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['user_id'],
      username: json['username'],
      nickname: json['nickname'],
      avatar: json['avatar'],
      gender: json['gender'],
      signature: json['signature'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'user_id': userId,
      'username': username,
      'nickname': nickname,
      'avatar': avatar,
      'gender': gender,
      'signature': signature,
    };
  }

  String get displayName => nickname ?? username;
}
```

### 7.2 消息模型

```dart
// lib/data/models/message/chat_message.dart
enum MessageType {
  text(1),
  image(2),
  audio(3),
  video(4),
  file(5),
  location(6),
  system(7);

  final int value;
  const MessageType(this.value);

  static MessageType fromValue(int value) {
    return MessageType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => MessageType.text,
    );
  }
}

class ChatMessage {
  final long msgId;
  final long conversationId;
  final long fromUserId;
  final long? toUserId;
  final MessageType msgType;
  final MessageContent content;
  final DateTime sendTime;
  final bool isRead;

  ChatMessage({
    required this.msgId,
    required this.conversationId,
    required this.fromUserId,
    this.toUserId,
    required this.msgType,
    required this.content,
    required this.sendTime,
    this.isRead = false,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      msgId: json['msg_id'],
      conversationId: json['conversation_id'],
      fromUserId: json['from_user_id'],
      toUserId: json['to_user_id'],
      msgType: MessageType.fromValue(json['msg_type']),
      content: MessageContent.fromJson(json['content']),
      sendTime: DateTime.parse(json['send_time']),
      isRead: json['is_read'] ?? false,
    );
  }
}

class MessageContent {
  final String? text;
  final String? url;
  final String? thumbnailUrl;
  final int? width;
  final int? height;
  final int? duration;
  final String? fileName;
  final int? fileSize;

  MessageContent({
    this.text,
    this.url,
    this.thumbnailUrl,
    this.width,
    this.height,
    this.duration,
    this.fileName,
    this.fileSize,
  });

  factory MessageContent.fromJson(Map<String, dynamic> json) {
    return MessageContent(
      text: json['text'],
      url: json['url'],
      thumbnailUrl: json['thumbnail_url'],
      width: json['width'],
      height: json['height'],
      duration: json['duration'],
      fileName: json['file_name'],
      fileSize: json['file_size'],
    );
  }
}
```

---

## 8. 依赖配置

### 8.1 pubspec.yaml

```yaml
dependencies:
  flutter:
    sdk: flutter

  # UI
  cupertino_icons: ^1.0.8
  cached_network_image: ^3.3.1
  image_picker: ^1.0.7

  # 状态管理
  flutter_riverpod: ^2.4.9
  riverpod_annotation: ^2.3.3

  # 网络
  dio: ^5.4.0
  web_socket_channel: ^2.4.0

  # 本地存储
  hive_flutter: ^1.1.0
  shared_preferences: ^2.2.2

  # 路由
  go_router: ^13.0.1

  # 工具
  intl: ^0.19.0
  logger: ^2.0.2
  path_provider: ^2.1.2

  # 多媒体
  image_gallery_saver: ^2.0.3
  permission_handler: ^11.2.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1
  riverpod_generator: ^2.3.9
  build_runner: ^2.4.8
  freezed: ^2.4.6
  json_serializable: ^6.7.1
```

---

## 9. 性能优化

### 9.1 列表优化

```dart
// 使用ListView.builder代替ListView
ListView.builder(
  itemCount: messages.length,
  itemBuilder: (context, index) {
    return MessageItemWidget(message: messages[index]);
  },
  // 添加缓存extent
  cacheExtent: 500,
)

// 消息列表使用时间戳key
key: ValueKey(message.msgId)
```

### 9.2 图片缓存

```dart
CachedNetworkImage(
  imageUrl: message.avatar,
  placeholder: (context, url) => CircularProgressIndicator(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  // 使用内存缓存
  memCacheWidth: 200,
  memCacheHeight: 200,
)
```

### 9.3 消息分页加载

```dart
class ChatNotifier extends StateNotifier<ChatState> {
  final List<ChatMessage> _allMessages = [];
  int _currentPage = 1;
  final int _pageSize = 20;

  Future<void> loadMoreMessages() async {
    final newMessages = await messageRepo.getMessages(
      conversationId,
      page: ++_currentPage,
      pageSize: _pageSize,
    );
    _allMessages.addAll(newMessages);
    state = state.copyWith(messages: _allMessages);
  }
}
```
