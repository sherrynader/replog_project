import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// A small coloured label, such as Active or Archived.
class AdminTag extends StatelessWidget {
  const AdminTag({super.key, required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodyMedium
            ?.copyWith(color: AppColors.textOn(color)),
      ),
    );
  }
}
