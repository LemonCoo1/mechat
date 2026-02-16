import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/api_models.dart';

/// 认证仓储类（单例）
///
/// 负责管理用户认证信息的本地持久化，包括 token 和用户信息
class AuthRepository {
  static const String _keyToken = 'auth_token';
  static const String _keyUserId = 'auth_user_id';
  static const String _keyUser = 'auth_user';
  static const String _keyRefreshToken = 'auth_refresh_token';

  static final AuthRepository _instance = AuthRepository._internal();
  factory AuthRepository() => _instance;
  AuthRepository._internal();

  SharedPreferences? _prefsInstance;

  Future<SharedPreferences> get prefs async {
    if (_prefsInstance == null) {
      _prefsInstance = await SharedPreferences.getInstance();
    }
    return _prefsInstance!;
  }

  // ==================== Token 管理 ====================

  /// 保存访问令牌
  Future<void> saveToken(String token) async {
    print('========== AuthRepository.saveToken ==========');
    print('运行平台: ${kIsWeb ? "Web" : "Mobile"}');
    print('准备保存 Token，长度: ${token.length}');

    final storage = await prefs;
    print('SharedPreferences 实例获取成功');

    try {
      await storage.setString(_keyToken, token);
      print('✓ Token 已调用 setString');

      // 验证保存
      final saved = await storage.getString(_keyToken);
      print('验证保存 - Token ${saved ?? "为 null"}');

      if (saved == token) {
        print('✓ Token 保存成功并验证一致');
      } else {
        print('✗ Token 保存后验证失败');
        final expectedPreview = token.length > 20
            ? token.substring(0, 20)
            : token;
        final actualPreview = saved != null && saved!.length > 20
            ? saved!.substring(0, 20)
            : saved;
        print('期望: $expectedPreview...');
        print('实际: $actualPreview...');
      }

      // Web 平台额外验证 - 使用 localStorage
      if (kIsWeb) {
        print('Web 平台 - 检查 localStorage...');
        final webToken = storage.get(_keyToken);
        print('localStorage 中的 token: ${webToken ?? "null"}');
      }
    } catch (e) {
      print('✗ Token 保存异常: $e');
      rethrow;
    }
  }

  /// 保存刷新令牌
  Future<void> saveRefreshToken(String token) async {
    final storage = await prefs;
    await storage.setString(_keyRefreshToken, token);
  }

  /// 获取访问令牌
  Future<String?> getToken() async {
    final storage = await prefs;
    return storage.getString(_keyToken);
  }

  /// 获取刷新令牌
  Future<String?> getRefreshToken() async {
    final storage = await prefs;
    return storage.getString(_keyRefreshToken);
  }

  /// 获取有效的令牌
  ///
  /// 如果令牌不存在或为空则返回 null
  Future<String?> getValidToken() async {
    final storage = await prefs;
    final token = storage.getString(_keyToken);

    print('========== AuthRepository.getValidToken ==========');
    print('从 SharedPreferences 读取 token: ${token ?? "null"}');
    print('Token 长度: ${token?.length ?? 0}');

    if (token != null && token!.isNotEmpty) {
      print('✓ Token 有效，长度: ${token!.length}');
      return token;
    }

    print('✗ Token 无效或为空');
    // TODO: Try refresh token if expired
    return null;
  }

  // ==================== 用户信息管理 ====================

  /// 保存用户信息
  Future<void> saveUserInfo(User user, int userId) async {
    final storage = await prefs;
    await storage.setInt(_keyUserId, userId);
    await storage.setString(_keyUser, jsonEncode(user.toJson()));
  }

  /// 获取用户ID
  Future<int?> getUserId() async {
    final storage = await prefs;
    return storage.getInt(_keyUserId);
  }

  /// 获取用户信息
  Future<User?> getUserInfo() async {
    final storage = await prefs;
    final userJson = storage.getString(_keyUser);
    if (userJson != null && userJson!.isNotEmpty) {
      try {
        return User.fromJson(jsonDecode(userJson!));
      } catch (e) {
        print('解析用户信息失败: $e');
        return null;
      }
    }
    return null;
  }

  // ==================== 登出清理 ====================

  /// 清除所有认证信息
  Future<void> clear() async {
    final storage = await prefs;
    await storage.remove(_keyToken);
    await storage.remove(_keyRefreshToken);
    await storage.remove(_keyUserId);
    await storage.remove(_keyUser);
  }

  /// 检查用户是否已登录
  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token!.isNotEmpty;
  }

  // ==================== 辅助方法 ====================

  /// 将用户对象转换为JSON字符串
  String userToJson(User user) {
    return user.toJson().toString();
  }

  /// 检查令牌是否已过期
  bool isTokenExpired(String token) {
    // TODO: Implement JWT expiration check
    return false;
  }
}
