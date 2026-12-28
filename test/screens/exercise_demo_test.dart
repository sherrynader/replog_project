import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/models/workout_exercise.dart';
import 'package:replog/screens/exercises/muscle_style.dart';
import 'package:replog/screens/workouts/workout_form_screen.dart';
import 'package:replog/widgets/exercise_pictures.dart';
import 'package:replog/widgets/video_box.dart';
import 'package:video_player/video_player.dart';

import '../helpers/fake_workouts_notifier.dart';
import '../helpers/test_app.dart';

/// Acts like a video player without downloading or showing anything.
class FakePlayer extends VideoPlayerController {
  FakePlayer(this.url, {required this.shouldFail}) : super.networkUrl(url);

  final Uri url;
  final bool shouldFail;
  bool isDisposed = false;

  @override
  Future<void> initialize() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (shouldFail) throw Exception('no internet');
    value = value.copyWith(
      isInitialized: true,
      size: const Size(1920, 1080),
      duration: const Duration(seconds: 10),
    );
  }

  @override
  Future<void> play() async => value = value.copyWith(isPlaying: true);

  @override
  Future<void> pause() async => value = value.copyWith(isPlaying: false);

  @override
  Future<void> setLooping(bool looping) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> dispose() async {
    isDisposed = true;
    await super.dispose();
  }
}

const plank = WorkoutExercise(
  exerciseId: 'e2',
  exerciseName: 'Plank',
  muscleGroup: 'core',
  sets: 3,
  reps: 1,
  weightKg: 0,
);

const pullUp = WorkoutExercise(
  exerciseId: 'e3',
  exerciseName: 'Pull-up',
  muscleGroup: 'back',
  sets: 3,
  reps: 8,
  weightKg: 0,
);

const lunge = WorkoutExercise(
  exerciseId: 'e9',
  exerciseName: 'Lunge',
  muscleGroup: 'legs',
  sets: 3,
  reps: 10,
  weightKg: 0,
);

