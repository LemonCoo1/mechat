import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_animations.dart';

enum ModernCardSize {
  medium,
  large,
}

class ModernCard extends StatefulWidget {
  final Widget child;
  final ModernCardSize size;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool shadow;
  final Color? backgroundColor;
  final BorderRadius? borderRadius;
  final bool enableAnimation;

  const ModernCard({
    required this.child,
    this.size = ModernCardSize.large,
    this.padding,
    this.margin,
    this.onTap,
    this.shadow = true,
    this.backgroundColor,
    this.borderRadius,
    this.enableAnimation = true,
    super.key,
  });

  @override
  State<ModernCard> createState() => _ModernCardState();
}

class _ModernCardState extends State<ModernCard>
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
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.98).animate(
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

  void _handleTapDown(TapDownDetails details) {
    if (!widget.enableAnimation) return;
    _scaleController.forward();
  }

  void _handleTapUp(TapUpDetails details) {
    if (!widget.enableAnimation) return;
    _scaleController.reverse();
  }

  void _handleTapCancel() {
    if (!widget.enableAnimation) return;
    _scaleController.reverse();
  }

  BorderRadius get _borderRadius {
    if (widget.borderRadius != null) return widget.borderRadius!;
    switch (widget.size) {
      case ModernCardSize.medium:
        return BorderRadius.circular(AppSpacing.radiusLarge);
      case ModernCardSize.large:
        return BorderRadius.circular(AppSpacing.radiusXLarge);
    }
  }

  List<BoxShadow> get _shadows {
    if (!widget.shadow) return [];
    switch (widget.size) {
      case ModernCardSize.medium:
        return AppSpacing.shadowSm;
      case ModernCardSize.large:
        return AppSpacing.shadowMd;
    }
  }

  EdgeInsetsGeometry get _defaultPadding {
    switch (widget.size) {
      case ModernCardSize.medium:
        return const EdgeInsets.all(AppSpacing.md);
      case ModernCardSize.large:
        return const EdgeInsets.all(AppSpacing.lg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      decoration: BoxDecoration(
        color: widget.backgroundColor ?? AppColors.surface,
        borderRadius: _borderRadius,
        boxShadow: _shadows,
      ),
      padding: widget.padding ?? _defaultPadding,
      margin: widget.margin,
      child: widget.child,
    );

    if (widget.onTap == null) {
      return cardContent;
    }

    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: cardContent,
      ),
    );
  }
}
