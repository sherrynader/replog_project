import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import 'header_back_button.dart';
import 'top_header.dart';

/// The navy block on the workout form. The title is typed straight into it.
/// Tapping the date or the minutes opens a picker.
class WorkoutFormHeader extends StatelessWidget {
  const WorkoutFormHeader({
    super.key,
    required this.heading,
    required this.height,
    required this.titleController,
    required this.durationMin,
    required this.date,
    required this.isPlanned,
    required this.error,
    required this.onDateTap,
    required this.onDurationTap,
    required this.onBack,
    required this.onChanged,
  });

  final String heading;
  final double height;
  final TextEditingController titleController;
  final int durationMin;
  final DateTime date;

  /// A workout for later has no date and minutes yet.
  final bool isPlanned;
  final String? error;
  final VoidCallback onDateTap;
  final VoidCallback onDurationTap;
  final VoidCallback? onBack;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return TopHeader(
      color: AppColors.ink,
      laneColor: AppColors.inkLane,
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              HeaderBackButton(onPressed: onBack),
              const SizedBox(width: 12),
              Text(
                heading,
                style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildTitleField(textTheme.displaySmall),
          const SizedBox(height: 8),
          if (isPlanned)
            Text(
              'The timer runs when you start it.',
              style: textTheme.bodyMedium?.copyWith(color: AppColors.blueTint),
            )
          else
            // Made smaller if the two boxes are too wide for a small phone
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                children: [
                  _buildDate(textTheme),
                  const SizedBox(width: 8),
                  _buildDuration(textTheme),
                ],
              ),
            ),
          if (error != null)
            Text(
              error!,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.orange),
            ),
        ],
      ),
    );
  }

  Widget _buildDate(TextTheme textTheme) {
    return _buildPill(
      textTheme,
      icon: Icons.calendar_today_rounded,
      text: formatDate(date),
      onTap: onDateTap,
    );
  }

  Widget _buildDuration(TextTheme textTheme) {
    return _buildPill(
      textTheme,
      icon: Icons.timer_rounded,
      text: '$durationMin min',
      onTap: onDurationTap,
    );
  }

  /// A lighter box, so the user sees that the date and minutes can be changed.
  Widget _buildPill(
    TextTheme textTheme, {
    required IconData icon,
    required String text,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppColors.inkLane,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Semantics(
        button: true, // screen readers say that it can be tapped
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(icon, size: 18, color: AppColors.surface),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: textTheme.bodyMedium?.copyWith(
                    color: AppColors.surface,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.unfold_more_rounded,
                  size: 18,
                  color: AppColors.orange,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// A white text field without a border, so it looks like normal text.
  Widget _buildTitleField(TextStyle? style) {
    return TextFormField(
      controller: titleController,
      onChanged: (value) => onChanged(),
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [LengthLimitingTextInputFormatter(60)],
      style: style?.copyWith(color: AppColors.surface),
      cursorColor: AppColors.orange,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        hintText: 'Workout title',
        hintStyle: style?.copyWith(
          color: AppColors.blueTint.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
