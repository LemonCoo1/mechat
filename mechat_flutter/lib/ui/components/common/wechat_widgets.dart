import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_text_styles.dart';

class WeChatButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final Color? backgroundColor;
  final Color? textColor;
  final bool enabled;
  final double? width;
  final double height;

  const WeChatButton.primary({
    required this.text,
    required this.onTap,
    super.key,
    this.enabled = true,
    this.width,
    this.height = AppSpacing.buttonHeight,
  }) : backgroundColor = AppColors.primary,
       textColor = AppColors.onPrimary;

  const WeChatButton.secondary({
    required this.text,
    required this.onTap,
    super.key,
    this.enabled = true,
    this.width,
    this.height = AppSpacing.buttonHeight,
  }) : backgroundColor = AppColors.surface,
       textColor = AppColors.textPrimary;

  const WeChatButton({
    required this.text,
    required this.onTap,
    this.backgroundColor,
    this.textColor,
    this.enabled = true,
    this.width,
    this.height = AppSpacing.buttonHeight,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width ?? double.infinity,
      height: height,
      child: TextButton(
        onPressed: enabled ? onTap : null,
        style: TextButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: textColor ?? AppColors.onPrimary,
          disabledBackgroundColor: AppColors.surfaceVariant,
          disabledForegroundColor: AppColors.textHint,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
          ),
        ),
        child: Text(
          text,
          style: AppTextStyles.button.copyWith(
            color: textColor ?? AppColors.onPrimary,
          ),
        ),
      ),
    );
  }
}

class WeChatListItem extends StatelessWidget {
  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final double height;
  final bool showDivider;
  final EdgeInsetsGeometry? padding;

  const WeChatListItem({
    required this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.height = AppSpacing.listItemHeight,
    this.showDivider = true,
    this.padding,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Material(
          color: AppColors.surface,
          child: InkWell(
            onTap: onTap,
            highlightColor: AppColors.listItemPressed,
            splashColor: AppColors.listItemPressed,
            child: Container(
              height: height,
              padding: padding ?? AppSpacing.listTilePadding,
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(title, style: AppTextStyles.listTileTitle),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: AppTextStyles.listTileSubtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: AppSpacing.sm),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (showDivider)
          Container(
            height: 0.5,
            margin: EdgeInsets.only(
              left:
                  (padding?.horizontal ??
                          AppSpacing.listTilePadding.horizontal) /
                      2 +
                  AppSpacing.avatarSizeMedium +
                  AppSpacing.md,
            ),
            color: AppColors.divider,
          ),
      ],
    );
  }
}

class WeChatSearchBar extends StatefulWidget {
  final TextEditingController? controller;
  final String hintText;
  final VoidCallback? onTap;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final Widget? prefixIcon;
  final Widget? suffixIcon;

  const WeChatSearchBar({
    this.controller,
    this.hintText = '搜索',
    this.onTap,
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.prefixIcon,
    this.suffixIcon,
    super.key,
  });

  @override
  State<WeChatSearchBar> createState() => _WeChatSearchBarState();
}

class _WeChatSearchBarState extends State<WeChatSearchBar> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.readOnly ? widget.onTap : null,
      child: Container(
        height: AppSpacing.searchBarHeight,
        decoration: BoxDecoration(
          color: AppColors.searchBarBackground,
          borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
        child: Row(
          children: [
            widget.prefixIcon ??
                Icon(
                  Icons.search,
                  size: AppSpacing.iconSizeMedium,
                  color: AppColors.textSecondary,
                ),
            const SizedBox(width: AppSpacing.xs),
            Expanded(
              child: TextField(
                controller: _controller,
                autofocus: widget.autofocus,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                readOnly: widget.readOnly,
                showCursor: !widget.readOnly,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.onSurface,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: widget.hintText,
                  hintStyle: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textHint,
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            if (widget.suffixIcon != null) widget.suffixIcon!,
          ],
        ),
      ),
    );
  }
}

class WeChatSectionHeader extends StatelessWidget {
  final String title;
  final Widget? trailing;

  const WeChatSectionHeader({required this.title, this.trailing, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.screenPadding,
        vertical: AppSpacing.sm,
      ),
      color: AppColors.background,
      child: Row(
        children: [
          Text(title, style: AppTextStyles.caption),
          const Spacer(),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class WeChatCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final bool showDivider;

  const WeChatCard({
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.showDivider = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding ?? EdgeInsets.zero,
      color: backgroundColor ?? AppColors.surface,
      child: child,
    );

    if (onTap != null) {
      content = Material(
        color: backgroundColor ?? AppColors.surface,
        child: InkWell(
          onTap: onTap,
          highlightColor: AppColors.listItemPressed,
          splashColor: AppColors.listItemPressed,
          child: content,
        ),
      );
    }

    return Column(
      children: [
        content,
        if (showDivider)
          Container(
            height: 0.5,
            margin: const EdgeInsets.only(left: AppSpacing.screenPadding),
            color: AppColors.divider,
          ),
      ],
    );
  }
}

class WeChatBadge extends StatelessWidget {
  final String? text;
  final int? count;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;

  const WeChatBadge({
    this.text,
    this.count,
    this.size = AppSpacing.badgeMinSize,
    this.backgroundColor,
    this.textColor,
    super.key,
  });

  String get displayText {
    if (text != null) return text!;
    if (count != null) {
      if (count! > 99) return '99+';
      return count.toString();
    }
    return '';
  }

  bool get showBadge => displayText.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    if (!showBadge) return const SizedBox.shrink();

    final bool isDot = count == null && text == null;

    if (isDot) {
      return Container(
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.badge,
          shape: BoxShape.circle,
        ),
      );
    }

    return Container(
      constraints: BoxConstraints(minWidth: size),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.badgePaddingHorizontal,
        vertical: AppSpacing.badgePaddingVertical,
      ),
      decoration: BoxDecoration(
        color: backgroundColor ?? AppColors.badge,
        borderRadius: BorderRadius.circular(AppSpacing.badgeRadius),
      ),
      child: Text(
        displayText,
        style: AppTextStyles.badge.copyWith(color: textColor),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class WeChatAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final Color? backgroundColor;
  final Color? textColor;

  const WeChatAvatar({
    this.imageUrl,
    this.name,
    this.size = AppSpacing.avatarSizeMedium,
    this.backgroundColor,
    this.textColor,
    super.key,
  });

  String get _initials {
    if (name == null || name!.isEmpty) return '?';
    final parts = name!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return name![0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = backgroundColor ?? AppColors.primary;
    final txtColor = textColor ?? AppColors.onPrimary;

    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
        child: Image.network(
          imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholder(bgColor, txtColor),
        ),
      );
    }

    return _buildPlaceholder(bgColor, txtColor);
  }

  Widget _buildPlaceholder(Color bgColor, Color txtColor) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
      ),
      child: Center(
        child: Text(
          _initials,
          style: TextStyle(
            color: txtColor,
            fontSize: size * 0.4,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
