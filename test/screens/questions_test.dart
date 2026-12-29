import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
// Comes with image_picker
// ignore: depend_on_referenced_packages
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:replog/app.dart';
import 'package:replog/core/app_router.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/goal.dart';
import 'package:replog/models/profile.dart';
import 'package:replog/models/weight_log.dart';
import 'package:replog/notifiers/admin_role_notifier.dart';
import 'package:replog/notifiers/auth_notifier.dart';
import 'package:replog/notifiers/equipment_notifier.dart';
import 'package:replog/notifiers/goals_notifier.dart';
import 'package:replog/notifiers/my_equipment_notifier.dart';
import 'package:replog/notifiers/profile_notifier.dart';
import 'package:replog/notifiers/weight_notifier.dart';
import 'package:replog/screens/home/home_theme.dart';
import 'package:replog/widgets/suggestion_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/fake_account.dart';

class FakeGoals extends GoalsNotifier {
  FakeGoals([this.saved = const []]);

  List<Goal> saved;
  String? error;

  @override
  ListState<Goal> build() => ListState(items: saved);

  @override
  Future<void> load() async => state = ListState(items: saved, error: error);

  @override
  Future<bool> addItem(Goal goal) async {
    saved = [...saved, goal];
    return true;
  }

  @override
  Future<bool> editItem(Goal goal) async {
    saved = [goal];
    return true;
  }
}

class FakeWeights extends WeightNotifier {
  final List<WeightLog> added = [];

  @override
  ListState<WeightLog> build() => const ListState();

  @override
  Future<void> load() async => state = ListState(items: added);

  @override
  Future<bool> addItem(WeightLog log) async {
    added.add(log);
    return true;
  }
}

/// Always gives the same photo, like a user choosing it in the gallery.
class FakePicker extends ImagePickerPlatform {
  FakePicker(this.photo);

  final Uint8List photo;

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async => XFile.fromData(photo);
}

const newUser = Profile(id: 'u1', fullName: 'Sara');

