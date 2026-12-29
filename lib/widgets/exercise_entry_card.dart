import 'package:flutter/material.dart';

import '../screens/workouts/exercise_entry.dart';
import 'app_card.dart';
import 'exercise_card_title.dart';
import 'exercise_demo.dart';
import 'number_input.dart';
import 'number_wheel_picker.dart';

/// One exercise in the workout form: its name, a remove button, a
/// demonstration and three numbers.
class ExerciseEntryCard extends StatefulWidget {
  const ExerciseEntryCard({
    super.key,
    required this.entry,
    required this.onRemove,
  });

  final ExerciseEntry entry;
  final VoidCallback? onRemove;

  @override
  State<ExerciseEntryCard> createState() => _ExerciseEntryCardState();
}

class _ExerciseEntryCardState extends State<ExerciseEntryCard> {
  @override
  Widget build(BuildContext context) {
    final entry = widget.entry;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: ExerciseCardTitle(
                  exerciseId: entry.exerciseId,
                  name: entry.exerciseName,
                  muscleGroup: entry.muscleGroup,
                ),
              ),
              IconButton(
                onPressed: widget.onRemove,
                tooltip: 'Remove ${entry.exerciseName}',
                icon: Icon(
                  Icons.close_rounded,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          ExerciseDemo(exerciseId: entry.exerciseId, startsOpen: entry.isNew),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: NumberInput(
                  title: 'Sets',
                  label: 'sets',
                  range: setsRange,
                  value: entry.sets.toDouble(),
                  onChanged: (number) {
                    setState(() => entry.sets = number.toInt());
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NumberInput(
                  title: 'Reps',
                  label: 'reps',
                  range: repsRange,
                  value: entry.reps.toDouble(),
                  onChanged: (number) {
                    setState(() => entry.reps = number.toInt());
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: NumberInput(
                  title: 'Weight',
                  label: 'kg',
                  range: weightRange,
                  value: entry.weightKg,
                  onChanged: (number) {
                    setState(() => entry.weightKg = number);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
