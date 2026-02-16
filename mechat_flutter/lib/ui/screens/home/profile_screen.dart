import 'package:flutter/material.dart';
import 'dart:async';
import '../../components/common/avatar.dart';
import '../../components/common/modern_card.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/app_animations.dart';
import '../../../repositories/auth_repository.dart';
import '../../../services/api_service.dart';
import '../../../models/api_models.dart';
import '../../../routes/app_routes.dart';

class ProfileScreen extends StatefulWidget {
  final bool embedded;
  final bool showAppBar;

  const ProfileScreen({
    super.key,
    this.embedded = false,
    this.showAppBar = true,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  User? _currentUser;
  int _friendCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.slow,
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeOutCubic),
    );

    _controller.forward();
    _loadUserData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    setState(() => _isLoading = true);

    try {
      // Load user info from storage
      final user = await AuthRepository().getUserInfo();
      final userId = await AuthRepository().getUserId();

      if (user != null && userId != null) {
        setState(() => _currentUser = user);

        // Load friend count
        final response = await ApiService().getUserFriends(userId);
        if (response.success && response.data != null) {
          setState(() => _friendCount = response.data!.length);
        }
      }
    } catch (e) {
      print('Load user data error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = CustomScrollView(
      slivers: [
        if (widget.showAppBar && !widget.embedded) _buildAppBar(),
        if (widget.embedded && widget.showAppBar) _buildDesktopHeader(),
        if (!widget.showAppBar)
          SliverToBoxAdapter(child: Container(height: AppSpacing.md)),
        SliverToBoxAdapter(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.screenPadding,
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppSpacing.sm),
                  _buildProfileCard(),
                  const SizedBox(height: AppSpacing.md),
                  _buildStatsRow(),
                  const SizedBox(height: AppSpacing.md),
                  _buildMenuSection(),
                  const SizedBox(height: AppSpacing.md),
                  _buildQuickActions(),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.embedded) {
      return Container(
        color: AppColors.surface,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: content,
        ),
      );
    }

    return Scaffold(backgroundColor: AppColors.background, body: content);
  }

  Widget _buildDesktopHeader() {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('我的', style: AppTextStyles.titleLarge),
            Row(
              children: [
                _HeaderIconButton(
                  icon: Icons.settings_outlined,
                  onPressed: () => AppRoutes.navigateToSettings(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SliverAppBar(
      expandedHeight: 100,
      floating: false,
      pinned: true,
      backgroundColor: AppColors.background,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          '我的',
          style: AppTextStyles.headlineSmall.copyWith(
            color: AppColors.onSurface,
          ),
        ),
        titlePadding: const EdgeInsets.only(
          left: AppSpacing.screenPadding,
          bottom: AppSpacing.md,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          color: AppColors.primary,
          iconSize: 24,
          onPressed: () => AppRoutes.navigateToSettings(context),
        ),
        const SizedBox(width: AppSpacing.sm),
      ],
    );
  }

  Widget _buildProfileCard() {
    final nickname = _currentUser?.nickname ?? 'MeChat用户';
    final username = _currentUser?.username ?? 'mechat_user';

    return ModernCard(
      size: ModernCardSize.large,
      onTap: () {},
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Row(
        children: [
          // Avatar with gradient border
          Container(
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.all(3),
            child: AppAvatar(
              name: nickname,
              url: _currentUser?.avatar,
              size: AppSpacing.avatarSizeXLarge,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nickname, style: AppTextStyles.titleLarge),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'ID: $username',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
            ),
            child: Row(
              children: [
                Icon(Icons.qr_code_scanner, color: AppColors.primary, size: 18),
                const SizedBox(width: AppSpacing.xs),
                Text(
                  '我的码',
                  style: AppTextStyles.labelMedium.copyWith(
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Icon(Icons.chevron_right, color: AppColors.iconSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            value: '$_friendCount',
            label: '好友',
            icon: Icons.people,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatCard(value: '12', label: '群组', icon: Icons.group),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatCard(value: '56', label: '收藏', icon: Icons.star),
        ),
      ],
    );
  }

  Widget _buildMenuSection() {
    return ModernCard(
      size: ModernCardSize.large,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _buildMenuItem(
            icon: Icons.photo_library_outlined,
            title: '相册',
            subtitle: '12 张照片',
            trailing: '更多',
          ),
          _buildDivider(),
          _buildMenuItem(
            icon: Icons.emoji_emotions_outlined,
            title: '表情',
            subtitle: '已收藏 8 个表情',
            trailing: null,
          ),
          _buildDivider(),
          _buildMenuItem(
            icon: Icons.video_library_outlined,
            title: '视频号',
            subtitle: '发现更多精彩',
            trailing: null,
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String? subtitle,
    required String? trailing,
  }) {
    return ModernCard(
      size: ModernCardSize.medium,
      onTap: () {},
      enableAnimation: false,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: AppColors.secondaryGradient,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            ),
            child: Icon(icon, color: Colors.white, size: 22),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleMedium),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: AppTextStyles.bodySmall.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.error,
                borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
              ),
              child: Text(
                trailing!,
                style: AppTextStyles.labelSmall.copyWith(color: Colors.white),
              ),
            ),
          if (trailing == null)
            Icon(Icons.chevron_right, color: AppColors.iconSecondary, size: 20),
        ],
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: AppSpacing.xl + AppSpacing.md),
      child: Divider(height: 1, thickness: 0.5, color: AppColors.divider),
    );
  }

  Widget _buildQuickActions() {
    return Row(
      children: [
        Expanded(
          child: _QuickActionButton(
            icon: Icons.wallet_outlined,
            label: '钱包',
            onTap: () {},
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.file_open_outlined,
            label: '文件',
            onTap: () {},
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _QuickActionButton(
            icon: Icons.headphones_outlined,
            label: '客服',
            onTap: () {},
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatefulWidget {
  final String value;
  final String label;
  final IconData icon;

  const _StatCard({
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeOutBack),
    );

    Future.delayed(
      const Duration(milliseconds: 200),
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
    return ScaleTransition(
      scale: _scaleAnimation,
      child: ModernCard(
        size: ModernCardSize.medium,
        onTap: () {},
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        child: Column(
          children: [
            Icon(widget.icon, color: AppColors.primary, size: 24),
            const SizedBox(height: AppSpacing.xs),
            Text(
              widget.value,
              style: AppTextStyles.headlineSmall.copyWith(
                color: AppColors.primary,
                fontSize: 24,
              ),
            ),
            Text(
              widget.label,
              style: AppTextStyles.labelSmall.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: AppAnimations.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) => _controller.reverse(),
      onTapCancel: () => _controller.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: ModernCard(
          size: ModernCardSize.medium,
          onTap: widget.onTap,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.md,
          ),
          child: Column(
            children: [
              Icon(widget.icon, color: AppColors.secondary, size: 24),
              const SizedBox(height: AppSpacing.xs),
              Text(
                widget.label,
                style: AppTextStyles.labelMedium.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onPressed;

  const _HeaderIconButton({required this.icon, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Icon(icon, size: 20, color: AppColors.iconSecondary),
        ),
      ),
    );
  }
}
