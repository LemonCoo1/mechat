/// 应用全局配置类
///
/// 集中管理应用的所有配置项，包括API地址、WebSocket地址、超时设置等
class AppConfig {
  static const String apiBaseUrl = 'http://localhost:8080';
  static const String wsBaseUrl = 'ws://localhost:8081';
  static const int connectTimeout = 10000;
  static const int receiveTimeout = 10000;
}
