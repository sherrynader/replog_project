import 'package:flutter/material.dart';

import '../core/app_colors.dart';

/// The logo and the name of the app. It is made for the blue blocks.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // The name beside it already says what this is
        Image.asset('assets/logo.png', height: 32, excludeFromSemantics: true),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            'MoveMate',
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: AppColors.surface),
          ),
        ),
      ],
    );
  }
}
