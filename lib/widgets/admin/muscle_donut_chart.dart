import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../../models/admin_stats.dart';
import '../../models/exercise.dart';

/// A ring with one part for each muscle group, and a list with the numbers.
class MuscleDonutChart extends StatelessWidget {
  const MuscleDonutChart({super.key, required this.muscles});

  final List<NameCount> muscles;

  // Every muscle always keeps its own colour. These were checked for
  // colour-blind users, and the list shows each number as text too.
  static const _colors = {
    'chest': AppColors.blue,
    'back': AppColors.orange,
    'legs': AppColors.chartTeal,
    'shoulders': AppColors.chartGold,
    'arms': AppColors.chartPurple,
    'core': AppColors.chartPink,
  };

  int _countOf(String muscle) {
    for (final item in muscles) {
      if (item.name == muscle) return item.count;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    // Side by side, or under each other when the text is large
    return Wrap(
      alignment: WrapAlignment.spaceEvenly,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 20,
      runSpacing: 16,
      children: [_buildRing(context), _buildList(context)],
    );
  }

  /// Full circles on top of each other, the longest at the back. Each one
  /// covers the start of the one behind it, so only its own part is seen.
  Widget _buildRing(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final total = muscles.fold(0, (sum, item) => sum + item.count);

    final List<Widget> arcs = [];
    var done = 0;
    for (final muscle in muscleGroups) {
      final count = _countOf(muscle);
      if (count == 0) continue;
      done += count;

      arcs.insertAll(0, [
        // A little longer and white: the space before the next part
        if (done < total)
          _buildArc(
            done / total + 0.008,
            Theme.of(context).colorScheme.surface,
          ),
        _buildArc(done / total, _colors[muscle]!),
      ]);
    }

    return SizedBox.square(
      dimension: 140,
      child: Stack(
        alignment: Alignment.center,
        children: [
          ...arcs,
          if (muscles.length > 1)
            _buildArc(0.008, Theme.of(context).colorScheme.surface),
          // Shrinks large text, so it stays inside the ring
          SizedBox.square(
            dimension: 72,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: [
                  Text('$total', style: textTheme.titleLarge),
                  Text('exercises', style: textTheme.bodyMedium),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildArc(double value, Color color) {
    return Positioned.fill(
      child: ExcludeSemantics(
        child: CircularProgressIndicator(
          value: value,
          color: color,
          strokeWidth: 20,
          strokeCap: StrokeCap.butt,
          strokeAlign: CircularProgressIndicator.strokeAlignInside,
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (final muscle in muscleGroups)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              CircleAvatar(radius: 6, backgroundColor: _colors[muscle]),
              Flexible(
                child: Text(
                  '${muscleGroupLabel(muscle)}: ${_countOf(muscle)}',
                  style: style,
                ),
              ),
            ],
          ),
      ],
    );
  }
}