void main() {
  setUpAll(() => HomeTheme.useGoogleFonts = false);

  late FakeGoals goals;
  late FakeWeights weights;
  late FakeProfileNotifier profiles;

  Future<void> open(
    WidgetTester tester, {
    Profile profile = newUser,
    List<Goal> saved = const [],
    Map<String, Object> memory = const {},
    Size size = const Size(390, 844),
    double textScale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    SharedPreferences.setMockInitialValues({'welcome_seen': true, ...memory});
    goals = FakeGoals(saved);
    weights = FakeWeights();
    profiles = FakeProfileNotifier(profile);
    appRouter.go('/');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authProvider.overrideWith(() => FakeAuthNotifier(userId: 'u1')),
          currentUserIdProvider.overrideWithValue(null),
          roleProvider.overrideWithBuild((ref, notifier) => UserRole.user),
          profileProvider.overrideWith(() => profiles),
          goalsProvider.overrideWith(() => goals),
          weightLogsProvider.overrideWith(() => weights),
        ],
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text));
    await tester.pumpAndSettle();
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  /// Answers the first five questions and stops on height and weight.
  Future<void> answer(WidgetTester tester) async {
    for (final option in ['Build muscle', 'Advanced', 'Home']) {
      await tapText(tester, option);
      await tapText(tester, 'Next');
    }
    // Dumbbells are chosen already
    await tapText(tester, 'Bench');
    await tapText(tester, 'Next');
    await tapText(tester, '4 days');
    await tapText(tester, 'Next');
  }

  Finder field(String label) => find.widgetWithText(TextFormField, label);

  testWidgets('the answers are saved, then Home opens', (tester) async {
    await open(tester);
    expect(find.text('What is your goal?'), findsOneWidget);

    await answer(tester);
    await tester.enterText(field('Height'), '165');
    await tester.enterText(field('Weight'), '62.5');
    await tapText(tester, 'Next');
    expect(find.text('Add a photo'), findsOneWidget);
    await tapText(tester, 'Finish');

    expect(profiles.saved?.fitnessGoal, 'build_muscle');
    expect(profiles.saved?.level, 'advanced');
    expect(profiles.saved?.heightCm, 165);
    expect(profiles.saved?.fullName, 'Sara');
    expect(goals.saved.single.type, GoalType.weeklyWorkouts);
    expect(goals.saved.single.target, 4);
    expect(weights.added.single.weightKg, 62.5);
    expect(find.byType(SuggestionCard), findsNWidgets(2));
    expect(find.text('workouts this week'), findsOneWidget);

    final app = tester.element(find.byType(MyApp));
    final container = ProviderScope.containerOf(app);
    expect(container.read(equipmentProvider), 'home');
    expect(container.read(myEquipmentProvider), {'dumbbell', 'bench'});
  });

  testWidgets('Next needs an answer, and Back keeps it', (tester) async {
    await open(tester);
    await tapText(tester, 'Next');
    expect(find.text('What is your goal?'), findsOneWidget);

    await tapText(tester, 'Lose weight');
    await tapText(tester, 'Next');
    expect(find.text('What is your level?'), findsOneWidget);

    await tapText(tester, 'Back');
    await tapText(tester, 'Next');
    expect(find.text('What is your level?'), findsOneWidget);
  });

  testWidgets('height and weight can stay empty, but not wrong', (
    tester,
  ) async {
    await open(tester);
    await answer(tester);
    await tester.enterText(field('Weight'), '20');
    await tapText(tester, 'Next');
    expect(find.text('Weight must be from 30 to 300 kg.'), findsOneWidget);
    expect(profiles.saved, null);

    await tester.enterText(field('Weight'), '');
    await tapText(tester, 'Next');
    await tapText(tester, 'Finish');
    expect(profiles.saved?.heightCm, null);
    expect(weights.added, isEmpty);
  });

  testWidgets('a chosen photo is shown, can be removed, and is saved', (
    tester,
  ) async {
    final photo = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAIAAACQd1PeAAAADElEQVR4nGNg'
      'YGAAAAAEAAH2FzhVAAAAAElFTkSuQmCC',
    );
    ImagePickerPlatform.instance = FakePicker(photo);
    await open(tester);
    await answer(tester);
    await tapText(tester, 'Next');

    await tapText(tester, 'Add a photo');
    await tapText(tester, 'Choose from gallery');
    expect(find.text('Change photo'), findsOneWidget);
    await tapText(tester, 'Remove photo');
    expect(find.text('Add a photo'), findsOneWidget);

    await tapText(tester, 'Add a photo');
    await tapText(tester, 'Choose from gallery');
    await tapText(tester, 'Finish');
    expect(profiles.savedPhoto, photo);
  });

  testWidgets('a goal the user already has is changed, not added', (
    tester,
  ) async {
    await open(
      tester,
      saved: const [Goal(id: 'g1', type: GoalType.weeklyWorkouts, target: 2)],
    );
    await answer(tester);
    await tapText(tester, 'Next');
    await tapText(tester, 'Finish');

    expect(goals.saved.single.id, 'g1');
    expect(goals.saved.single.target, 4);
  });

  testWidgets('without internet the answers stay and a message shows', (
    tester,
  ) async {
    await open(tester);
    await answer(tester);
    await tapText(tester, 'Next');
    goals.error = 'Could not load goals. Please try again.';
    await tapText(tester, 'Finish');
    expect(find.text(goals.error!), findsOneWidget);
    expect(profiles.saved, null);

    goals.error = null;
    await tapText(tester, 'Finish');
    expect(profiles.saved?.level, 'advanced');
  });

  testWidgets('Skip opens Home and is remembered', (tester) async {
    await open(tester);
    await tapText(tester, 'Skip');
    expect(find.text('workouts this week'), findsOneWidget);

    final memory = await SharedPreferences.getInstance();
    final keys = memory.getKeys().where((key) => key.contains('questions'));
    expect(memory.getBool(keys.single), true);

    await tester.pumpWidget(const SizedBox()); // open the app again
    await open(tester, memory: {keys.single: true});
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('a user with a goal is not asked', (tester) async {
    await open(
      tester,
      profile: const Profile(id: 'u1', fullName: 'S', fitnessGoal: 'stay_fit'),
    );
    expect(find.text('workouts this week'), findsOneWidget);
  });

  testWidgets('every question fits a small phone with the largest text', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 568), textScale: 2);
    await answer(tester);
    await tapText(tester, 'Next');
    expect(find.text('Finish'), findsOneWidget);
    expect(tester.takeException(), null);
  });
}