void main() {
  setUpAll(loadTestFont);

  final realPlayer = VideoBox.createPlayer;
  late List<FakePlayer> players;
  late bool shouldFail;

  setUp(() {
    players = [];
    shouldFail = false;
    VideoBox.createPlayer = (url) {
      final player = FakePlayer(url, shouldFail: shouldFail);
      players.add(player);
      return player;
    };
  });
  tearDown(() => VideoBox.createPlayer = realPlayer);

  Future<void> openForm(
    WidgetTester tester,
    List<WorkoutExercise> exercises, {
    Size size = const Size(360, 640),
    double textScale = 1,
  }) => pumpApp(
    tester,
    FakeWorkoutsNotifier(const ListState()),
    size: size,
    textScale: textScale,
    formArgs: WorkoutFormArgs(suggested: exercises),
  );

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
  }

  /// The photos are on screen when both are there.
  Finder photosOf(String name) => find.byWidgetPredicate(
    (widget) =>
        widget is ExercisePictures && widget.folderUrl.endsWith('/$name'),
  );

  Future<void> waitForVideo(WidgetTester tester) async {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();
  }

  testWidgets('a picked exercise shows its demonstration at once', (
    tester,
  ) async {
    await openForm(tester, []);
    await tester.tap(find.text('Add exercise'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pick Squat'));
    await tester.pumpAndSettle();

    expect(photosOf('squat'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
    expect(find.text('Finish'), findsOneWidget);
    expect(find.text('Hide demonstration'), findsOneWidget);
    expect(players, isEmpty); // the video is not downloaded yet
  });

  testWidgets('opens, plays, pauses and closes', (tester) async {
    await openForm(tester, [squat]);
    expect(photosOf('squat'), findsNothing); // closed for a suggestion

    await tap(tester, find.text('Show how to do it'));
    await tap(tester, find.text('Play video'));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await waitForVideo(tester);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(players.single.value.isPlaying, isTrue);

    await tap(tester, find.bySemanticsLabel('Pause video'));
    expect(players.single.value.isPlaying, isFalse);
    await tap(tester, find.bySemanticsLabel('Play video'));
    expect(players.single.value.isPlaying, isTrue);

    await tap(tester, find.text('Hide demonstration'));
    expect(find.byType(VideoBox), findsNothing);
    expect(players.single.isDisposed, isTrue);
  });

  testWidgets('each exercise has its own demonstration', (tester) async {
    await openForm(tester, [squat, pullUp]);
    await tap(tester, find.text('Show how to do it').first);
    await tap(tester, find.text('Show how to do it'));
    await tap(tester, find.text('Play video').first);
    await tap(tester, find.text('Play video'));
    await waitForVideo(tester);

    expect(players.map((player) => '${player.url}'), [
      'https://wger.de/squat.mp4',
      'https://example.com/pull-up.mp4',
    ]);

    // The video that is left still works after the other card is removed
    await tap(tester, find.byTooltip('Remove Squat'));
    await tester.pump();
    expect(players.first.isDisposed, isTrue);
    expect(players.last.isDisposed, isFalse);
    await tap(tester, find.bySemanticsLabel('Pause video'));
    expect(players.last.value.isPlaying, isFalse);
  });

  testWidgets('without a video it shows photos and steps', (tester) async {
    await openForm(tester, [plank]);
    await tap(tester, find.text('Show how to do it'));

    expect(photosOf('plank'), findsOneWidget);
    expect(find.text('Play video'), findsNothing);
    expect(find.text('1. Rest on your forearms'), findsOneWidget);
    expect(find.text('2. Keep breathing.'), findsOneWidget);
  });

  testWidgets('photos that cannot load become the muscle icon', (tester) async {
    // Tests have no internet, so every photo fails here
    await openForm(tester, [plank]);
    await tap(tester, find.text('Show how to do it'));
    await tester.pumpAndSettle();

    final icons = find.descendant(
      of: find.byType(ExercisePictures),
      matching: find.byIcon(muscleIcon('core')),
    );
    expect(icons, findsNWidgets(2));
    expect(tester.takeException(), null);
  });

  testWidgets('an exercise with nothing says so', (tester) async {
    await openForm(tester, [lunge]);
    expect(find.text('No demonstration for this exercise'), findsOneWidget);
    expect(find.text('Show how to do it'), findsNothing);
  });

  testWidgets('a failed video shows the photos, steps and Try again', (
    tester,
  ) async {
    shouldFail = true;
    await openForm(tester, [squat], size: const Size(320, 568), textScale: 1.3);
    await tap(tester, find.text('Show how to do it'));
    await tap(tester, find.text('Play video'));
    await waitForVideo(tester);
    expect(find.textContaining('The video could not load.'), findsOneWidget);
    expect(photosOf('squat'), findsOneWidget);
    expect(find.text('1. Bend your knees'), findsOneWidget);

    shouldFail = false;
    await tap(tester, find.text('Try again'));
    await waitForVideo(tester);
    expect(players.last.value.isPlaying, isTrue);
    expect(players.first.isDisposed, isTrue);
    expect(tester.takeException(), null);
  });

  testWidgets('a video that stops with an error falls back too', (
    tester,
  ) async {
    await openForm(tester, [squat]);
    await tap(tester, find.text('Show how to do it'));
    await tap(tester, find.text('Play video'));
    await waitForVideo(tester);

    players.single.value = const VideoPlayerValue.erroneous('no internet');
    await tester.pump();
    expect(find.text('Try again'), findsOneWidget);
    expect(tester.takeException(), null);
  });

  testWidgets('an old workout shows its demonstrations', (tester) async {
    final old = makeWorkout('1', 'Old day', DateTime(2026, 11, 2));
    await pumpApp(tester, FakeWorkoutsNotifier(ListState(items: [old])));
    await tester.tap(find.text('Old day'));
    await tester.pumpAndSettle();

    expect(find.text('45 min'), findsOneWidget);
    expect(photosOf('squat'), findsOneWidget);
  });

  test('an exercise row without links still works', () {
    final row = {'id': 'e1', 'name': 'Squat', 'muscle_group': 'legs'};
    expect(Exercise.fromMap(row).videoUrl, null);
    expect(Exercise.fromMap(row).imageUrl, null);

    final exercise = Exercise.fromMap({
      ...row,
      'video_url': 'https://a.b/c.mp4',
      'image_url': 'https://a.b/c',
    });
    expect(exercise.videoUrl, 'https://a.b/c.mp4');
    expect(exercise.imageUrl, 'https://a.b/c');
  });
}
