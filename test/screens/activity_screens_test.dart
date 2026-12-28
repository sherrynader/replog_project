import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/activity.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/water_log.dart';
import 'package:replog/notifiers/activities_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/water_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';

/// These keep their items in memory, so the screens need no server.
class FakeActivities extends ActivitiesNotifier {
  FakeActivities(this.first);

  final ListState<Activity> first;

  @override
  ListState<Activity> build() => first;

  @override
  Future<void> load() async => state = const ListState();

  @override
  Future<bool> addItem(Activity activity) => _set([activity, ...state.items]);

  @override
  Future<bool> editItem(Activity activity) => _set([
    for (final item in state.items) item.id == activity.id ? activity : item,
  ]);

  @override
  Future<bool> deleteItem(String id) =>
      _set(state.items.where((item) => item.id != id).toList());

  Future<bool> _set(List<Activity> items) async {
    state = ListState(items: items);
    return true;
  }
}

class FakeWater extends WaterNotifier {
  FakeWater(this.first);

  final ListState<WaterLog> first;
  int _nextId = 1;

  @override
  ListState<WaterLog> build() => first;

  @override
  Future<void> load() async => state = const ListState();

  @override
  Future<bool> addItem(WaterLog log) async {
    final saved = WaterLog(
      id: '${_nextId++}',
      amountMl: log.amountMl,
      logDate: log.logDate,
    );
    state = ListState(items: [saved, ...state.items]);
    return true;
  }

  @override
  Future<bool> deleteItem(String id) async {
    state = ListState(
      items: state.items.where((item) => item.id != id).toList(),
    );
    return true;
  }
}

class FakeGoals extends GoalsNotifier {
  FakeGoals(this.first);

  final ListState<Goal> first;
  bool shouldFail = false;

  @override
  ListState<Goal> build() => first;

  @override
  Future<bool> addItem(Goal goal) => _set([...state.items, goal]);

  @override
  Future<bool> editItem(Goal goal) =>
      _set([for (final item in state.items) item.id == goal.id ? goal : item]);

  @override
  Future<bool> deleteItem(String id) =>
      _set(state.items.where((item) => item.id != id).toList());

  Future<bool> _set(List<Goal> items) async {
    state = shouldFail
        ? ListState(items: state.items, error: 'No internet.')
        : ListState(items: items);
    return !shouldFail;
  }
}

