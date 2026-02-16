import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_animations.dart';

class AppAvatar extends StatefulWidget {
  final String? url;
  final String name;
  final double size;
  final bool showOnline;
  final VoidCallback? onTap;

  const AppAvatar({
    this.url,
    required this.name,
    this.size = AppSpacing.avatarSizeMedium,
    this.showOnline = false,
    this.onTap,
    super.key,
  });

  @override
  State<AppAvatar> createState() => _AvatarState();
}

class _AvatarState extends State<AppAvatar>
    with SingleTickerProviderStateMixin {
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppAnimations.fast,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.92).animate(
      CurvedAnimation(
        parent: _scaleController,
        curve: AppAnimations.scaleCurve,
      ),
    );
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = SizedBox(
      width: widget.size,
      height: widget.size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _buildAvatar(),
          if (widget.showOnline) _buildOnlineIndicator(),
        ],
      ),
    );

    if (widget.onTap == null) return avatar;

    return GestureDetector(
      onTapDown: (_) => _scaleController.forward(),
      onTapUp: (_) => _scaleController.reverse(),
      onTapCancel: () => _scaleController.reverse(),
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: avatar,
      ),
    );
  }

  Widget _buildAvatar() {
    final hasImage = widget.url != null && widget.url!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        gradient: hasImage
            ? null
            : AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(widget.size),
        boxShadow: AppSpacing.shadowSm,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(widget.size),
        child: hasImage
            ? Image.network(
                widget.url!,
                width: widget.size,
                height: widget.size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallback(),
              )
            : _buildFallback(),
      ),
    );
  }

  Widget _buildFallback() {
    final initial = widget.name.isNotEmpty
        ? widget.name.substring(0, 1).toUpperCase()
        : '?';

    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
      ),
      child: Center(
        child: Text(
          initial,
          style: TextStyle(
            fontSize: widget.size * 0.4,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _buildOnlineIndicator() {
    final indicatorSize = widget.size * 0.22;
    final indicatorOffset = widget.size * 0.05;

    return Positioned(
      right: -indicatorOffset,
      bottom: -indicatorOffset,
      child: Container(
        width: indicatorSize,
        height: indicatorSize,
        decoration: BoxDecoration(
          color: AppColors.onlineIndicator,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.surface,
            width: 2,
          ),
          boxShadow: AppSpacing.shadowSm,
        ),
      ),
    );
  }
}

class AppBadge extends StatelessWidget {
  final int count;
  final Color? backgroundColor;

  const AppBadge({
    required this.count,
    this.backgroundColor,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) return const SizedBox.shrink();

    final bgColor = backgroundColor ?? AppColors.error;
    final text = count > 99 ? '99+' : count.toString();

    return Container(
      constraints: const BoxConstraints(
        minWidth: AppSpacing.badgeMinSize,
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.badgePaddingHorizontal,
        vertical: AppSpacing.badgePaddingVertical,
      ),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
        boxShadow: AppSpacing.shadowSm,
      ),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
