import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/workout_exercise.dart';
import 'app_button.dart';

/// Which numbers a wheel offers, and the one a new workout starts with.
class NumberRange {
  const NumberRange({
    required this.min,
    required this.max,
    required this.step,
    required this.initial,
  });

  final double min;
  final double max;
  final double step;
  final double initial;

  int get count => ((max - min) / step).round() + 1;

  double numberAt(int index) => min + index * step;

  /// The place of [number] on the wheel. A number that is not on the wheel,
  /// for example in an old workout, gives the closest place.
  int indexOf(double number) {
    final index = ((number - min) / step).round();
    return index.clamp(0, count - 1);
  }
}

// Change the numbers of the workout form here
const durationRange = NumberRange(min: 1, max: 300, step: 1, initial: 30);
const setsRange = NumberRange(min: 1, max: 30, step: 1, initial: 3);
const repsRange = NumberRange(min: 1, max: 100, step: 1, initial: 12);
const weightRange = NumberRange(min: 0, max: 300, step: 0.5, initial: 0);

/// Opens the wheel at the bottom of the screen.
/// Returns the chosen number, or null when the user cancels.
Future<double?> showNumberWheel(
  BuildContext context, {
  required String title,
  required String unit,
  required NumberRange range,
  required double value,
}) {
  // Closes the keyboard, so it does not come back after the wheel
  FocusManager.instance.primaryFocus?.unfocus();

  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true, // lets the sheet be as tall as it needs
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
    ),
    builder: (context) =>
        NumberWheelPicker(title: title, unit: unit, range: range, value: value),
  );
}

/// The content of the bottom sheet: a title, the wheel, Cancel and Done.
class NumberWheelPicker extends StatefulWidget {
  const NumberWheelPicker({
    super.key,
    required this.title,
    required this.unit,
    required this.range,
    required this.value,
  });

  final String title;
  final String unit;
  final NumberRange range;
  final double value;

  @override
  State<NumberWheelPicker> createState() => _NumberWheelPickerState();
}

class _NumberWheelPickerState extends State<NumberWheelPicker> {
  late final FixedExtentScrollController _controller;

  // Starts as the saved number, even when it is not on the wheel (32.25 kg),
  // so Done changes it only after the user has scrolled
  late double _selected = widget.value;

  @override
  void initState() {
    super.initState();
    _controller = FixedExtentScrollController(
      initialItem: widget.range.indexOf(widget.value),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final range = widget.range;
    final isOnWheel = range.numberAt(range.indexOf(_selected)) == _selected;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(widget.title, style: textTheme.titleLarge),
            if (!isOnWheel)
              Text(
                'Now ${formatNumber(_selected)} ${widget.unit}. '
                'Scroll to change it.',
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            const SizedBox(height: 16),
            _buildWheel(textTheme),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.onSurface,
                      textStyle: textTheme.labelLarge,
                      minimumSize: const Size.fromHeight(56),
                      side: const BorderSide(color: AppColors.blueTint),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    label: 'Done',
                    onPressed: () => Navigator.pop(context, _selected),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWheel(TextTheme textTheme) {
    return Container(
      height: 220,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The highlight and the unit stay still behind the moving numbers
          Container(
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            alignment: Alignment.centerRight,
            decoration: BoxDecoration(
              // See-through, so it fits the light and the dark theme
              color: AppColors.orange.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.orange, width: 2),
            ),
            child: Text(widget.unit, style: textTheme.bodyLarge),
          ),
          // It fades the other numbers and stops exactly on one by itself
          CupertinoPicker.builder(
            scrollController: _controller,
            itemExtent: 56,
            selectionOverlay: null,
            childCount: widget.range.count,
            onSelectedItemChanged: (index) {
              setState(() => _selected = widget.range.numberAt(index));
            },
            itemBuilder: (context, index) => Center(
              child: Text(
                formatNumber(widget.range.numberAt(index)),
                style: textTheme.displaySmall,
                textScaler: TextScaler.noScaling, // must fit in one row
              ),
            ),
          ),
        ],
      ),
    );
  }
}
