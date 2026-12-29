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

  // Everything else
  static const background = Color(0xFFEFF2FA);
  static const surface = Color(0xFFFFFFFF);
  static const muted = Color(0xFF565E80);
  static const error = Color(0xFFB3261E);
}
