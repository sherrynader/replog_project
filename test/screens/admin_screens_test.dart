import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/admin_stats.dart';
import 'package:replog/models/admin_user.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/notifiers/admin_dashboard_notifier.dart';
import 'package:replog/notifiers/admin_exercises_notifier.dart';
import 'package:replog/notifiers/admin_role_notifier.dart';
import 'package:replog/notifiers/admin_users_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';
import 'package:replog/screens/admin/admin_shell.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/screens/home/main_shell.dart';
import 'package:replog/widgets/admin/muscle_donut_chart.dart';
import 'package:replog/widgets/admin/user_growth_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_account.dart';
import '../helpers/fake_admin.dart';

final today = DateTime.now();
DateTime daysAgo(int days) =>
    DateTime(today.year, today.month, today.day - days);

final stats = AdminStats(
  today: daysAgo(0),
  totalUsers: 14,
  activeUsers: 5,
  totalWorkouts: 87,
  totalExercises: 30,
  newUsersThisWeek: 2,
  workoutsThisWeek: 9,
  totalMinutes: 3480,
  averageMinutes: 40,
  registrations: [(day: daysAgo(0), count: 2), (day: daysAgo(20), count: 4)],
  workoutsByDay: [(day: daysAgo(0), count: 9)],
  topExercises: const [(name: 'Squat', count: 21), (name: 'Plank', count: 7)],
  muscleGroups: const [(name: 'legs', count: 20), (name: 'core', count: 10)],
);

final users = [
  AdminUser(
    id: 'a',
    fullName: 'Sara Ahmed',
    email: 'sara@mail.com',
    registeredAt: daysAgo(1),
    lastWorkout: daysAgo(2),
    workoutCount: 3,
    totalMinutes: 100,
  ),
  AdminUser(
    id: 'b',
    fullName: '',
    email: 'long.email.address.without.a.name@example-company.com',
    registeredAt: daysAgo(60),
  ),
];

