import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/validators.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_account.dart';

const sara = Profile(
  id: 'u1',
  fullName: 'Sara Ahmed',
  heightCm: 165,
  fitnessGoal: 'build_muscle',
  level: 'beginner',
);

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  late FakeProfileNotifier profiles;

  Future<void> open(
    WidgetTester tester,
    FakeAuthNotifier auth, {
    bool welcomeSeen = true,
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    SharedPreferences.setMockInitialValues({'welcome_seen': welcomeSeen});
    profiles = FakeProfileNotifier(sara);
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => auth),
          profileProvider.overrideWith(() => profiles),
          // No id, so the tabs with real data do not need Supabase
          currentUserIdProvider.overrideWithValue(null),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  Future<void> tapButton(WidgetTester tester, String label) async {
    final button = find.widgetWithText(FilledButton, label);
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  testWidgets('Welcome shows once, then Login', (tester) async {
    await open(tester, FakeAuthNotifier(), welcomeSeen: false);
    expect(find.text('Every move\ncounts'), findsOneWidget);

    await tester.tap(find.text('Log in'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    final memory = await SharedPreferences.getInstance();
    expect(memory.getBool('welcome_seen'), true);
  });

  testWidgets('Login checks the fields before asking Supabase', (tester) async {
    final auth = FakeAuthNotifier();
    await open(tester, auth);
    await tapButton(tester, 'Log in');

    expect(find.text('Enter your email'), findsOneWidget);
    expect(find.text('Enter your password'), findsOneWidget);
    expect(auth.calls, 0);
  });

  testWidgets('a wrong password shows a message, the right one opens Home', (
    tester,
  ) async {
    final auth = FakeAuthNotifier(error: 'Wrong email or password.');
    await open(tester, auth);
    await tester.enterText(field('Email'), 'sara@mail.com');
    await tester.enterText(field('Password'), 'wrong');
    await tapButton(tester, 'Log in');
    expect(find.text('Wrong email or password.'), findsOneWidget);

    auth.error = null;
    await tapButton(tester, 'Log in');
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('Register checks the passwords, then opens Home', (tester) async {
    await open(tester, FakeAuthNotifier());
    await tester.tap(find.text('New here? Create an account'));
    await tester.pumpAndSettle();

    await tester.enterText(field('Full name'), 'Sara Ahmed');
    await tester.enterText(field('Email'), 'sara@mail.com');
    await tester.enterText(field('Password'), 'password1');
    await tapButton(tester, 'Create account');
    expect(find.text('Use at least 10 characters'), findsOneWidget);

    await tester.enterText(field('Password'), 'Blue7River!Moon');
    await tester.enterText(field('Repeat password'), 'Blue7River!Mood');
    await tapButton(tester, 'Create account');
    expect(find.text('The passwords do not match'), findsOneWidget);

    await tester.enterText(field('Repeat password'), 'Blue7River!Moon');
    await tapButton(tester, 'Create account');
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('Register can fill in a strong password', (tester) async {
    await open(tester, FakeAuthNotifier());
    appRouter.push('/register');
    await tester.pumpAndSettle();

    final suggest = find.text('Suggest a strong password');
    await tester.ensureVisible(suggest);
    await tester.tap(suggest);
    await tester.pumpAndSettle();
    await tapButton(tester, 'Use this password');

    String text(String label) =>
        tester.widget<TextFormField>(field(label)).controller!.text;
    expect(checkPassword(text('Password')), null);
    expect(text('Repeat password'), text('Password'));
  });

  testWidgets('Forgot password asks for the code, then opens Home', (
    tester,
  ) async {
    final auth = FakeAuthNotifier();
    await open(tester, auth);
    await tester.enterText(field('Email'), 'sara@mail.com');
    await tester.ensureVisible(find.text('Forgot password?'));
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    // The email from Login is already there
    await tapButton(tester, 'Send code');
    expect(find.textContaining('If sara@mail.com'), findsOneWidget);

    await tapButton(tester, 'Save new password');
    expect(find.text('Enter the code from the email'), findsOneWidget);
    expect(auth.resetTo, null);

    await tester.enterText(field('Code from the email'), '123456');
    await tester.enterText(field('New password'), 'Blue7River!Moon');
    await tester.enterText(field('Repeat new password'), 'Blue7River!Moon');
    await tapButton(tester, 'Save new password');
    expect(auth.resetTo, 'Blue7River!Moon');
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('Profile shows the details, and Edit profile saves', (
    tester,
  ) async {
    await open(tester, FakeAuthNotifier(userId: 'u1'));
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Sara Ahmed'), findsOneWidget);
    expect(find.text('165 cm'), findsOneWidget);
    expect(find.text('Goal: build muscle'), findsOneWidget);

    await tester.tap(find.text('Edit profile'));
    await tester.pumpAndSettle();
    await tester.enterText(field('Height'), '99');
    await tapButton(tester, 'Save profile');
    expect(find.text('Height must be from 100 to 250 cm'), findsOneWidget);

    await tester.enterText(field('Height'), '170');
    await tester.ensureVisible(find.text('Advanced'));
    await tester.tap(find.text('Advanced'));
    await tapButton(tester, 'Save profile');
    expect(profiles.saved?.heightCm, 170);
    expect(profiles.saved?.level, 'advanced');
    expect(find.text('170 cm'), findsOneWidget); // back on Profile
  });

  testWidgets('Log out goes to Login, and the next user starts on Home', (
    tester,
  ) async {
    await open(tester, FakeAuthNotifier(userId: 'u1'));
    await tester.tap(find.byTooltip('Profile'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.enterText(field('Email'), 'omar@mail.com');
    await tester.enterText(field('Password'), 'password1');
    await tapButton(tester, 'Log in');
    expect(find.text('workouts this week'), findsOneWidget);
  });

  // 2.0 is the largest text Android offers. Any overflow fails the test.
  for (final path in [
    'welcome',
    '/',
    '/register',
    '/forgot-password',
    '/profile/edit',
  ]) {
    testWidgets('$path fits a small phone with the largest text', (
      tester,
    ) async {
      final auth = FakeAuthNotifier();
      await open(
        tester,
        auth,
        welcomeSeen: path != 'welcome',
        size: const Size(320, 568),
        textScale: 2,
      );
      if (path.length > 1 && path != 'welcome') appRouter.go(path);
      await tester.pumpAndSettle();
      expect(tester.takeException(), null);
    });
  }
}
