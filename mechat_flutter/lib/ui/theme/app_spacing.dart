import 'package:flutter/material.dart';

class AppSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;

  static const double radiusXs = 2.0;
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 6.0;
  static const double radiusLarge = 8.0;
  static const double radiusXLarge = 12.0;
  static const double radiusXXLarge = 16.0;
  static const double radiusFull = 999.0;

  static const double navBarHeight = 56.0;
  static const double tabBarHeight = 56.0;
  static const double buttonHeight = 44.0;
  static const double inputHeight = 44.0;
  static const double searchBarHeight = 36.0;

  static const double avatarSizeSmall = 32.0;
  static const double avatarSizeMedium = 40.0;
  static const double avatarSizeLarge = 48.0;
  static const double avatarSizeXLarge = 64.0;

  static const double listItemHeight = 56.0;
  static const double listItemHeightLarge = 64.0;

  static const double screenPadding = 16.0;
  static const double screenPaddingLarge = 20.0;

  static const double bubbleMaxWidth = 260.0;
  static const double bubblePaddingHorizontal = 12.0;
  static const double bubblePaddingVertical = 10.0;
  static const double bubbleRadius = 6.0;

  static const double badgeMinSize = 16.0;
  static const double badgePaddingHorizontal = 5.0;
  static const double badgePaddingVertical = 2.0;
  static const double badgeRadius = 8.0;

  static const double iconSizeSmall = 20.0;
  static const double iconSizeMedium = 24.0;
  static const double iconSizeLarge = 28.0;

  static const List<BoxShadow> shadowNone = [];

  static const List<BoxShadow> shadowSm = [
    BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> shadowMd = [
    BoxShadow(color: Color(0x14000000), blurRadius: 6, offset: Offset(0, 2)),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(color: Color(0x1A000000), blurRadius: 12, offset: Offset(0, 4)),
  ];

  static const EdgeInsets listTilePadding = EdgeInsets.symmetric(
    horizontal: screenPadding,
    vertical: 10,
  );

  static const EdgeInsets cardPadding = EdgeInsets.all(md);

  static const EdgeInsets screenPaddingAll = EdgeInsets.all(screenPadding);

  static const SizedBox verticalSpaceXs = SizedBox(height: xs);
  static const SizedBox verticalSpaceSm = SizedBox(height: sm);
  static const SizedBox verticalSpaceMd = SizedBox(height: md);
  static const SizedBox verticalSpaceLg = SizedBox(height: lg);

  static const SizedBox horizontalSpaceXs = SizedBox(width: xs);
  static const SizedBox horizontalSpaceSm = SizedBox(width: sm);
  static const SizedBox horizontalSpaceMd = SizedBox(width: md);
  static const SizedBox horizontalSpaceLg = SizedBox(width: lg);
}
