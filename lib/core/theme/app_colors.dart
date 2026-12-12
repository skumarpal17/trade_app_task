import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  static const up = Color(0xFF22C55E);
  static const down = Color(0xFFEF4444);
  static const neutral = Color(0xFF9CA3AF);

  /// Green for gain, red for loss, grey for no change.
  static Color forChange(int value) {
    if (value > 0) return up;
    if (value < 0) return down;
    return neutral;
  }

  /// Equal-width digits so prices don't shift sideways on every update.
  static const numeric = TextStyle(
    fontFeatures: [FontFeature.tabularFigures()],
  );
}