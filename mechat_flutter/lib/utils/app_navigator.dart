import 'package:flutter/material.dart';

/// 全局导航管理器
///
/// 提供全局的Navigator访问，用于在非Widget上下文中进行页面跳转
class AppNavigator {
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  /// 获取当前上下文
  static BuildContext? get context => navigatorKey.currentContext;

  /// 跳转到登录页面并清除所有历史记录
  static void navigateToLogin() {
    final currentContext = context;
    if (currentContext != null) {
      Navigator.pushNamedAndRemoveUntil(
        currentContext,
        '/login',
        (route) => false,
      );
    }
  }

  /// 跳转到注册页面
  static void navigateToRegister() {
    final currentContext = context;
    if (currentContext != null) {
      Navigator.pushNamed(currentContext, '/register');
    }
  }

  /// 跳转到主页并清除所有历史记录
  static void navigateToHome() {
    final currentContext = context;
    if (currentContext != null) {
      Navigator.pushNamedAndRemoveUntil(currentContext, '/', (route) => false);
    }
  }

  /// 显示Toast提示
  static void showSnackBar(String message) {
    final currentContext = context;
    if (currentContext != null) {
      ScaffoldMessenger.of(currentContext).showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
    }
  }
}
