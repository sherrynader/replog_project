import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_card.dart';

/// One answer the user can tap: an icon, a title and a short explanation.
/// The chosen one gets an orange edge and icon.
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

    return Semantics(
      button: true,
      selected: isSelected,
      child: AppCard(
        borderColor: isSelected ? AppColors.orange : null,
        onTap: onTap,
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.orange : colors.onSurface,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    detail,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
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
