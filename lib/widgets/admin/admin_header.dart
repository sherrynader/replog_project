import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../top_header.dart';

/// The navy block at the top of an admin tab: a title, a line under it, and
/// room for a button and a search field.
class AdminHeader extends StatelessWidget {
  const AdminHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.child,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TopHeader(
      color: AppColors.ink,
      laneColor: AppColors.inkLane,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      title,
                      style: textTheme.displaySmall?.copyWith(
                        color: AppColors.surface,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: textTheme.bodyLarge?.copyWith(
                        color: AppColors.blueTint,
                      ),
                    ),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
          ?child,
        ],
      ),
    );
  }
}
