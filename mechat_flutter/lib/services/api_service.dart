import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../repositories/auth_repository.dart';
import '../models/api_models.dart';
import '../utils/app_navigator.dart';

/// API 服务类（单例）
///
/// 封装所有 HTTP 请求，使用 Dio 进行网络通信
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  final AuthRepository _auth = AuthRepository();

  /// 初始化 Dio 实例并配置拦截器
  void init() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(milliseconds: AppConfig.connectTimeout),
        receiveTimeout: const Duration(milliseconds: AppConfig.receiveTimeout),
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // 添加 Token
          final token = await _auth.getValidToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          print('Request: ${options.method} ${options.uri}');
          print('Headers: ${options.headers}');
          print('Data: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('Response: ${response.statusCode} ${response.data}');
          return handler.next(response);
        },
        onError: (error, handler) {
          print('Error: ${error.message}');
          _handleError(error);
          return handler.next(error);
        },
      ),
    );
  }

  /// 处理请求错误
  ///
  /// 根据错误类型进行分类处理
  void _handleError(dynamic error) {
    if (error is DioException) {
      final dioError = error as DioException;
      switch (dioError.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          // 网络超时
          break;
        case DioExceptionType.badResponse:
          // 处理 401/403 等
          _handleAuthError(dioError.response?.statusCode);
          break;
        default:
          break;
      }
    }
  }

  /// 处理认证错误
  ///
  /// 当状态码为401时清除token并跳转到登录页面
  void _handleAuthError(int? statusCode) {
    if (statusCode == 401) {
      print('Token expired, clearing and navigating to login');
      _auth.clear();
      AppNavigator.showSnackBar('登录已过期，请重新登录');
      AppNavigator.navigateToLogin();
    }
  }

  /// 设置认证令牌
  void setToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
    _auth.saveToken(token);
  }

  /// 移除认证令牌
  void removeToken() {
    _dio.options.headers.remove('Authorization');
    _auth.saveToken('');
  }

  // ==================== 认证接口 ====================

  /// 用户注册
  ///
  /// 发送注册请求并保存返回的token和用户信息
  Future<ApiResponse<AuthResponse>> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/auth/register',
        data: request.toJson(),
      );

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => AuthResponse.fromJson(data),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final data = apiResponse.data!;
        // 注册成功，保存Token
        if (data.token != null) {
          await _auth.saveToken(data.token!);
        }
        if (data.user != null) {
          await _auth.saveUserInfo(data.user!, data.user!.id);
        }
      }

      return apiResponse;
    } catch (e) {
      print('Register error: $e');
      return ApiResponse<AuthResponse>(success: false, message: '注册失败');
    }
  }

  /// 用户登录
  ///
  /// 发送登录请求并保存返回的token和用户信息
  Future<ApiResponse<AuthResponse>> login(LoginRequest request) async {
    try {
      print('========== 发送登录请求 ==========');
      print('请求 URL: /auth/login');
      print('请求体: ${request.toJson()}');

      final response = await _dio.post('/auth/login', data: request.toJson());

      print('========== 后端响应 ==========');
      print('响应状态码: ${response.statusCode}');
      print('响应数据: ${response.data}');

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => AuthResponse.fromJson(data),
      );

      print('========== 解析后的 API 响应 ==========');
      print('success: ${apiResponse.success}');
      print('code: ${apiResponse.code}');
      print('data存在: ${apiResponse.data != null}');
      print('Token: ${apiResponse.data?.token}');

      if (apiResponse.success && apiResponse.data != null) {
        final data = apiResponse.data!;
        print('========== 登录成功，保存数据 ==========');
        print('apiResponse.data 类型: ${data.runtimeType}');

        // 检查 data 各字段
        print('data.success: ${data.success}');
        print('data.message: ${data.message}');
        print('data.token 类型: ${data.token.runtimeType}');
        print('data.token 值: ${data.token}');
        print('data.user 类型: ${data.user.runtimeType}');
        print('data.user 值: ${data.user}');

        // 登录成功，保存Token
        if (data.token != null && data.token!.isNotEmpty) {
          await _auth.saveToken(data.token!);
          print('✓ Token 已保存到 SharedPreferences');
        } else {
          print('✗ Token 为 null 或为空！');
        }

        if (data.user != null) {
          await _auth.saveUserInfo(data.user!, data.user!.id);
          print('✓ 用户信息已保存，userId: ${data.user!.id}');
        }
      }

      return apiResponse;
    } catch (e) {
      print('Login error: $e');
      return ApiResponse<AuthResponse>(success: false, message: '登录失败');
    }
  }

  /// 刷新访问令牌
  Future<ApiResponse<AuthResponse>> refreshToken() async {
    try {
      final response = await _dio.post('/auth/refresh');

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => AuthResponse.fromJson(data),
      );

      if (apiResponse.success && apiResponse.data != null) {
        final data = apiResponse.data!;
        if (data.token != null) {
          await _auth.saveToken(data.token!);
        }
      }

      return apiResponse;
    } catch (e) {
      print('Refresh token error: $e');
      return ApiResponse<AuthResponse>(success: false, message: '刷新失败');
    }
  }

  // ==================== 用户接口 ====================

  /// 获取用户信息
  Future<ApiResponse<User>> getUserInfo(int userId) async {
    try {
      final response = await _dio.get('/users/$userId');

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => User.fromJson(data),
      );

      return apiResponse;
    } catch (e) {
      print('Get user info error: $e');
      return ApiResponse(success: false, message: '获取用户信息失败');
    }
  }

  /// 搜索用户
  Future<ApiResponse<List<User>>> searchUsers(String keyword) async {
    try {
      final response = await _dio.get(
        '/users/search',
        queryParameters: {'keyword': keyword},
      );

      print('Search users response: ${response.data}');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<User>>.fromJson(
        response.data,
        (data) => list.map((e) => User.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Search users error: $e');
      return ApiResponse(success: false, message: '搜索用户失败');
    }
  }

  /// 获取用户好友列表
  Future<ApiResponse<List<User>>> getUserFriends(int userId) async {
    try {
      final response = await _dio.get('/users/friends/$userId');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<User>>.fromJson(
        response.data,
        (data) => list.map((e) => User.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get friends error: $e');
      return ApiResponse(success: false, message: '获取好友列表失败');
    }
  }

  // ==================== 好友接口 ====================

  /// 获取好友列表
  Future<ApiResponse<List<Friend>>> getFriendList() async {
    try {
      final response = await _dio.get('/friends');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<Friend>>.fromJson(
        response.data,
        (data) => list.map((e) => Friend.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get friend list error: $e');
      return ApiResponse(success: false, message: '获取好友列表失败');
    }
  }

  /// 发送好友申请
  Future<ApiResponse<String>> sendFriendRequest(
    int toUserId, {
    String? message,
  }) async {
    try {
      final response = await _dio.post(
        '/friends/request',
        data: {'toUserId': toUserId, 'message': message},
      );

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data?.toString() ?? '',
      );
    } catch (e) {
      print('Send friend request error: $e');
      return ApiResponse(success: false, message: '发送好友申请失败');
    }
  }

  /// 获取好友状态
  Future<ApiResponse<int>> getFriendStatus(int targetUserId) async {
    try {
      final response = await _dio.get('/friends/status/$targetUserId');

      return ApiResponse<int>.fromJson(response.data, (data) => data as int);
    } catch (e) {
      print('Get friend status error: $e');
      return ApiResponse(success: false, message: '获取好友状态失败');
    }
  }

  /// 接受好友申请
  Future<ApiResponse<String>> acceptFriendRequest(int requestId) async {
    try {
      final response = await _dio.post('/friends/request/$requestId/accept');

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data.toString(),
      );
    } catch (e) {
      print('Accept friend request error: $e');
      return ApiResponse(success: false, message: '接受好友申请失败');
    }
  }

  /// 拒绝好友申请
  Future<ApiResponse<String>> rejectFriendRequest(int requestId) async {
    try {
      final response = await _dio.post('/friends/request/$requestId/reject');

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data.toString(),
      );
    } catch (e) {
      print('Reject friend request error: $e');
      return ApiResponse(success: false, message: '拒绝好友申请失败');
    }
  }

  /// 获取好友申请列表
  Future<ApiResponse<List<FriendRequest>>> getFriendRequests() async {
    try {
      final response = await _dio.get('/friends/requests');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<FriendRequest>>.fromJson(
        response.data,
        (data) => list
            .map((e) => FriendRequest.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
    } catch (e) {
      print('Get friend requests error: $e');
      return ApiResponse(success: false, message: '获取好友请求失败');
    }
  }

  // ==================== 群组接口 ====================

  /// 创建群组
  Future<ApiResponse<ChatGroup>> createGroup(
    String name,
    String? description,
  ) async {
    try {
      final response = await _dio.post(
        '/groups',
        data: {'name': name, 'description': description},
      );

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => ChatGroup.fromJson(data),
      );

      return apiResponse;
    } catch (e) {
      print('Create group error: $e');
      return ApiResponse(success: false, message: '创建群组失败');
    }
  }

  /// 获取群组信息
  Future<ApiResponse<ChatGroup>> getGroupInfo(int groupId) async {
    try {
      final response = await _dio.get('/groups/$groupId');

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => ChatGroup.fromJson(data),
      );

      return apiResponse;
    } catch (e) {
      print('Get group info error: $e');
      return ApiResponse(success: false, message: '获取群组信息失败');
    }
  }

  /// 获取群组成员列表
  Future<ApiResponse<List<GroupMember>>> getGroupMembers(int groupId) async {
    try {
      final response = await _dio.get('/groups/$groupId/members');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<GroupMember>>.fromJson(
        response.data,
        (data) => list.map((e) => GroupMember.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get group members error: $e');
      return ApiResponse(success: false, message: '获取群成员失败');
    }
  }

  /// 添加群成员
  Future<ApiResponse<String>> addGroupMember(int groupId, int userId) async {
    try {
      final response = await _dio.post('/groups/$groupId/members/$userId');

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data.toString(),
      );
    } catch (e) {
      print('Add group member error: $e');
      return ApiResponse(success: false, message: '添加群成员失败');
    }
  }

  /// 移除群成员
  Future<ApiResponse<String>> removeGroupMember(int groupId, int userId) async {
    try {
      final response = await _dio.delete('/groups/$groupId/members/$userId');

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data.toString(),
      );
    } catch (e) {
      print('Remove group member error: $e');
      return ApiResponse(success: false, message: '移除群成员失败');
    }
  }

  /// 获取用户所在的群组列表
  Future<ApiResponse<List<ChatGroup>>> getUserGroups(int userId) async {
    try {
      final response = await _dio.get('/groups/user/$userId/detail');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<ChatGroup>>.fromJson(
        response.data,
        (data) => list.map((e) => ChatGroup.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get user groups error: $e');
      return ApiResponse(success: false, message: '获取群组列表失败');
    }
  }

  /// 创建群组（带成员）
  Future<ApiResponse<ChatGroup>> createGroupWithMembers({
    required String name,
    String? avatar,
    required List<int> memberIds,
  }) async {
    try {
      final response = await _dio.post(
        '/groups/with-members',
        data: {'name': name, 'avatar': avatar, 'memberIds': memberIds},
      );

      final apiResponse = ApiResponse.fromJson(
        response.data,
        (data) => ChatGroup.fromJson(data),
      );

      return apiResponse;
    } catch (e) {
      print('Create group with members error: $e');
      return ApiResponse(success: false, message: '创建群组失败');
    }
  }

  // ==================== 消息接口 ====================

  /// 获取私聊历史记录
  Future<ApiResponse<List<ChatMessage>>> getChatHistory(
    String conversationId, {
    int? page,
    int? size,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (size != null) queryParams['size'] = size;

      final response = await _dio.get(
        '/messages/chat/$conversationId',
        queryParameters: queryParams,
      );

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<ChatMessage>>.fromJson(
        response.data,
        (data) => list.map((e) => ChatMessage.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get chat history error: $e');
      return ApiResponse(success: false, message: '获取聊天记录失败');
    }
  }

  /// 获取群聊历史记录
  Future<ApiResponse<List<GroupMessage>>> getGroupChatHistory(
    int groupId, {
    int? page,
    int? size,
  }) async {
    try {
      final queryParams = <String, dynamic>{};
      if (page != null) queryParams['page'] = page;
      if (size != null) queryParams['size'] = size;

      final response = await _dio.get(
        '/messages/group/$groupId',
        queryParameters: queryParams,
      );

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<GroupMessage>>.fromJson(
        response.data,
        (data) => list.map((e) => GroupMessage.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get group chat history error: $e');
      return ApiResponse(success: false, message: '获取群聊记录失败');
    }
  }

  /// 获取指定时间之前的私聊历史记录（用于懒加载）
  Future<ApiResponse<List<ChatMessage>>> getChatHistoryBefore(
    String conversationId,
    DateTime beforeTime, {
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'beforeTime': beforeTime.toIso8601String(),
      };
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get(
        '/messages/chat/$conversationId/before',
        queryParameters: queryParams,
      );

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<ChatMessage>>.fromJson(
        response.data,
        (data) => list.map((e) => ChatMessage.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get chat history before error: $e');
      return ApiResponse(success: false, message: '获取历史消息失败');
    }
  }

  /// 获取指定时间之前的群聊历史记录（用于懒加载）
  Future<ApiResponse<List<GroupMessage>>> getGroupChatHistoryBefore(
    int groupId,
    DateTime beforeTime, {
    int? limit,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'beforeTime': beforeTime.toIso8601String(),
      };
      if (limit != null) queryParams['limit'] = limit;

      final response = await _dio.get(
        '/messages/group/$groupId/before',
        queryParameters: queryParams,
      );

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<GroupMessage>>.fromJson(
        response.data,
        (data) => list.map((e) => GroupMessage.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get group chat history before error: $e');
      return ApiResponse(success: false, message: '获取历史消息失败');
    }
  }

  // ==================== 文件上传 ====================

  /// 上传文件
  Future<ApiResponse<String>> uploadFile(
    String filePath, {
    void Function(int sent, int total)? onProgress,
  }) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(filePath),
      });

      final response = await _dio.post(
        '/files/upload',
        data: formData,
        onSendProgress: onProgress,
      );

      return ApiResponse<String>.fromJson(
        response.data,
        (data) => data.toString(),
      );
    } catch (e) {
      print('Upload file error: $e');
      return ApiResponse(success: false, message: '上传文件失败');
    }
  }

  // ==================== 会话接口 ====================

  /// 获取会话列表
  ///
  /// 返回用户的所有会话（不包含隐藏的），按置顶和更新时间排序
  Future<ApiResponse<List<Conversation>>> getConversationList() async {
    try {
      final response = await _dio.get('/conversations');

      final data = response.data;
      final listData = data['data'];
      final list = listData is List ? listData : [];

      return ApiResponse<List<Conversation>>.fromJson(
        response.data,
        (data) => list.map((e) => Conversation.fromJson(e)).toList(),
      );
    } catch (e) {
      print('Get conversation list error: $e');
      return ApiResponse(success: false, message: '获取会话列表失败');
    }
  }

  /// 清除会话的未读消息数
  ///
  /// 将指定会话的未读消息数设置为0
  Future<ApiResponse<void>> clearUnreadCount(String conversationId) async {
    try {
      final response = await _dio.post(
        '/conversations/clear-unread',
        queryParameters: {'conversationId': conversationId},
      );

      return ApiResponse<void>.fromJson(response.data, (data) {});
    } catch (e) {
      print('Clear unread count error: $e');
      return ApiResponse(success: false, message: '清除未读失败');
    }
  }

  /// 设置会话置顶状态
  ///
  /// 置顶的会话会在列表顶部显示
  Future<ApiResponse<void>> setConversationTop(
    String conversationId,
    bool isTop,
  ) async {
    try {
      final response = await _dio.put(
        '/conversations/$conversationId/top',
        queryParameters: {'isTop': isTop},
      );

      return ApiResponse<void>.fromJson(response.data, (data) {});
    } catch (e) {
      print('Set conversation top error: $e');
      return ApiResponse(success: false, message: '设置置顶失败');
    }
  }

  /// 设置会话免打扰状态
  ///
  /// 免打扰的会话不会推送消息通知
  Future<ApiResponse<void>> setConversationMute(
    String conversationId,
    bool isMute,
  ) async {
    try {
      final response = await _dio.put(
        '/conversations/$conversationId/mute',
        queryParameters: {'isMute': isMute},
      );

      return ApiResponse<void>.fromJson(response.data, (data) {});
    } catch (e) {
      print('Set conversation mute error: $e');
      return ApiResponse(success: false, message: '设置免打扰失败');
    }
  }

  /// 删除会话
  ///
  /// 物理删除会话记录，不会删除消息记录
  Future<ApiResponse<void>> deleteConversation(String conversationId) async {
    try {
      final response = await _dio.delete('/conversations/$conversationId');

      return ApiResponse<void>.fromJson(response.data, (data) {});
    } catch (e) {
      print('Delete conversation error: $e');
      return ApiResponse(success: false, message: '删除会话失败');
    }
  }

  /// 获取用户所有会话的总未读消息数
  ///
  /// 统计用户所有会话的未读消息总数
  Future<ApiResponse<int>> getTotalUnreadCount() async {
    try {
      final response = await _dio.get('/conversations/unread-total');

      return ApiResponse<int>.fromJson(
        response.data,
        (data) => data['totalUnread'] as int? ?? 0,
      );
    } catch (e) {
      print('Get total unread count error: $e');
      return ApiResponse(success: false, message: '获取未读数失败');
    }
  }

  /// 获取单个会话详情
  ///
  /// 获取指定会话的详细信息
  Future<ApiResponse<Conversation>> getConversation(
    String conversationId,
  ) async {
    try {
      final response = await _dio.get('/conversations/$conversationId');

      return ApiResponse<Conversation>.fromJson(
        response.data,
        (data) => Conversation.fromJson(data),
      );
    } catch (e) {
      print('Get conversation error: $e');
      return ApiResponse(success: false, message: '获取会话详情失败');
    }
  }
}
