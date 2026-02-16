import 'package:flutter/material.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../models/api_models.dart';
import '../../../services/api_service.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen>
    with SingleTickerProviderStateMixin {
  List<FriendRequest> requests = [];
  bool _isLoading = true;

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _fadeController = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: AppAnimations.easeOutCubic,
    ));

    _fadeController.forward();
    _loadRequests();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);

    try {
      final response = await ApiService().getFriendRequests();
      if (response.success && response.data != null) {
        setState(() {
          requests = response.data!;
        });
      }
    } catch (e) {
      print('Load friend requests error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _acceptRequest(FriendRequest request) async {
    try {
      final response = await ApiService().acceptFriendRequest(request.id);
      if (response.success) {
        if (mounted) {
          setState(() => requests.remove(request));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已接受好友请求'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '操作失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Accept friend request error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('操作失败: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  Future<void> _rejectRequest(FriendRequest request) async {
    try {
      final response = await ApiService().rejectFriendRequest(request.id);
      if (response.success) {
        if (mounted) {
          setState(() => requests.remove(request));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('已拒绝好友请求'),
              backgroundColor: AppColors.primary,
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(response.message ?? '操作失败'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      print('Reject friend request error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('操作失败: $e'),
            backgroundColor: AppColors.error,
          ),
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
          icon: const Icon(Icons.arrow_back_ios_new, color: AppColors.onSurface),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          '好友请求',
          style: AppTextStyles.titleLarge.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              )
            : requests.isEmpty
                ? _buildEmptyState()
                : _buildRequestsList(),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.mail_outline,
            size: 64,
            color: AppColors.iconSecondary,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            '暂无好友请求',
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.textHint,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestsList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      itemCount: requests.length,
      itemBuilder: (context, index) {
        final request = requests[index];
        return _FriendRequestItem(
          request: request,
          onAccept: () => _acceptRequest(request),
          onReject: () => _rejectRequest(request),
          index: index,
        );
      },
    );
  }
}

class _FriendRequestItem extends StatefulWidget {
  final FriendRequest request;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final int index;

  const _FriendRequestItem({
    required this.request,
    required this.onAccept,
    required this.onReject,
    required this.index,
  });

  @override
  State<_FriendRequestItem> createState() => _FriendRequestItemState();
}

class _FriendRequestItemState extends State<_FriendRequestItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.normal,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: AppAnimations.easeOut,
    ));

    Future.delayed(
      Duration(milliseconds: widget.index * AppAnimations.staggerDelay.inMilliseconds),
      () => _controller.forward(),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: ModernCard(
          size: ModernCardSize.large,
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              // Avatar
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.surfaceVariant,
                backgroundImage: widget.request.fromUser?.avatar != null
                    ? NetworkImage(widget.request.fromUser!.avatar!)
                    : null,
                child: widget.request.fromUser?.avatar == null
                    ? Text(
                        widget.request.fromUser?.nickname?.isNotEmpty == true
                            ? (widget.request.fromUser!.nickname![0]).toUpperCase()
                            : (widget.request.fromUser!.username![0]).toUpperCase(),
                        style: AppTextStyles.titleLarge.copyWith(
                          color: AppColors.primary,
                        ),
                      )
                    : null,
              ),

              const SizedBox(width: AppSpacing.md),

              // Request info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.request.fromUser?.nickname ?? widget.request.fromUser?.username ?? 'Unknown',
                      style: AppTextStyles.titleMedium,
                    ),
                    if (widget.request.message != null && widget.request.message!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Text(
                          '"${widget.request.message}"',
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textHint,
                          ),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        if (widget.request.createdAt != null)
                          Text(
                            _formatTime(widget.request.createdAt!),
                            style: AppTextStyles.chatTime,
                          ),
                        const Spacer(),
                        // Action buttons
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _ActionButton(
                              icon: Icons.close,
                              label: '拒绝',
                              color: AppColors.error,
                              onPressed: widget.onReject,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _ActionButton(
                              icon: Icons.check,
                              label: '接受',
                              color: AppColors.primary,
                              onPressed: widget.onAccept,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inHours < 1) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return '${dateTime.month}月${dateTime.day}日';
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: AppSpacing.xs),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
