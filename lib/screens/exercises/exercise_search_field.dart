import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// The white search field over the edge of the orange header.
/// The exercise list and the picker both use it.
class ExerciseSearchField extends StatelessWidget {
  const ExerciseSearchField({super.key, required this.onChanged});

  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TextField(
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: 'Search exercises',
        hintStyle: textTheme.bodyLarge?.copyWith(color: AppColors.muted),
        prefixIcon: const Icon(Icons.search_rounded, color: AppColors.muted),
        filled: true,
        fillColor: AppColors.surface,
        constraints: const BoxConstraints(minHeight: 56),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
