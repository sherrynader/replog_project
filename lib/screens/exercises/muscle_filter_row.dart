import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/exercise.dart';

/// One row of pills that scrolls sideways: All, then the six muscle groups.
class MuscleFilterRow extends StatelessWidget {
  const MuscleFilterRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  /// The chosen muscle group, or null for All.
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [
          _buildPill(context, 'All', null),
          for (final muscle in muscleGroups)
            _buildPill(context, muscleGroupLabel(muscle), muscle),
        ],
      ),
    );
  }

  Widget _buildPill(BuildContext context, String label, String? muscle) {
    final isSelected = muscle == selected;

    // Tells screen readers that this is a button, and which one is chosen.
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        // The chosen pill is ink with white text, the others are white.
        color: isSelected ? AppColors.ink : AppColors.surface,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onSelected(muscle),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Center(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: isSelected ? AppColors.surface : AppColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
