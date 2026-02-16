import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';

class AppAnimations {
  static const Duration instant = Duration(milliseconds: 0);
  static const Duration fastest = Duration(milliseconds: 100);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);

  static const Curve easeOut = Curves.easeOut;
  static const Curve easeIn = Curves.easeIn;
  static const Curve easeInOut = Curves.easeInOut;
  static const Curve linear = Curves.linear;
  static const Curve easeOutCubic = Curves.easeOutCubic;
  static const Curve easeInCubic = Curves.easeInCubic;
  static const Curve easeInOutCubic = Curves.easeInOutCubic;
  static const Curve easeOutBack = Curves.easeOutBack;

  static const Curve defaultCurve = easeOut;
  static const Curve fadeInOutCurve = easeInOut;
  static const Duration fadeInOutDuration = fast;

  static const Curve slideCurve = easeOutCubic;
  static const Duration slideDuration = normal;

  static const Curve scaleCurve = easeOut;
  static const Duration scaleDuration = fastest;

  static const Duration staggerDelay = Duration(milliseconds: 30);

  static const Duration tabSwitchDuration = normal;
  static const Curve tabSwitchCurve = easeOut;

  static const Duration buttonPressDuration = fastest;
  static const Curve buttonPressCurve = easeInOut;

  static const Duration pageTransitionDuration = normal;
  static const Curve pageTransitionCurve = easeOutCubic;

  static const Duration listAnimationDuration = fast;
  static const Curve listAnimationCurve = easeOut;

  static const Duration dialogDuration = normal;
  static const Curve dialogCurve = easeOutCubic;

  static const Duration snackbarDuration = slow;
  static const Curve snackbarCurve = easeOutCubic;
}

class AnimationCurves {
  static const Curve defaultCurve = AppAnimations.easeOut;
  static const Curve fastCurve = AppAnimations.easeOut;
  static const Curve slowCurve = AppAnimations.easeInOut;
}

class AnimationDurations {
  static const Duration fast = AppAnimations.fast;
  static const Duration normal = AppAnimations.normal;
  static const Duration slow = AppAnimations.slow;
}
