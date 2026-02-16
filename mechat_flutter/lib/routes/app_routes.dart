import 'package:flutter/material.dart';
import '../ui/screens/splash/splash_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/auth/register_screen.dart';
import '../ui/screens/home/main_screen.dart';
import '../ui/screens/user/search_user_screen.dart';
import '../ui/screens/friend/friend_requests_screen.dart';
import '../ui/screens/home/chat_list_screen.dart';
import '../ui/screens/home/contacts_screen.dart';
import '../ui/screens/home/profile_screen.dart';
import '../ui/screens/settings/settings_screen.dart';
import '../ui/screens/settings/edit_profile_screen.dart';
import '../ui/screens/chat/chat_detail_screen.dart';
import '../ui/screens/search/search_screen.dart';
import '../ui/screens/user/user_profile_screen.dart';
import '../ui/screens/chat/group_chat_screen.dart';
import '../ui/screens/group/group_list_screen.dart';
import '../ui/screens/group/create_group_screen.dart';

/// 应用路由管理类
///
/// 定义所有路由名称，提供路由生成和导航辅助方法
class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String chatDetail = '/chat';
  static const String groupChat = '/group-chat';
  static const String groupList = '/group-list';
  static const String createGroup = '/create-group';
  static const String userProfile = '/user';
  static const String settings = '/settings';
  static const String editProfile = '/edit-profile';
  static const String search = '/search';
  static const String searchUser = '/search-user';
  static const String friendRequests = '/friend-requests';

  /// 路由生成器
  ///
  /// 根据路由名称创建对应的页面路由
  static Route<dynamic> generateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case splash:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: routeSettings,
        );

      case home:
        return MaterialPageRoute(
          builder: (_) => const MainScreen(),
          settings: routeSettings,
        );

      case login:
        return MaterialPageRoute(
          builder: (_) => LoginScreen(
            phone: routeSettings.arguments != null
                ? routeSettings.arguments as String
                : null,
          ),
          settings: routeSettings,
        );

      case register:
        return MaterialPageRoute(
          builder: (_) => const RegisterScreen(),
          settings: routeSettings,
        );

      case settings:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: routeSettings,
        );

      case editProfile:
        return MaterialPageRoute(
          builder: (_) => const EditProfileScreen(),
          settings: routeSettings,
        );

      case search:
        return MaterialPageRoute(
          builder: (_) => const SearchScreen(),
          settings: routeSettings,
        );

      case chatDetail:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final chatId = args?['chatId'] ?? '';
        final chatType = args?['chatType'] ?? 'single';
        final targetUserId = args?['targetUserId'];
        final targetName = args?['targetName'];
        final targetAvatar = args?['targetAvatar'];
        return MaterialPageRoute(
          builder: (_) => ChatDetailScreen(
            chatId: chatId,
            chatType: chatType,
            targetUserId: targetUserId,
            targetName: targetName,
            targetAvatar: targetAvatar,
          ),
          settings: routeSettings,
        );

      case groupChat:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final groupId = args?['groupId'] ?? '';
        return MaterialPageRoute(
          builder: (_) => GroupChatScreen(groupId: groupId),
          settings: routeSettings,
        );

      case userProfile:
        final args = routeSettings.arguments as Map<String, dynamic>?;
        final userId = args?['userId'] ?? 0;
        return MaterialPageRoute(
          builder: (_) => UserProfileScreen(userId: userId),
          settings: routeSettings,
        );

      case searchUser:
        return MaterialPageRoute(
          builder: (_) => const SearchUserScreen(),
          settings: routeSettings,
        );

      case friendRequests:
        return MaterialPageRoute(
          builder: (_) => const FriendRequestsScreen(),
          settings: routeSettings,
        );

      case groupList:
        return MaterialPageRoute(
          builder: (_) => const GroupListScreen(),
          settings: routeSettings,
        );

      case createGroup:
        return MaterialPageRoute(
          builder: (_) => const CreateGroupScreen(),
          settings: routeSettings,
        );

      default:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: routeSettings,
        );
    }
  }

  static void navigateToLogin(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, login, (route) => false);
  }

  static void navigateToRegister(BuildContext context) {
    Navigator.pushNamed(context, register);
  }

  static void navigateToHome(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, home, (route) => false);
  }

  static void navigateToChat(
    BuildContext context, {
    required String chatId,
    String chatType = 'single',
    Map<String, dynamic>? arguments,
  }) {
    Navigator.pushNamed(
      context,
      chatDetail,
      arguments: {'chatId': chatId, 'chatType': chatType, ...?arguments},
    );
  }

  static void navigateToGroupChat(
    BuildContext context, {
    required String groupId,
    Map<String, dynamic>? arguments,
  }) {
    Navigator.pushNamed(
      context,
      groupChat,
      arguments: {'groupId': groupId, ...?arguments},
    );
  }

  static void navigateToUserProfile(
    BuildContext context, {
    required int userId,
    Map<String, dynamic>? arguments,
  }) {
    Navigator.pushNamed(
      context,
      userProfile,
      arguments: {'userId': userId, ...?arguments},
    );
  }

  static void navigateToSettings(BuildContext context) {
    Navigator.pushNamed(context, settings);
  }

  static void navigateToEditProfile(BuildContext context) {
    Navigator.pushNamed(context, editProfile);
  }

  static void navigateToSearch(BuildContext context) {
    Navigator.pushNamed(context, search);
  }
}
