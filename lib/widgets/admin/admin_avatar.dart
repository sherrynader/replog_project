import 'package:flutter/material.dart';

import '../../core/app_colors.dart';

/// A small round photo, or the first letter of the name on orange.
class AdminAvatar extends StatelessWidget {
  const AdminAvatar({
    super.key,
    required this.name,
    required this.url,
    this.size = 56,
  });

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final letter = Center(
      child: Text(
        name.isEmpty ? '?' : name[0].toUpperCase(),
        style: Theme.of(context).textTheme.titleLarge
            ?.copyWith(color: AppColors.ink),
        textScaler: TextScaler.noScaling, // the circle does not grow
      ),
    );

    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(
          color: AppColors.orange,
          child: url == null
              ? letter
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  cacheWidth: 200, // uses less memory than the full photo
                  errorBuilder: (context, error, stackTrace) => letter,
                ),
        ),
      ),
    );
  }
}
