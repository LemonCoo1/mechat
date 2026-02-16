import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

class DesktopLayout extends StatefulWidget {
  final Widget listPanel;
  final Widget? detailPanel;
  final int selectedIndex;
  final ValueChanged<int>? onNavChanged;
  final int? friendRequestCount;
  final String? userAvatar;
  final String? userName;
  final VoidCallback? onSettingsTap;
  final VoidCallback? onAvatarTap;

  const DesktopLayout({
    required this.listPanel,
    this.detailPanel,
    this.selectedIndex = 0,
    this.onNavChanged,
    this.friendRequestCount,
    this.userAvatar,
    this.userName,
    this.onSettingsTap,
    this.onAvatarTap,
    super.key,
  });

  @override
  State<DesktopLayout> createState() => _DesktopLayoutState();
}

class _DesktopLayoutState extends State<DesktopLayout> {
  int _hoveredIndex = -1;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.background,
      child: Row(
        children: [
          _buildLeftNav(),
          _buildListPanel(),
          Expanded(child: _buildDetailPanel()),
        ],
      ),
    );
  }

  Widget _buildLeftNav() {
    return Container(
      width: 64,
      decoration: BoxDecoration(
        color: const Color(0xFF2E2E2E),
        border: Border(
          right: BorderSide(
            color: Colors.black.withValues(alpha: 0.1),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          const SizedBox(height: 36),
          _buildUserAvatar(),
          const SizedBox(height: 20),
          _buildNavItem(
            icon: Icons.chat_bubble_outline_rounded,
            activeIcon: Icons.chat_bubble_rounded,
            index: 0,
            tooltip: '消息',
          ),
          _buildNavItem(
            icon: Icons.people_alt_outlined,
            activeIcon: Icons.people_alt_rounded,
            index: 1,
            tooltip: '通讯录',
            badgeCount: widget.friendRequestCount,
          ),
          const Spacer(),
          _buildSettingsButton(),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required IconData activeIcon,
    required int index,
    required String tooltip,
    int? badgeCount,
  }) {
    final isActive = widget.selectedIndex == index;
    final isHovered = _hoveredIndex == index;

    return Tooltip(
      message: tooltip,
      preferBelow: false,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hoveredIndex = index),
        onExit: (_) => setState(() => _hoveredIndex = -1),
        child: GestureDetector(
          onTap: () => widget.onNavChanged?.call(index),
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: 52,
            alignment: Alignment.center,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isActive
                        ? AppColors.primary.withValues(alpha: 0.15)
                        : isHovered
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isActive ? activeIcon : icon,
                    size: 22,
                    color: isActive
                        ? AppColors.primary
                        : Colors.white.withValues(alpha: 0.7),
                  ),
                ),
                if (badgeCount != null && badgeCount > 0)
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.badge,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        badgeCount > 99 ? '99+' : badgeCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUserAvatar() {
    return Tooltip(
      message: widget.userName ?? '我的',
      preferBelow: false,
      child: GestureDetector(
        onTap: widget.onAvatarTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: widget.selectedIndex == 4
                  ? AppColors.primary
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: widget.userAvatar != null && widget.userAvatar!.isNotEmpty
                ? Image.network(
                    widget.userAvatar!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildDefaultAvatar(),
                  )
                : _buildDefaultAvatar(),
          ),
        ),
      ),
    );
  }

  Widget _buildDefaultAvatar() {
    return Container(
      color: AppColors.primary,
      child: Center(
        child: Text(
          (widget.userName ?? 'U')[0].toUpperCase(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsButton() {
    final isHovered = _hoveredIndex == 99;

    return Tooltip(
      message: '设置',
      preferBelow: false,
      child: MouseRegion(
        onEnter: (_) => setState(() => _hoveredIndex = 99),
        onExit: (_) => setState(() => _hoveredIndex = -1),
        child: GestureDetector(
          onTap: widget.onSettingsTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: double.infinity,
            height: 52,
            alignment: Alignment.center,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isHovered
                    ? Colors.white.withValues(alpha: 0.08)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.settings_outlined,
                size: 22,
                color: Colors.white.withValues(alpha: 0.7),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildListPanel() {
    return Container(
      width: 280,
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(right: BorderSide(color: AppColors.divider, width: 0.5)),
      ),
      child: widget.listPanel,
    );
  }

  Widget _buildDetailPanel() {
    if (widget.detailPanel != null) {
      return Container(color: AppColors.background, child: widget.detailPanel!);
    }
    return const DesktopEmptyState(
      title: '选择一个会话',
      subtitle: '从左侧列表中选择联系人或群组开始聊天',
    );
  }
}

class DesktopEmptyState extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final IconData? icon;

  const DesktopEmptyState({this.title, this.subtitle, this.icon, super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon ?? Icons.chat_bubble_outline_rounded,
            size: 80,
            color: AppColors.divider,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            title ?? '选择一个会话',
            style: AppTextStyles.titleMedium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle!,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
