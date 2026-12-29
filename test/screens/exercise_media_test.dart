import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/list_state.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/notifiers/exercises_notifier.dart';
import 'package:replog/notifiers/favorites_notifier.dart';
import 'package:replog/notifiers/workouts_notifier.dart';
import 'package:replog/screens/exercises/exercise_details_screen.dart';
import 'package:replog/screens/exercises/exercise_media.dart';
import 'package:replog/widgets/exercise_pictures.dart';
import 'package:replog/widgets/video_box.dart';

import '../helpers/test_app.dart' show loadTestFont;
import 'exercise_demo_test.dart' show FakePlayer;

const squat = Exercise(
  id: '1',
  name: 'Squat',
  muscleGroup: 'legs',
  instructions: 'Bend your knees. Stand up again.',
  imageUrl: 'https://photos.test/squat',
  videoUrl: 'https://wger.de/squat.mp4',
);

class FakeExercisesNotifier extends ExercisesNotifier {
  @override
  ListState<Exercise> build() => const ListState();
}

class FakeFavoritesNotifier extends FavoritesNotifier {
  @override
  Set<String> build() => {};
}

Future<void> pumpDetails(
  WidgetTester tester,
  Exercise exercise, {
  double textScale = 1,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        exercisesProvider.overrideWith(FakeExercisesNotifier.new),
        workoutsProvider.overrideWithBuild((ref, _) => const ListState()),
        favoriteIdsProvider.overrideWith(FakeFavoritesNotifier.new),
      ],
      child: MaterialApp(
        theme: ThemeData(fontFamily: 'TestFont'),
        home: ExerciseDetailsScreen(exercise: exercise),
      ),
    ),
  );
  await tester.pump();
}

Future<void> tap(WidgetTester tester, String label) async {
  await tester.ensureVisible(find.text(label));
  await tester.pump();
  await tester.tap(find.text(label));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100)); // the video loads
  await tester.pump();
}

void main() {
  setUpAll(loadTestFont);

  final realPlayer = VideoBox.createPlayer;
  var shouldFail = false;

  setUp(() {
    shouldFail = false;
    VideoBox.createPlayer = (url) => FakePlayer(url, shouldFail: shouldFail);
  });
  tearDown(() => VideoBox.createPlayer = realPlayer);

  testWidgets('shows the photos, then the video', (tester) async {
    await pumpDetails(tester, squat);
    expect(find.byType(ExercisePictures), findsOneWidget);
    expect(find.byType(VideoBox), findsNothing);
    expect(find.text('Bend your knees.'), findsOneWidget);

    await tap(tester, 'Play video');
    expect(find.byType(VideoBox), findsOneWidget);
    expect(find.byType(ExercisePictures), findsNothing);
    expect(find.textContaining('CC BY-SA 4.0'), findsOneWidget);
  });

  testWidgets('goes back to the photos when the video fails', (tester) async {
    shouldFail = true;
    await pumpDetails(tester, squat);
    await tap(tester, 'Play video');
    expect(find.byType(ExercisePictures), findsOneWidget);
    expect(find.textContaining('The video could not load.'), findsOneWidget);

    shouldFail = false;
    await tap(tester, 'Try again');
    expect(find.byType(VideoBox), findsOneWidget);
  });

  testWidgets('hides the card without photos and video', (tester) async {
    const row = Exercise(id: '2', name: 'Row', muscleGroup: 'back');
    await pumpDetails(tester, row);
    expect(find.byType(ExerciseMedia), findsNothing);
  });

  testWidgets('fits large text on a small phone', (tester) async {
    await pumpDetails(tester, squat, textScale: 2);
    expect(tester.takeException(), isNull);
    await tap(tester, 'Play video');
    expect(tester.takeException(), isNull);
  });
}
