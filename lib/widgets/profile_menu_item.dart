import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// One row of the menu on Profile: an icon tile, a name and an arrow.
class ProfileMenuItem extends StatelessWidget {
  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.isWarning = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Red, for a row such as Log out.
  final bool isWarning;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = isWarning ? colors.error : colors.onSurface;
    final style = Theme.of(context).textTheme.bodyLarge;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: isWarning
                    ? AppColors.orangeTint
                    : Theme.of(context).scaffoldBackgroundColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: isWarning ? AppColors.error : color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(label, style: style?.copyWith(color: color)),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
      ),
    );
  }
}
