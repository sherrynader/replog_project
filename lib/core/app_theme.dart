import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// The look of the whole app: fonts, colours, buttons, cards and fields.
class AppTheme {
  /// Tests turn this off, because they cannot download fonts.
  static bool useGoogleFonts = true;

  static ThemeData get light {
    final textTheme = _textTheme();
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );

    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.background,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: AppColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      // The main button: orange with ink text
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.ink,
          minimumSize: const Size.fromHeight(56),
          textStyle: textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.blue,
          minimumSize: const Size.fromHeight(56),
          textStyle: textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      inputDecorationTheme: _fieldTheme(textTheme),
    );
  }

  static TextTheme _textTheme() {
    const bold = FontWeight.bold;
    const medium = FontWeight.w500;

    return TextTheme(
      displayLarge: _style(92, bold, isCondensed: true),
      displaySmall: _style(40, bold, isCondensed: true),
      titleLarge: _style(24, bold, isCondensed: true),
      bodyLarge: _style(16, medium),
      bodyMedium: _style(14, medium),
      labelLarge: _style(17, bold),
    );
  }

  /// Barlow Condensed for titles and numbers, Barlow for everything else.
  static TextStyle _style(
    double size,
    FontWeight weight, {
    bool isCondensed = false,
  }) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: AppColors.ink,
      height: isCondensed ? 1 : 1.3,
    );
    if (!useGoogleFonts) return style;
    return isCondensed
        ? GoogleFonts.barlowCondensed(textStyle: style)
        : GoogleFonts.barlow(textStyle: style);
  }

  /// White fields without a border. The border shows only when it has a
  /// meaning: blue for the open field, red for a mistake.
  static InputDecorationThemeData _fieldTheme(TextTheme textTheme) {
    InputBorder border(Color color) {
      return _FieldBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: 2),
      );
    }

    return InputDecorationThemeData(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.all(16),
      labelStyle: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
      errorStyle: textTheme.bodyMedium?.copyWith(color: AppColors.error),
      errorMaxLines: 2,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(AppColors.blue),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error),
    );
  }
}

/// A normal outline, but the small label stays inside the white field
/// instead of on the line.
class _FieldBorder extends OutlineInputBorder {
  const _FieldBorder({super.borderSide, super.borderRadius});

  @override
  bool get isOutline => false;

  // The normal outline leaves a gap for the label. This one has no gap.
  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0,
    double gapPercentage = 0,
    TextDirection? textDirection,
  }) {
    super.paint(canvas, rect, textDirection: textDirection);
  }
}
