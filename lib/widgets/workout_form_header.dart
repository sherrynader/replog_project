import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import 'header_back_button.dart';
import 'top_header.dart';

/// The navy block on the workout form. The title and the minutes are typed
/// straight into it, and tapping the date opens the date picker.
class WorkoutFormHeader extends StatelessWidget {
  const WorkoutFormHeader({
    super.key,
    required this.heading,
    required this.height,
    required this.titleController,
    required this.durationController,
    required this.date,
    required this.error,
    required this.onDateTap,
    required this.onBack,
    required this.onChanged,
  });

  final String heading;
  final double height;
  final TextEditingController titleController;
  final TextEditingController durationController;
  final DateTime date;
  final String? error;
  final VoidCallback onDateTap;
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
          _buildField(
            controller: titleController,
            hint: 'Workout title',
            style: textTheme.displaySmall,
            formatter: LengthLimitingTextInputFormatter(60),
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              _buildDate(textTheme),
              const SizedBox(width: 16),
              _buildDuration(textTheme),
            ],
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
    return InkWell(
      onTap: onDateTap,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 18,
              color: AppColors.surface,
            ),
            const SizedBox(width: 8),
            Text(
              formatDate(date),
              style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
            ),
          ],
        ),
      ),
    );
  }

  /// The icon and "min" are inside the field, so tapping them works too.
  /// Without this, the empty field is too small to tap.
  Widget _buildDuration(TextTheme textTheme) {
    return IntrinsicWidth(
      child: _buildField(
        controller: durationController,
        hint: '0',
        style: textTheme.bodyMedium,
        isNumber: true,
        formatter: LengthLimitingTextInputFormatter(3),
        before: const Padding(
          padding: EdgeInsets.only(right: 8),
          child: Icon(Icons.timer_rounded, size: 18, color: AppColors.surface),
        ),
        after: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'min',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
          ),
        ),
      ),
    );
  }

  /// A white text field without a border, so it looks like normal text.
  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required TextStyle? style,
    required TextInputFormatter formatter,
    bool isNumber = false,
    Widget? before,
    Widget? after,
  }) {
    return TextFormField(
      controller: controller,
      onChanged: (value) => onChanged(),
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      textCapitalization: TextCapitalization.sentences,
      inputFormatters: [
        if (isNumber) FilteringTextInputFormatter.digitsOnly,
        formatter,
      ],
      style: style?.copyWith(color: AppColors.surface),
      textAlignVertical: TextAlignVertical.center,
      cursorColor: AppColors.orange,
      decoration: InputDecoration(
        isDense: true,
        filled: false,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        prefixIcon: before,
        suffixIcon: after,
        prefixIconConstraints: const BoxConstraints(minHeight: 40),
        suffixIconConstraints: const BoxConstraints(),
        hintText: hint,
        hintStyle: style?.copyWith(
          color: AppColors.blueTint.withValues(alpha: 0.5),
        ),
      ),
    );
  }
}
