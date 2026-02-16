import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF07C160);
  static const Color primaryDark = Color(0xFF06AD56);
  static const Color primaryLight = Color(0xFF38CD7F);
  static const Color onPrimary = Colors.white;

  static const Color secondary = Color(0xFF576B95);
  static const Color tertiary = Color(0xFF10AEFF);

  static const Color error = Color(0xFFFA5151);
  static const Color onError = Colors.white;

  static const Color warning = Color(0xFFFA9D3B);

  static const Color background = Color(0xFFEDEDED);
  static const Color surface = Colors.white;
  static const Color surfaceVariant = Color(0xFFF7F7F7);
  static const Color onSurface = Color(0xFF191919);
  static const Color onSurfaceVariant = Color(0xFF888888);

  static const Color outline = Color(0xFFE5E5E5);
  static const Color outlineVariant = Color(0xFFF0F0F0);

  static const Color bubbleSelf = Color(0xFF95EC69);
  static const Color bubbleOther = Colors.white;
  static const Color bubbleSelfText = Color(0xFF191919);
  static const Color bubbleOtherText = Color(0xFF191919);

  static const Color onlineIndicator = Color(0xFF07C160);

  static const Color navBarBackground = Color(0xFFEDEDED);
  static const Color navBarTitle = Color(0xFF191919);

  static const Color tabSelected = Color(0xFF07C160);
  static const Color tabUnselected = Color(0xFF191919);

  static const Color textPrimary = Color(0xFF191919);
  static const Color textSecondary = Color(0xFF888888);
  static const Color textHint = Color(0xFFB2B2B2);
  static const Color textLink = Color(0xFF576B95);

  static const Color iconPrimary = Color(0xFF191919);
  static const Color iconSecondary = Color(0xFF888888);

  static const Color divider = Color(0xFFE5E5E5);

  static const Color inputBackground = Color(0xFFF7F7F7);

  static const Color badge = Color(0xFFFA5151);
  static const Color badgeText = Colors.white;

  static const Color searchBarBackground = Color(0xFFF7F7F7);

  static const Color listItemPressed = Color(0xFFECECEC);

  static const Color skeletonBase = Color(0xFFF0F0F0);
  static const Color skeletonHighlight = Color(0xFFE0E0E0);

  static const Color mask = Color(0x66000000);

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [Color(0xFF10AEFF), Color(0xFF576B95)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF07C160), Color(0xFF38CD7F)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
}
