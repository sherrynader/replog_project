import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// The theme of the tabs and the pages opened from them. It takes its colours
/// from the app theme, so it follows dark mode too.
class HomeTheme extends StatelessWidget {
  const HomeTheme({super.key, required this.child});

  /// Tests turn this off, because they cannot download fonts.
  static bool useGoogleFonts = true;

  final Widget child;

  TextStyle _style(
    Color color,
    double size,
    FontWeight weight, {
    bool condensed = false,
  }) {
    final style = TextStyle(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: condensed ? 1 : 1.3,
    );
    if (!useGoogleFonts) return style;
    return condensed
        ? GoogleFonts.barlowCondensed(textStyle: style)
        : GoogleFonts.barlow(textStyle: style);
  }

  @override
  Widget build(BuildContext context) {
    final appTheme = Theme.of(context);
    final colors = appTheme.colorScheme;
    final text = colors.onSurface;
    const bold = FontWeight.bold;
    const medium = FontWeight.w500;
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    final textTheme = TextTheme(
      displayLarge: _style(text, 92, bold, condensed: true),
      displaySmall: _style(text, 40, bold, condensed: true),
      titleLarge: _style(text, 24, bold, condensed: true),
      bodyLarge: _style(text, 16, medium),
      bodyMedium: _style(text, 14, medium),
      labelLarge: _style(text, 17, bold),
    );

    return Theme(
      data: ThemeData(
        colorScheme: colors,
        scaffoldBackgroundColor: appTheme.scaffoldBackgroundColor,
        textTheme: textTheme,
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.primary,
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
