import 'package:flutter_test/flutter_test.dart';
import 'package:replog/core/equipment_rules.dart';
import 'package:replog/core/suggestion_rules.dart';

void main() {
  test('an exercise fits only with its equipment', () {
    expect(fitsEquipment('Dumbbells', {'dumbbell'}), true);
    expect(fitsEquipment('Dumbbell', {'dumbbell'}), true);
    expect(fitsEquipment('Barbell', {'dumbbell'}), false);
    expect(fitsEquipment('Cable machine', {'machine'}), false);
    expect(fitsEquipment('Cable machine', {'cable'}), true);
    expect(fitsEquipment('Leg press machine', {'machine'}), true);
    expect(fitsEquipment('Pull-up bar', {}), false);
  });

  test('bodyweight and unknown equipment always fit', () {
    expect(fitsEquipment('Bodyweight', {}), true);
    expect(fitsEquipment('', {}), true);
    expect(fitsEquipment('Kettlebell', {}), true);
  });

  test('writes the equipment for the user', () {
    expect(equipmentText({}), 'none');
    expect(equipmentText({'bench', 'dumbbell'}), 'Dumbbells, Bench');
    expect(equipmentText(equipmentNames.keys.toSet()), 'all');
  });

  test('a muscle without a fitting exercise is not suggested', () {
    ExerciseChoice choice(String muscle) =>
        (id: muscle, name: muscle, muscleGroup: muscle);
    final library = [choice('legs'), choice('core')];

    expect(leastTrainedMuscle([], library: library), 'legs');
    expect(leastTrainedMuscle([], library: library, except: 'legs'), 'core');
    // With nothing at all, it still gives an answer
    expect(leastTrainedMuscle([]), 'chest');
  });
}
