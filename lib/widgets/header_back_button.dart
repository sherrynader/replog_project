import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// The round back button on the navy header.
class HeaderBackButton extends StatelessWidget {
  const HeaderBackButton({super.key, required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: 'Back',
      icon: const Icon(Icons.arrow_back_rounded),
      color: AppColors.surface,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.inkLane,
        fixedSize: const Size(48, 48),
      ),
    );
  }
}
