import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// The white card with height, weight and level side by side.
class ProfileStats extends StatelessWidget {
  const ProfileStats({
    super.key,
    required this.height,
    required this.weight,
    required this.level,
  });

  // Null when the user has not filled it in yet.
  final String? height;
  final String? weight;
  final String? level;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
        child: Row(
          children: [
            _buildStat(textTheme, height, 'Height'),
            _buildStat(textTheme, weight, 'Weight'),
            _buildStat(textTheme, level, 'Level'),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(TextTheme textTheme, String? value, String label) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          children: [
            // FittedBox makes long words smaller, such as Intermediate
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value ?? 'Not set', style: textTheme.titleLarge),
            ),
            const SizedBox(height: 4),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                label,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
