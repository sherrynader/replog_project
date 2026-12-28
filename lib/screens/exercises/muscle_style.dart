import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// The tile colour of a muscle group.
Color muscleColor(String muscleGroup) {
  return switch (muscleGroup) {
    'chest' => AppColors.blueTint,
    'back' => AppColors.tealTint,
    'legs' => AppColors.orangeTint,
    'core' => AppColors.purpleTint,
    _ => AppColors.yellowTint, // shoulders and arms
  };
}

/// The icon of a muscle group.
IconData muscleIcon(String muscleGroup) {
  return switch (muscleGroup) {
    'chest' => Icons.fitness_center_rounded,
    'back' => Icons.rowing_rounded,
    'legs' => Icons.accessibility_new_rounded,
    'core' => Icons.self_improvement_rounded,
    'shoulders' => Icons.sports_martial_arts_rounded,
    _ => Icons.sports_gymnastics_rounded, // arms
  };
}
