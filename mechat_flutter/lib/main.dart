import 'package:flutter/material.dart';
import 'app.dart';
import 'services/api_service.dart';
import 'services/websocket_service.dart';
import 'repositories/auth_repository.dart';
import 'config/app_config.dart';

/// 应用程序入口
///
/// 初始化必要的单例服务并启动应用
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  ApiService().init();
  WebSocketService().init(AppConfig.wsBaseUrl);

  runApp(const MeChatApp());
}
