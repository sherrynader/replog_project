import 'package:flutter/material.dart';

/// Every colour in the app. Screens use these names, never a typed-in HEX.
/// Text on orange and on every tint is ink. White text goes only on blue,
/// ink and teal.
class AppColors {
  // Top blocks. Each Lane colour draws the track circles on its block.
  static const blue = Color(0xFF3346D3);
  static const blueLane = Color(0xFF4A5CE2);
  static const ink = Color(0xFF12183A);
  static const inkLane = Color(0xFF232B57);
  static const orange = Color(0xFFFF6B3D);
  static const orangeLane = Color(0xFFFF7F56);
  static const teal = Color(0xFF0B7A75);
  static const tealLane = Color(0xFF1C8A85);

  // Light tiles and cards
  static const blueTint = Color(0xFFDDE3FF);
  static const tealTint = Color(0xFFCFEDE9);
  static const orangeTint = Color(0xFFFFE0D3);
  static const purpleTint = Color(0xFFE3DDF7);
  static const yellowTint = Color(0xFFF9E7B0);

  // Only for charts that need six colours, together with blue and orange
  static const chartTeal = Color(0xFF00908A);
  static const chartGold = Color(0xFFC98500);
  static const chartPurple = Color(0xFF8A5CD6);
  static const chartPink = Color(0xFFD6437E);

  // Everything else
  static const background = Color(0xFFEFF2FA);
  static const surface = Color(0xFFFFFFFF);
  static const muted = Color(0xFF565E80);
  static const error = Color(0xFFB3261E);

  // The same jobs in dark mode (see AppTheme.dark)
  static const darkBackground = Color(0xFF0A0D1F);
  static const darkSurface = Color(0xFF1C2444);
  static const darkText = Color(0xFFEFF2FA);
  static const darkMuted = Color(0xFFAAB2D5);
  static const darkBlue = Color(0xFF9AA8FF);
  static const darkTeal = Color(0xFF5FD3CC);
  static const darkError = Color(0xFFFFB4AB);

  /// The text colour on a coloured block: ink on a light one, white on a dark
  /// one. Blocks keep their colour in dark mode, so their text must too.
  static Color textOn(Color block) {
    return block.computeLuminance() > 0.3 ? ink : surface;
  }
}
