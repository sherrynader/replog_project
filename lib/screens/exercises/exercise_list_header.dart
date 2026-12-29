import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/top_header.dart';
import 'exercise_search_field.dart';

/// The orange top of the Exercises tab, with the search field over its edge.
class ExerciseListHeader extends StatelessWidget {
  const ExerciseListHeader({
    super.key,
    required this.count,
    required this.onSearchChanged,
    required this.onAdd,
  });

  final int count;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    // Makes the header taller when the user chose a larger font size.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = 196 * textScale;

    return Stack(
      children: [
        // Back layer: the orange block with the title and add button.
        TopHeader(
          color: AppColors.orange,
          laneColor: AppColors.orangeLane,
          height: headerHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Shrinks the title when it is too wide for one line.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'Exercises',
                        style: textTheme.displaySmall?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
                    ),
                    Text(
                      count == 1 ? '1 exercise' : '$count exercises',
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onAdd,
                tooltip: 'Add exercise',
                icon: const Icon(Icons.add_rounded),
                color: AppColors.surface,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.ink,
                  fixedSize: const Size(52, 52),
                ),
              ),
            ],
          ),
        ),
        // Front layer: the search field. It starts 30 above the orange edge.
        // Padding, not Positioned, so the Stack grows to fit the field.
        Padding(
          padding: EdgeInsets.fromLTRB(20, headerHeight - 30, 20, 0),
          child: ExerciseSearchField(onChanged: onSearchChanged),
        ),
      ],
    );
  }
}
