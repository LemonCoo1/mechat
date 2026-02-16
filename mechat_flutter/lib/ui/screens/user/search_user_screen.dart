import 'package:flutter/material.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../models/api_models.dart';
import '../../../services/api_service.dart';
import '../../../repositories/auth_repository.dart';

enum FriendStatus { canAdd, alreadyFriend, requestSent, requestReceived }

class SearchUserScreen extends StatefulWidget {
  const SearchUserScreen({super.key});

  @override
  State<SearchUserScreen> createState() => _SearchUserScreenState();
}

class _SearchUserScreenState extends State<SearchUserScreen>
    with SingleTickerProviderStateMixin {
  final _searchController = TextEditingController();
  List<User> searchResults = [];
  Map<int, FriendStatus> friendStatuses = {};
  bool _isSearching = false;
  int? _currentUserId;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: AppAnimations.easeOutCubic,
      ),
    );

    _fadeController.forward();
    _loadCurrentUserId();
  }

  Future<void> _loadCurrentUserId() async {
    _currentUserId = await AuthRepository().getUserId();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _searchUsers(String keyword) async {
    if (keyword.isEmpty) {
      setState(() {
        searchResults = [];
        friendStatuses = {};
      });
      return;
    }

    setState(() {
      _isSearching = true;
      searchResults = [];
      friendStatuses = {};
    });

    try {
      final response = await ApiService().searchUsers(keyword);
      if (response.success && response.data != null) {
        final results = response.data!
            .where((u) => u.id != _currentUserId)
            .toList();
        setState(() => searchResults = results);

        for (var user in results) {
          _loadFriendStatus(user.id);
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '搜索失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Search users error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('搜索失败: $e'), backgroundColor: AppColors.error),
        );
      }
    } finally {
      setState(() => _isSearching = false);
    }
  }

  Future<void> _loadFriendStatus(int userId) async {
    try {
      final response = await ApiService().getFriendStatus(userId);
      if (response.success && response.data != null) {
        final statusCode = response.data!;
        FriendStatus status;
        switch (statusCode) {
          case 1:
            status = FriendStatus.alreadyFriend;
            break;
          case 2:
            status = FriendStatus.requestSent;
            break;
          case 3:
            status = FriendStatus.requestReceived;
            break;
          default:
            status = FriendStatus.canAdd;
        }
        setState(() => friendStatuses[userId] = status);
      }
    } catch (e) {
      print('Load friend status error: $e');
    }
  }

  Future<void> _showAddFriendDialog(User user) async {
    final messageController = TextEditingController(text: '你好，我想添加你为好友');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        title: Text('发送好友请求', style: AppTextStyles.titleMedium),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundImage: user.avatar != null
                      ? NetworkImage(user.avatar!)
                      : null,
                  child: user.avatar == null
                      ? Text(
                          (user.nickname ?? user.username)[0].toUpperCase(),
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.primary,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.nickname ?? user.username,
                        style: AppTextStyles.titleMedium,
                      ),
                      if (user.phone != null)
                        Text(
                          user.phone!,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('验证消息', style: AppTextStyles.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            TextField(
              controller: messageController,
              maxLines: 3,
              maxLength: 50,
              decoration: InputDecoration(
                hintText: '请输入验证消息',
                hintStyle: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textHint,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  borderSide: const BorderSide(color: AppColors.outline),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
                  borderSide: const BorderSide(
                    color: AppColors.primary,
                    width: 2,
                  ),
                ),
                filled: true,
                fillColor: AppColors.surfaceVariant.withOpacity(0.3),
                counterStyle: AppTextStyles.bodySmall.copyWith(
                  color: AppColors.textHint,
                ),
              ),
              style: AppTextStyles.bodyMedium,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              '取消',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
            ),
            child: const Text('发送'),
          ),
        ],
      ),
    );

    if (result == true) {
      _sendFriendRequest(user, messageController.text);
    }
  }

  Future<void> _sendFriendRequest(User user, String message) async {
    try {
      final response = await ApiService().sendFriendRequest(
        user.id,
        message: message,
      );
      if (response.success) {
        setState(() => friendStatuses[user.id] = FriendStatus.requestSent);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('好友请求已发送'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '发送失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Send friend request error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('发送失败: $e'), backgroundColor: AppColors.error),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: AppColors.onSurface,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '添加好友',
          style: AppTextStyles.titleLarge.copyWith(color: AppColors.onSurface),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: ModernCard(
                size: ModernCardSize.large,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: AppTextStyles.bodyLarge,
                        decoration: const InputDecoration(
                          hintText: '搜索用户ID、手机号或昵称',
                          prefixIcon: Icon(Icons.search, size: 22),
                          border: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.zero,
                        ),
                        onSubmitted: _isSearching ? null : _searchUsers,
                        textInputAction: TextInputAction.search,
                      ),
                    ),
                    if (_isSearching)
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      )
                    else
                      IconButton(
                        icon: const Icon(Icons.send, size: 22),
                        onPressed: () => _searchUsers(_searchController.text),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: searchResults.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.person_search,
                            size: 64,
                            color: AppColors.iconSecondary,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            _searchController.text.isEmpty
                                ? '输入关键词搜索用户'
                                : '未找到相关用户',
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: AppColors.textHint,
                            ),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.screenPadding,
                        vertical: AppSpacing.sm,
                      ),
                      itemCount: searchResults.length,
                      itemBuilder: (context, index) {
                        final user = searchResults[index];
                        final status =
                            friendStatuses[user.id] ?? FriendStatus.canAdd;
                        return _UserResultItem(
                          user: user,
                          status: status,
                          onAdd: () => _showAddFriendDialog(user),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _UserResultItem extends StatelessWidget {
  final User user;
  final FriendStatus status;
  final VoidCallback onAdd;

  const _UserResultItem({
    required this.user,
    required this.status,
    required this.onAdd,
  });

  Widget _buildActionButton() {
    switch (status) {
      case FriendStatus.alreadyFriend:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.check, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '已添加',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      case FriendStatus.requestSent:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule, size: 16, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '等待验证',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        );
      case FriendStatus.requestReceived:
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: AppColors.warning.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
            border: Border.all(color: AppColors.warning),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.mail, size: 16, color: AppColors.warning),
              const SizedBox(width: AppSpacing.xs),
              Text(
                '待确认',
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.warning,
                ),
              ),
            ],
          ),
        );
      case FriendStatus.canAdd:
        return ElevatedButton(
          onPressed: onAdd,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: AppSpacing.sm,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
            ),
          ),
          child: const Text('添加'),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ModernCard(
        size: ModernCardSize.medium,
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: AppColors.surfaceVariant,
              backgroundImage: user.avatar != null
                  ? NetworkImage(user.avatar!)
                  : null,
              child: user.avatar == null
                  ? Text(
                      (user.nickname?.isNotEmpty == true)
                          ? (user.nickname![0]).toUpperCase()
                          : (user.username[0]).toUpperCase(),
                      style: AppTextStyles.titleLarge.copyWith(
                        color: AppColors.primary,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nickname ?? user.username,
                    style: AppTextStyles.titleMedium,
                  ),
                  if (user.phone != null)
                    Text(
                      user.phone!,
                      style: AppTextStyles.bodySmall.copyWith(
                        color: AppColors.textHint,
                      ),
                    ),
                ],
              ),
            ),
            _buildActionButton(),
          ],
        ),
      ),
    );
  }
}
