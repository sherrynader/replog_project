import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../widgets/header_back_button.dart';
import '../../widgets/top_header.dart';
import 'exercise_search_field.dart';

/// The orange top of the picker, with the search field over its edge.
class ExercisePickerHeader extends StatelessWidget {
  const ExercisePickerHeader({
    super.key,
    required this.onSearchChanged,
    required this.onBack,
  });

  final ValueChanged<String> onSearchChanged;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    // Makes the header taller when the user chose a larger font size.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final headerHeight = 160 + 48 * textScale;

    return Stack(
      children: [
        // Back layer: the orange block with the back button and title.
        TopHeader(
          color: AppColors.orange,
          laneColor: AppColors.orangeLane,
          height: headerHeight,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              HeaderBackButton(onPressed: onBack),
              // Shrinks the title when it is too wide for one line.
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Choose an exercise',
                  style: Theme.of(context).textTheme.displaySmall
                      ?.copyWith(color: AppColors.ink),
                ),
              ),
            ],
          ),
        ),
        // Front layer: the search field. It starts 30 above the orange edge.
        Padding(
          padding: EdgeInsets.fromLTRB(20, headerHeight - 30, 20, 0),
          child: ExerciseSearchField(onChanged: onSearchChanged),
        ),
      ],
    );
  }
}