const exercises = [
  Exercise(
    id: '1',
    name: 'Bench press',
    muscleGroup: 'chest',
    equipment: 'Barbell',
    instructions: 'Lower the bar slowly.',
    difficulty: 'beginner',
  ),
  Exercise(
    id: '2',
    name: 'Old squat',
    muscleGroup: 'legs',
    equipment: 'Band',
    isArchived: true,
  ),
];

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  late FakeAdminExercises library;
  late FakeAdminDashboard dashboard;
  late FakeAuthNotifier auth;

  Future<void> open(
    WidgetTester tester, {
    UserRole role = UserRole.admin,
    Size size = const Size(390, 844),
    double textScale = 1,
    ListState<AdminStats>? numbers,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    SharedPreferences.setMockInitialValues({'welcome_seen': true});
    library = FakeAdminExercises(exercises);
    dashboard = FakeAdminDashboard(numbers ?? ListState(items: [stats]));
    auth = FakeAuthNotifier(userId: 'u1');
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => auth),
          profileProvider.overrideWith(
            () => FakeProfileNotifier(
              const Profile(
                id: 'u1',
                fullName: 'Nour Ali',
                level: 'beginner', // so the first questions are not asked
              ),
            ),
          ),
          roleProvider.overrideWithBuild((ref, notifier) {
            final isLoggedIn = ref.watch(authProvider) != null;
            return isLoggedIn ? role : UserRole.user;
          }),
          adminUsersProvider.overrideWith(
            () => FakeAdminUsers(ListState(items: users)),
          ),
          adminDashboardProvider.overrideWith(() => dashboard),
          adminExercisesProvider.overrideWith(() => library),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, String name) async {
    await tester.tap(find.byTooltip(name));
    await tester.pumpAndSettle();
  }

  Future<void> scrollTo(WidgetTester tester, Finder target) {
    return tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }

  /// Opens dropdown number [index] of the form and chooses [choice].
  Future<void> choose(WidgetTester tester, int index, String choice) async {
    final dropdown = find.byType(DropdownButtonFormField<String?>).at(index);
    await tester.ensureVisible(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(choice).last);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find
        .ancestor(of: find.text(label), matching: find.byType(Column))
        .first,
    matching: find.byType(TextFormField),
  );

  Future<void> tapText(WidgetTester tester, String text) async {
    final target = find.text(text).last;
    await tester.ensureVisible(target);
    await tester.pumpAndSettle();
    await tester.tap(target);
    await tester.pumpAndSettle();
  }

  testWidgets('an admin gets four admin tabs and none of the user tabs', (
    tester,
  ) async {
    await open(tester);
    expect(find.byType(AdminShell), findsOneWidget);
    expect(find.byType(MainShell), findsNothing);
    for (final tab in ['Dashboard', 'Users', 'Exercises', 'Profile']) {
      expect(find.byTooltip(tab), findsOneWidget);
    }
    expect(find.byTooltip('Workouts'), findsNothing);
  });

  testWidgets('a normal user gets the normal tabs and no admin route', (
    tester,
  ) async {
    await open(tester, role: UserRole.user);
    for (final path in ['/admin/user', '/admin/exercise', '/admin/password']) {
      appRouter.go(path);
      await tester.pumpAndSettle();
      expect(find.byType(MainShell), findsOneWidget, reason: path);
      expect(find.byType(AdminShell), findsNothing, reason: path);
      expect(find.text('Add exercise'), findsNothing, reason: path);
      expect(find.text('Current password'), findsNothing, reason: path);
    }
  });

  testWidgets('without an answer about the role, no tabs open', (tester) async {
    await open(tester, role: UserRole.failed);
    expect(find.byType(MainShell), findsNothing);
    expect(find.byType(AdminShell), findsNothing);
    expect(find.text('Retry'), findsOneWidget);

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('the dashboard shows the numbers and charts', (tester) async {
    await open(tester);
    expect(find.textContaining('Welcome, Nour'), findsOneWidget);
    for (final number in ['14', '5', '87', '30']) {
      expect(find.text(number), findsWidgets);
    }

    await scrollTo(tester, find.byType(UserGrowthChart));
    await tapText(tester, '7 days');
    final chart = tester.widget<UserGrowthChart>(find.byType(UserGrowthChart));
    expect(chart.points.map((point) => point.count), [
      12, 12, 12, 12, 12, 12, 14, //
    ]);
    // Tapping the left side shows the first day
    await tester.tapAt(
      tester.getCenter(find.byType(UserGrowthChart)) - const Offset(150, 0),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('12 users on'), findsOneWidget);

    await scrollTo(tester, find.byType(MuscleDonutChart));
    expect(find.text('Legs: 20'), findsOneWidget);
    expect(find.text('Chest: 0'), findsOneWidget);
  });

  testWidgets('the dashboard has empty charts and a retry', (tester) async {
    await open(
      tester,
      numbers: ListState(items: [AdminStats(today: daysAgo(0))]),
    );
    await scrollTo(tester, find.text('No users yet.'));
    await scrollTo(tester, find.text('No exercises logged yet.'));

    await tester.pumpWidget(const SizedBox());
    await open(tester, numbers: const ListState(error: 'No internet.'));
    expect(find.text('No internet.'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    expect(dashboard.loads, 1);
  });

  testWidgets('users can be searched, filtered and opened', (tester) async {
    await open(tester);
    await openTab(tester, 'Users');
    expect(find.text('2 registered users'), findsOneWidget);
    expect(find.text('No name yet'), findsOneWidget);

    await tester.tap(find.text('Inactive').first);
    await tester.pumpAndSettle();
    expect(find.text('Sara Ahmed'), findsNothing);
    await tester.tap(find.text('All'));
    await tester.enterText(find.byType(TextField).first, 'sara@');
    await tester.pumpAndSettle();
    expect(find.text('No name yet'), findsNothing);

    await tester.tap(find.text('Sara Ahmed'));
    await tester.pumpAndSettle();
    expect(find.text('User details'), findsOneWidget);
    expect(find.text('33 min'), findsOneWidget); // 100 / 3
    expect(find.byType(TextFormField), findsNothing); // nothing to change
  });

  testWidgets('a new exercise is checked, then saved once', (tester) async {
    await open(tester);
    await openTab(tester, 'Exercises');
    expect(find.text('Old squat'), findsNothing);
    await tester.tap(find.byTooltip('Add exercise'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Add exercise');
    expect(library.saved, isEmpty);
    expect(find.text('Enter a name.'), findsOneWidget);
    expect(find.text('Choose a muscle group.'), findsOneWidget);
    expect(find.text('Write at least one step.'), findsOneWidget);

    await tester.enterText(field('Name'), 'bench press');
    await tester.pumpAndSettle();
    expect(find.text('This exercise already exists.'), findsOneWidget);
    await tester.enterText(field('Name'), 'Goblet squat');
    await choose(tester, 0, 'Legs');
    await choose(tester, 1, 'Dumbbells');
    await tester.enterText(
      field('Instructions, one step on each line'),
      'Hold the weight.\nLower your hips.',
    );
    await tester.enterText(
      field('Link to a video (optional)'),
      'https://youtube.com/watch?v=1',
    );
    await tapText(tester, 'Add exercise');
    expect(library.saved, isEmpty); // the video link is wrong
    await tester.enterText(
      field('Link to a video (optional)'),
      'https://a.com/squat.mp4',
    );
    await tester.pumpAndSettle();
    expect(find.text('Play video'), findsOneWidget); // the preview

    // A double tap saves only once
    final button = find.text('Add exercise').last;
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.tap(button, warnIfMissed: false);
    await tester.pumpAndSettle();
    final saved = library.saved.single;
    expect(saved.name, 'Goblet squat');
    expect(saved.equipment, 'Dumbbells');
    expect(saved.videoUrl, 'https://a.com/squat.mp4');
    expect(saved.difficulty, null);
    expect(find.byType(AdminShell), findsOneWidget); // back on the list
  });

  testWidgets('editing starts with the saved values, errors keep them', (
    tester,
  ) async {
    await open(tester);
    await openTab(tester, 'Exercises');
    await tapText(tester, 'Edit');
    expect(find.text('Edit exercise'), findsOneWidget);
    expect(find.text('Bench press'), findsOneWidget);
    expect(find.text('Barbell'), findsOneWidget);
    expect(find.text('Beginner'), findsOneWidget);

    library.error = 'Could not save.';
    await tapText(tester, 'Save changes');
    expect(find.text('Could not save.'), findsOneWidget);
    library.error = null;
    await tapText(tester, 'Save changes');
    expect(library.saved.single.id, '1');
  });

  testWidgets('archiving asks first, and archived ones can be restored', (
    tester,
  ) async {
    await open(tester);
    await openTab(tester, 'Exercises');
    await tapText(tester, 'Archive');
    expect(find.textContaining('12 saved workouts use it'), findsOneWidget);
    await tapText(tester, 'Cancel');
    expect(library.archived, isEmpty);

    await tapText(tester, 'Archive');
    await tapText(tester, 'Archive');
    expect(library.archived, [('1', true)]);

    await tester.tap(find.text('Archived'));
    await tester.pumpAndSettle();
    expect(find.text('Old squat'), findsOneWidget);
    await tapText(tester, 'Restore');
    expect(library.archived.last, ('2', false));
  });

  testWidgets('the profile shows the role, and Log out goes to Login', (
    tester,
  ) async {
    await open(tester);
    await openTab(tester, 'Profile');
    expect(find.text('Administrator'), findsOneWidget);
    expect(find.text('sara@mail.com'), findsWidgets);

    await tapText(tester, 'Change password');
    await tapText(tester, 'Change password');
    expect(find.text('Enter your current password'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tapText(tester, 'Log out');
    expect(find.byType(AdminShell), findsNothing);
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('everything fits on a small phone with large text', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 568), textScale: 2);
    await scrollTo(tester, find.byType(MuscleDonutChart));
    for (final tab in ['Users', 'Exercises', 'Profile']) {
      await openTab(tester, tab);
    }
    appRouter.push('/admin/user', extra: 'b');
    await tester.pumpAndSettle();
    appRouter.push('/admin/exercise', extra: exercises.first);
    await tester.pumpAndSettle();
    appRouter.push('/admin/password');
    await tester.pumpAndSettle();
    expect(tester.takeException(), null);
  });
}
