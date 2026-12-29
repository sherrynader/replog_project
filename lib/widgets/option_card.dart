import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_card.dart';

/// One answer the user can tap: an icon, a title and a short explanation.
/// The chosen one is orange.
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.detail,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String detail;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    // Orange keeps its colour in dark mode, so its text stays ink
    final titleColor = isSelected ? AppColors.ink : colors.onSurface;
    final detailColor = isSelected ? AppColors.ink : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: isSelected,
      child: AppCard(
        color: isSelected ? AppColors.orange : null,
        onTap: onTap,
        child: Row(
          children: [
            Icon(icon, color: titleColor, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleLarge?.copyWith(color: titleColor),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: textTheme.bodyMedium?.copyWith(color: detailColor),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
