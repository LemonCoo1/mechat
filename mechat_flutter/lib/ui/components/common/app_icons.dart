import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_spacing.dart';

class AppIcons {
  static const double sizeSmall = 20.0;
  static const double sizeMedium = 24.0;
  static const double sizeLarge = 28.0;

  static Widget chat({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.chat_bubble_rounded, size: size, color: color),
  );

  static Widget chatOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(
          Icons.chat_bubble_outline_rounded,
          size: size,
          color: color,
        ),
      );

  static Widget contacts({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.people_alt_rounded, size: size, color: color),
      );

  static Widget contactsOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.people_alt_outlined, size: size, color: color),
      );

  static Widget collection({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.bookmark_rounded, size: size, color: color),
      );

  static Widget collectionOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.bookmark_border_rounded, size: size, color: color),
      );

  static Widget files({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.folder_rounded, size: size, color: color),
  );

  static Widget filesOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.folder_outlined, size: size, color: color),
      );

  static Widget profile({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.person_rounded, size: size, color: color),
      );

  static Widget profileOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.person_outline_rounded, size: size, color: color),
      );

  static Widget search({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.search_rounded, size: size, color: color),
      );

  static Widget add({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.add_rounded, size: size, color: color),
  );

  static Widget more({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.more_horiz_rounded, size: size, color: color),
  );

  static Widget settings({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.settings_rounded, size: size, color: color),
      );

  static Widget settingsOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.settings_outlined, size: size, color: color),
      );

  static Widget back({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.arrow_back_ios_new_rounded, size: size, color: color),
  );

  static Widget forward({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.arrow_forward_ios_rounded, size: size, color: color),
      );

  static Widget close({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.close_rounded, size: size, color: color),
  );

  static Widget check({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.check_rounded, size: size, color: color),
  );

  static Widget send({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.send_rounded, size: size, color: color),
  );

  static Widget emoji({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.emoji_emotions_rounded, size: size, color: color),
  );

  static Widget emojiOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.emoji_emotions_outlined, size: size, color: color),
      );

  static Widget image({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.image_rounded, size: size, color: color),
  );

  static Widget imageOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.image_outlined, size: size, color: color),
      );

  static Widget file({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.insert_drive_file_rounded, size: size, color: color),
  );

  static Widget fileOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.insert_drive_file_outlined, size: size, color: color),
      );

  static Widget video({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.videocam_rounded, size: size, color: color),
  );

  static Widget videoOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.videocam_outlined, size: size, color: color),
      );

  static Widget call({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.call_rounded, size: size, color: color),
  );

  static Widget callOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.call_outlined, size: size, color: color),
      );

  static Widget notification({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.notifications_rounded, size: size, color: color),
      );

  static Widget notificationOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.notifications_outlined, size: size, color: color),
      );

  static Widget scan({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.qr_code_scanner_rounded, size: size, color: color),
  );

  static Widget qrCode({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.qr_code_2_rounded, size: size, color: color),
      );

  static Widget refresh({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.refresh_rounded, size: size, color: color),
      );

  static Widget delete({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.delete_rounded, size: size, color: color),
      );

  static Widget deleteOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.delete_outline_rounded, size: size, color: color),
      );

  static Widget edit({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.edit_rounded, size: size, color: color),
  );

  static Widget editOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.edit_outlined, size: size, color: color),
      );

  static Widget pin({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.push_pin_rounded, size: size, color: color),
  );

  static Widget pinOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.push_pin_outlined, size: size, color: color),
      );

  static Widget mute({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.notifications_off_rounded, size: size, color: color),
  );

  static Widget muteOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.notifications_off_outlined, size: size, color: color),
      );

  static Widget group({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.group_rounded, size: size, color: color),
  );

  static Widget groupOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.group_outlined, size: size, color: color),
      );

  static Widget addPerson({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.person_add_rounded, size: size, color: color),
      );

  static Widget addPersonOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.person_add_outlined, size: size, color: color),
      );

  static Widget menu({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.menu_rounded, size: size, color: color),
  );

  static Widget attachment({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.attach_file_rounded, size: size, color: color),
      );

  static Widget mic({double size = sizeMedium, Color? color}) => _IconWrapper(
    child: Icon(Icons.mic_rounded, size: size, color: color),
  );

  static Widget micOutline({double size = sizeMedium, Color? color}) =>
      _IconWrapper(
        child: Icon(Icons.mic_none_rounded, size: size, color: color),
      );
}

class _IconWrapper extends StatelessWidget {
  final Widget child;

  const _IconWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

class SidebarIcon extends StatelessWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;
  final int? badgeCount;

  const SidebarIcon({
    required this.icon,
    this.isActive = false,
    this.onTap,
    this.badgeCount,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            child: Container(
              width: 48,
              height: 48,
              alignment: Alignment.center,
              child: Icon(
                icon,
                size: AppIcons.sizeMedium,
                color: isActive ? AppColors.primary : AppColors.iconSecondary,
              ),
            ),
          ),
        ),
        if (badgeCount != null && badgeCount! > 0)
          Positioned(
            right: 4,
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.badge,
                borderRadius: BorderRadius.circular(8),
              ),
              constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
              child: Text(
                badgeCount! > 99 ? '99+' : badgeCount.toString(),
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
    );
  }
}
