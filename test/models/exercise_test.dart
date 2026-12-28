import 'package:flutter_test/flutter_test.dart';
import 'package:replog/models/exercise.dart';

void main() {
  test('fromMap reads every column', () {
    final exercise = Exercise.fromMap({
      'id': 'e1',
      'user_id': 'u1',
      'name': 'Squat',
      'muscle_group': 'legs',
      'equipment': 'Barbell',
      'instructions': 'Bend your knees.',
    });

    expect(exercise.id, 'e1');
    expect(exercise.name, 'Squat');
    expect(exercise.muscleGroup, 'legs');
    expect(exercise.equipment, 'Barbell');
    expect(exercise.instructions, 'Bend your knees.');
    expect(exercise.isMine, isTrue);
  });

  test('a starter exercise is not mine, and empty columns become text', () {
    final exercise = Exercise.fromMap({
      'id': 'e2',
      'user_id': null,
      'name': 'Plank',
      'muscle_group': 'core',
      'equipment': null,
      'instructions': null,
    });

    expect(exercise.isMine, isFalse);
    expect(exercise.equipment, '');
    expect(exercise.instructions, '');
  });

  test('toMap leaves out id and user_id', () {
    const exercise = Exercise(
      id: 'e1',
      userId: 'u1',
      name: 'Squat',
      muscleGroup: 'legs',
    );

    expect(exercise.toMap(), {
      'name': 'Squat',
      'muscle_group': 'legs',
      'equipment': '',
      'instructions': '',
    });
  });

  test('there are six muscle groups, shown with a capital letter', () {
    expect(muscleGroups, hasLength(6));
    expect(muscleGroupLabel('chest'), 'Chest');
    expect(muscleGroupLabel(''), '');
  });
}
