import 'package:flutter/material.dart';

import '../../models/exercise.dart';
import 'filter_pill.dart';

/// One row of pills that scrolls sideways: All, Favourites and the muscles.
/// Favourites can be on together with a muscle. All turns both off.
class MuscleFilterRow extends StatelessWidget {
  const MuscleFilterRow({
    super.key,
    required this.muscle,
    required this.favoritesOnly,
    required this.onChanged,
  });

  /// The chosen muscle group, or null for every group.
  final String? muscle;
  final bool favoritesOnly;

  /// Gives the screen the new muscle and the new favourites choice.
  final void Function(String? muscle, bool favoritesOnly) onChanged;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        spacing: 8,
        children: [
          FilterPill(
            label: 'All',
            isSelected: muscle == null && !favoritesOnly,
            onTap: () => onChanged(null, false),
          ),
          FilterPill(
            label: 'Favourites',
            isSelected: favoritesOnly,
            onTap: () => onChanged(muscle, !favoritesOnly),
          ),
          for (final group in muscleGroups)
            FilterPill(
              label: muscleGroupLabel(group),
              isSelected: group == muscle,
              // Tapping the chosen muscle again turns it off.
              onTap: () =>
                  onChanged(group == muscle ? null : group, favoritesOnly),
            ),
        ],
      ),
    );
  }
}
