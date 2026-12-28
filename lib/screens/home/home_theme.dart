import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'home_colors.dart';

/// Temporary theme for Member 5's screens, until Member 1 sets the app theme.
class HomeTheme extends StatelessWidget {
  const HomeTheme({super.key, required this.child});

  /// Tests turn this off, because they cannot download fonts.
  static bool useGoogleFonts = true;

  final Widget child;

  TextStyle _style(double size, FontWeight weight, {bool condensed = false}) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: HomeColors.ink,
      height: condensed ? 1 : 1.3,
    );
    if (!useGoogleFonts) return style;
    return condensed
        ? GoogleFonts.barlowCondensed(textStyle: style)
        : GoogleFonts.barlow(textStyle: style);
  }

  @override
  Widget build(BuildContext context) {
    const bold = FontWeight.bold;
    const medium = FontWeight.w500;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final textTheme = TextTheme(
      displayLarge: _style(92, bold, condensed: true),
      displaySmall: _style(40, bold, condensed: true),
      titleLarge: _style(24, bold, condensed: true),
      bodyLarge: _style(16, medium),
      bodyMedium: _style(14, medium),
      labelLarge: _style(17, bold),
    );

    return Theme(
      data: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: HomeColors.blue,
          primary: HomeColors.blue,
          surface: HomeColors.surface,
          onSurface: HomeColors.ink,
          error: HomeColors.error,
        ),
        scaffoldBackgroundColor: HomeColors.background,
        textTheme: textTheme,
        cardTheme: CardThemeData(
          color: HomeColors.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        // The main button: orange with ink text
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: HomeColors.orange,
            foregroundColor: HomeColors.ink,
            minimumSize: const Size.fromHeight(56),
            textStyle: textTheme.labelLarge,
            shape: buttonShape,
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: HomeColors.blue,
            minimumSize: const Size.fromHeight(56),
            textStyle: textTheme.labelLarge,
            shape: buttonShape,
          ),
        ),
      ),
      child: child,
    );
  }
}
