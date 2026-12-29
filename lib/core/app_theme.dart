import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

/// The look of the whole app: fonts, colours, buttons, cards and fields.
class AppTheme {
  /// Tests turn this off, because they cannot download fonts.
  static bool useGoogleFonts = true;

  static ThemeData get light {
    return _theme(
      ColorScheme.fromSeed(
        seedColor: AppColors.blue,
        primary: AppColors.blue,
        tertiary: AppColors.teal,
        surface: AppColors.surface,
        onSurface: AppColors.ink,
        onSurfaceVariant: AppColors.muted,
        error: AppColors.error,
      ),
      AppColors.background,
    );
  }

  static ThemeData get dark {
    return _theme(
      ColorScheme.fromSeed(
        brightness: Brightness.dark,
        seedColor: AppColors.blue,
        primary: AppColors.darkBlue,
        tertiary: AppColors.darkTeal,
        surface: AppColors.darkSurface,
        onSurface: AppColors.darkText,
        onSurfaceVariant: AppColors.darkMuted,
        error: AppColors.darkError,
      ),
      AppColors.darkBackground,
    );
  }

  /// Both themes have the same fonts and shapes. Only the colours change.
  static ThemeData _theme(ColorScheme colors, Color background) {
    final textTheme = _textTheme(colors.onSurface);
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );

    return ThemeData(
      colorScheme: colors,
      scaffoldBackgroundColor: background,
      textTheme: textTheme,
      cardTheme: CardThemeData(
        color: colors.surface,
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
          foregroundColor: colors.primary,
          minimumSize: const Size.fromHeight(56),
          textStyle: textTheme.labelLarge,
          shape: buttonShape,
        ),
      ),
      inputDecorationTheme: _fieldTheme(textTheme, colors),
    );
  }

  static TextTheme _textTheme(Color color) {
    const bold = FontWeight.bold;
    const medium = FontWeight.w500;

    return TextTheme(
      displayLarge: _style(color, 92, bold, isCondensed: true),
      displaySmall: _style(color, 40, bold, isCondensed: true),
      titleLarge: _style(color, 24, bold, isCondensed: true),
      bodyLarge: _style(color, 16, medium),
      bodyMedium: _style(color, 14, medium),
      labelLarge: _style(color, 17, bold),
    );
  }

  /// Barlow Condensed for titles and numbers, Barlow for everything else.
  static TextStyle _style(
    Color color,
    double size,
    FontWeight weight, {
    bool isCondensed = false,
  }) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: isCondensed ? 1 : 1.3,
    );
    if (!useGoogleFonts) return style;
    return isCondensed
        ? GoogleFonts.barlowCondensed(textStyle: style)
        : GoogleFonts.barlow(textStyle: style);
  }

  /// White fields without a border. The border shows only when it has a
  /// meaning: blue for the open field, red for a mistake.
  static InputDecorationThemeData _fieldTheme(
    TextTheme textTheme,
    ColorScheme colors,
  ) {
    InputBorder border(Color color) {
      return _FieldBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: 2),
      );
    }

    return InputDecorationThemeData(
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.all(16),
      labelStyle: textTheme.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
      errorStyle: textTheme.bodyMedium?.copyWith(color: colors.error),
      errorMaxLines: 2,
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(colors.primary),
      errorBorder: border(colors.error),
      focusedErrorBorder: border(colors.error),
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
