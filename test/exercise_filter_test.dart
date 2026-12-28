import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/exercise.dart';
import 'package:replog/screens/exercises/exercise_filter.dart';

void main() {
  const squat = Exercise(name: 'Squat', muscleGroup: 'legs');
  const legPress = Exercise(name: 'Leg press', muscleGroup: 'legs');
  const benchPress = Exercise(name: 'Bench press', muscleGroup: 'chest');
  const all = [squat, legPress, benchPress];

  test('no search and no muscle keeps every exercise', () {
    expect(filterExercises(all), all);
  });

  test('search ignores capital letters and spaces around the text', () {
    expect(filterExercises(all, search: ' PRESS '), [legPress, benchPress]);
  });

  test('a muscle keeps only its own exercises', () {
    expect(filterExercises(all, muscle: 'legs'), [squat, legPress]);
  });

  test('search and muscle must both match', () {
    expect(filterExercises(all, search: 'press', muscle: 'legs'), [legPress]);
  });

  test('the result is empty when nothing matches', () {
    expect(filterExercises(all, search: 'squat', muscle: 'chest'), isEmpty);
  });
}