const waterGoal = Goal(id: 'g1', type: GoalType.dailyWater, target: 2000);
const workoutGoal = Goal(id: 'g2', type: GoalType.weeklyWorkouts, target: 4);

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final walk = Activity(
    id: 'a1',
    type: ActivityType.walk,
    durationMin: 42,
    distanceKm: 3.4,
    activityDate: today,
  );
  final oldRun = Activity(
    id: 'a2',
    type: ActivityType.run,
    durationMin: 20,
    activityDate: DateTime(2026, 1, 5),
  );

  late FakeGoals goalsNotifier;

  Future<void> open(
    WidgetTester tester,
    String path, {
    ListState<Activity> activities = const ListState(),
    ListState<WaterLog> water = const ListState(),
    ListState<Goal> goals = const ListState(),
    Size size = const Size(360, 1400),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    goalsNotifier = FakeGoals(goals);
    appRouter.go('/');

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          activitiesProvider.overrideWith(() => FakeActivities(activities)),
          waterLogsProvider.overrideWith(() => FakeWater(water)),
          goalsProvider.overrideWith(() => goalsNotifier),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pump();
    if (path == 'tab') {
      await tester.tap(find.byTooltip('Activity'));
    } else {
      appRouter.push(path);
    }
    // Not pumpAndSettle, because a loading circle never settles
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  group('Activity tab', () {
    testWidgets('adds water and undoes it', (tester) async {
      await open(tester, 'tab', goals: const ListState(items: [waterGoal]));
      expect(find.text('of 2,000 ml'), findsOneWidget);

      final undo = find.widgetWithIcon(IconButton, Icons.undo_rounded);
      expect(tester.widget<IconButton>(undo).onPressed, null);

      await tap(tester, find.text('+250 ml'));
      await tap(tester, find.text('+500 ml'));
      expect(find.text('750'), findsOneWidget);

      await tap(tester, undo);
      expect(find.text('250'), findsOneWidget);
    });

    testWidgets('turns the water buttons off while saving', (tester) async {
      await open(tester, 'tab', water: const ListState(isLoading: true));
      final button = find.widgetWithText(FilledButton, '+250 ml');
      expect(tester.widget<FilledButton>(button).onPressed, null);
    });

    testWidgets('shows a water error and reloads', (tester) async {
      await open(
        tester,
        'tab',
        water: const ListState(error: 'Could not add the water.'),
      );
      expect(tester.takeException(), null);
      await tap(tester, find.text('Reload'));
      expect(find.text('Could not add the water.'), findsNothing);
    });

    testWidgets('splits today from earlier', (tester) async {
      await open(tester, 'tab', activities: ListState(items: [walk, oldRun]));
      expect(find.text('42 min, 3.4 km'), findsOneWidget);
      expect(find.text('5 Jan 2026, 20 min'), findsOneWidget);
      expect(find.text('Earlier'), findsOneWidget);
    });

    testWidgets('shows loading, error and empty', (tester) async {
      await open(tester, 'tab', activities: const ListState(isLoading: true));
      expect(find.byType(CircularProgressIndicator), findsNWidgets(2));

      await tester.pumpWidget(const SizedBox());
      await open(tester, 'tab', activities: const ListState(error: 'Oops.'));
      expect(find.text('Oops.'), findsOneWidget);
      await tap(tester, find.text('Retry'));
      expect(find.text('No activities yet'), findsOneWidget);
    });

    testWidgets('shows the weekly goals and opens them all', (tester) async {
      await open(
        tester,
        'tab',
        goals: const ListState(items: [workoutGoal, waterGoal]),
      );
      expect(find.text('0 of 4'), findsOneWidget);
      expect(find.text('Water per day'), findsNothing);

      await tap(tester, find.text('Weekly goals'));
      expect(find.text('Water per day'), findsOneWidget);
    });
  });

  group('Activity form', () {
    testWidgets('checks the fields, then adds', (tester) async {
      await open(tester, 'tab');
      await tap(tester, find.byTooltip('New activity'));
      await tap(tester, find.text('Add activity'));
      expect(find.text('Enter the duration in minutes.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '30');
      await tester.enterText(find.byType(TextFormField).last, 'far');
      await tap(tester, find.text('Add activity'));
      expect(find.text('Enter a number, such as 3.4.'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).last, '');
      await tap(tester, find.text('Walk'));
      await tap(tester, find.text('Swim').last);
      await tap(tester, find.text('Add activity'));
      expect(find.text('New activity'), findsNothing);
      expect(find.text('Swim'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);
    });

    testWidgets('edits a saved activity', (tester) async {
      await open(tester, 'tab', activities: ListState(items: [walk]));
      await tap(tester, find.text('Walk'));
      expect(find.text('Edit activity'), findsOneWidget);
      expect(find.text('3.4'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '50');
      await tap(tester, find.text('Save changes'));
      expect(find.text('50 min, 3.4 km'), findsOneWidget);
    });

    testWidgets('deletes only after confirming', (tester) async {
      await open(tester, 'tab', activities: ListState(items: [walk]));
      await tap(tester, find.text('Walk'));
      await tap(tester, find.text('Delete activity'));
      await tap(tester, find.text('Cancel'));
      expect(find.text('Edit activity'), findsOneWidget);

      await tap(tester, find.text('Delete activity'));
      await tap(tester, find.text('Delete'));
      expect(find.text('No activities yet'), findsOneWidget);
    });
  });

  group('Goals', () {
    testWidgets('a new user adds a first goal', (tester) async {
      await open(tester, '/goals');
      expect(find.text('No goals yet'), findsOneWidget);

      await tap(tester, find.text('Add goal'));
      await tap(tester, find.text('Add goal'));
      expect(find.text('Enter a number.'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), '4');
      await tap(tester, find.text('Add goal'));
      expect(find.text('0 of 4'), findsOneWidget);
    });

    testWidgets('offers only the types that are left', (tester) async {
      await open(
        tester,
        '/goals/form',
        goals: const ListState(items: [workoutGoal]),
      );
      await tap(tester, find.text('Active minutes per week'));
      expect(find.text('Water per day'), findsOneWidget);
      expect(find.text('Workouts per week'), findsNothing);
    });

    testWidgets('adds a goal of another type', (tester) async {
      await open(tester, '/goals');
      await tap(tester, find.text('Add goal'));
      await tap(tester, find.text('Workouts per week'));
      await tap(tester, find.text('Water per day').last);
      expect(find.text('Target in ml'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), '2000');
      await tap(tester, find.text('Add goal'));
      expect(find.text('0 of 2,000'), findsOneWidget);
      expect(tester.takeException(), null);
    });

    testWidgets('hides Add goal when every type is set', (tester) async {
      await open(
        tester,
        '/goals',
        goals: ListState(
          items: [
            for (final type in GoalType.values)
              Goal(id: type.name, type: type, target: 60),
          ],
        ),
      );
      expect(find.text('Target weight'), findsOneWidget);
      expect(find.text('Add goal'), findsNothing);
    });

    testWidgets('keeps the form open when saving fails', (tester) async {
      await open(tester, '/goals', goals: const ListState(items: [waterGoal]));
      await tap(tester, find.text('Water per day'));
      expect(find.text('2000'), findsOneWidget);

      goalsNotifier.shouldFail = true;
      await tester.enterText(find.byType(TextFormField), '2500');
      await tap(tester, find.text('Save changes'));
      expect(find.text('No internet.'), findsOneWidget);
      expect(find.text('2500'), findsOneWidget);
    });

    testWidgets('edits, then deletes after confirming', (tester) async {
      await open(tester, '/goals', goals: const ListState(items: [waterGoal]));
      await tap(tester, find.text('Water per day'));
      await tester.enterText(find.byType(TextFormField), '2500');
      await tap(tester, find.text('Save changes'));
      expect(find.text('0 of 2,500'), findsOneWidget);

      await tap(tester, find.text('Water per day'));
      await tap(tester, find.text('Delete goal'));
      await tap(tester, find.text('Delete'));
      expect(find.text('No goals yet'), findsOneWidget);
    });
  });

  // Flutter's own checks: button size, a label on every button, contrast.
  const guidelines = <String, AccessibilityGuideline>{
    'tap targets': androidTapTargetGuideline,
    'labels': labeledTapTargetGuideline,
    'contrast': textContrastGuideline,
  };
  for (final path in ['tab', '/activity/form', '/goals', '/goals/form']) {
    for (final guideline in guidelines.entries) {
      testWidgets('$path: ${guideline.key}', (tester) async {
        final handle = tester.ensureSemantics();
        await open(
          tester,
          path,
          activities: ListState(items: [walk, oldRun]),
          goals: const ListState(items: [workoutGoal, waterGoal]),
        );
        await expectLater(tester, meetsGuideline(guideline.value));
        handle.dispose();
      });
    }

    testWidgets('$path fits a small phone with the largest text', (
      tester,
    ) async {
      await open(
        tester,
        path,
        activities: ListState(items: [walk, oldRun]),
        water: const ListState(error: 'Could not load your water.'),
        goals: const ListState(items: [workoutGoal, waterGoal]),
        size: const Size(320, 640),
        textScale: 2,
      );
      for (var i = 0; i < 10; i++) {
        await tester.dragFrom(const Offset(160, 450), const Offset(0, -250));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), null);
    });
  }
}
