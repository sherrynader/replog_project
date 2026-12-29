import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/goal_progress.dart';
import 'progress_ring.dart';
import 'top_header.dart';

/// The teal block on the Activity tab: today's water in a ring, two buttons
/// to add more and one to undo.
class WaterHeader extends StatelessWidget {
  const WaterHeader({
    super.key,
    required this.amountMl,
    required this.targetMl,
    required this.isBusy,
    required this.error,
    required this.onAdd,
    required this.onUndo,
    required this.onRetry,
  });

  final int amountMl;

  /// The daily water goal, or null when the user has none.
  final int? targetMl;

  /// Turns the buttons off while water is loading or being saved.
  final bool isBusy;
  final String? error;
  final void Function(int amountMl) onAdd;

  /// Null when there is nothing to undo.
  final VoidCallback? onUndo;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final message = error;

    return TopHeader(
      color: AppColors.teal,
      laneColor: AppColors.tealLane,
      // An error message needs one more line
      height: 348 + 44 * textScale + (message == null ? 0 : 48),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Today',
            style: textTheme.displaySmall?.copyWith(color: AppColors.surface),
          ),
          Expanded(child: Center(child: _buildRing(textTheme))),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(child: _buildAddButton(context, 250)),
              const SizedBox(width: 8),
              Expanded(child: _buildAddButton(context, 500)),
              const SizedBox(width: 8),
              _buildUndoButton(),
            ],
          ),
          if (message != null) _buildError(textTheme, message),
        ],
      ),
    );
  }

  Widget _buildRing(TextTheme textTheme) {
    final target = targetMl;
    final small = textTheme.bodyMedium?.copyWith(color: AppColors.surface);

    return ProgressRing(
      value: amountMl.toDouble(),
      target: (target ?? 0).toDouble(),
      color: AppColors.surface,
      trackColor: AppColors.ink.withValues(alpha: 0.3),
      size: 176,
      strokeWidth: 16,
      // The text shrinks when it is too wide for the ring
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: FittedBox(
          child: Column(
            children: [
              const Icon(Icons.water_drop_rounded, color: AppColors.surface),
              Text(
                formatNumber(amountMl),
                style: textTheme.displaySmall?.copyWith(
                  color: AppColors.surface,
                ),
              ),
              Text(
                target == null
                    ? 'ml of water'
                    : 'of ${formatNumber(target)} ml',
                style: small,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddButton(BuildContext context, int ml) {
    return FilledButton(
      onPressed: isBusy ? null : () => onAdd(ml),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        // Stays readable while the last tap is being saved
        disabledBackgroundColor: AppColors.tealTint,
        disabledForegroundColor: AppColors.ink,
        minimumSize: const Size.fromHeight(52),
        maximumSize: const Size.fromHeight(52),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          '+$ml ml',
          semanticsLabel: 'Add $ml ml of water',
          style: Theme.of(context).textTheme.labelLarge
              ?.copyWith(color: AppColors.ink),
        ),
      ),
    );
  }

  Widget _buildUndoButton() {
    return IconButton(
      onPressed: isBusy ? null : onUndo,
      tooltip: 'Undo the last drink',
      icon: const Icon(Icons.undo_rounded),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.ink.withValues(alpha: 0.3),
        disabledBackgroundColor: AppColors.ink.withValues(alpha: 0.15),
        foregroundColor: AppColors.surface,
        disabledForegroundColor: AppColors.surface.withValues(alpha: 0.5),
        fixedSize: const Size(52, 52),
      ),
    );
  }

  Widget _buildError(TextTheme textTheme, String message) {
    return SizedBox(
      height: 48,
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                message,
                style: textTheme.bodyMedium?.copyWith(color: AppColors.surface),
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(foregroundColor: AppColors.surface),
            child: const Text('Reload'),
          ),
        ],
      ),
    );
  }
}
