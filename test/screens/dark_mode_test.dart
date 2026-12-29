import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_colors.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/sample_data.dart';
import 'package:replog/screens/home/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/logged_in.dart';

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  Future<void> openHome(WidgetTester tester, {bool? saved}) async {
    SharedPreferences.setMockInitialValues({
      'welcome_seen': true,
      'dark_mode': ?saved,
    });
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [...loggedIn, ...sampleOverrides(withUser: false)],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Color background(WidgetTester tester) {
    final screen = tester.element(find.byType(HomeScreen));
    return Theme.of(screen).scaffoldBackgroundColor;
  }

  testWidgets('the app starts light', (tester) async {
    await openHome(tester);
    expect(background(tester), AppColors.background);
  });

  testWidgets('the button on Home turns dark mode on and off, and saves it', (
    tester,
  ) async {
    await openHome(tester);

    await tester.tap(find.byTooltip('Dark mode'));
    await tester.pumpAndSettle();
    expect(background(tester), AppColors.darkBackground);
    final memory = await SharedPreferences.getInstance();
    expect(memory.getBool('dark_mode'), isTrue);

    await tester.tap(find.byTooltip('Light mode'));
    await tester.pumpAndSettle();
    expect(background(tester), AppColors.background);
    expect(memory.getBool('dark_mode'), isFalse);
  });

  testWidgets('a saved dark mode is used when the app opens', (tester) async {
    await openHome(tester, saved: true);
    expect(background(tester), AppColors.darkBackground);
  });
}
