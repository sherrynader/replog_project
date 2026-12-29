import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import 'app_card.dart';

/// One line of a StatList.
class StatRow {
  const StatRow(this.label, this.value, {this.detail, this.isNew = false});

  final String label;
  final String value;

  /// A smaller line under the label, such as a date.
  final String? detail;

  /// Adds a "New" tag.
  final bool isNew;
}

/// A titled list of labels and values. A long one shows its first rows and a
/// button for the rest.
class StatList extends StatefulWidget {
  const StatList({
    super.key,
    required this.title,
    required this.rows,
    this.emptyText = 'Nothing yet.',
    this.onRowTap,
    this.limit = 3,
    this.onSeeAll,
  });

  final String title;
  final List<StatRow> rows;
  final String emptyText;

  /// When given, rows can be tapped. It receives the row's position.
  final void Function(int index)? onRowTap;

  /// How many rows show before "See all".
  final int limit;

  /// Opens the full list somewhere else. Without it, "See all" shows the rest
  /// right here.
  final VoidCallback? onSeeAll;

  @override
  State<StatList> createState() => _StatListState();
}

class _StatListState extends State<StatList> {
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final rows = widget.rows;
    final shown = _showAll ? rows : rows.take(widget.limit);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: textTheme.titleLarge),
          const SizedBox(height: 8),
          if (rows.isEmpty) Text(widget.emptyText),
          for (final (index, row) in shown.indexed)
            _buildRow(textTheme, index, row),
          if (rows.length > widget.limit)
            TextButton(
              onPressed:
                  widget.onSeeAll ?? () => setState(() => _showAll = !_showAll),
              child: Text(_showAll ? 'Show less' : 'See all ${rows.length}'),
            ),
        ],
      ),
    );
  }

  Widget _buildRow(TextTheme textTheme, int index, StatRow row) {
    final muted = textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return InkWell(
      onTap: widget.onRowTap == null ? null : () => widget.onRowTap!(index),
      child: Container(
        // A tappable row is at least 48 high, so it is easy to hit
        constraints: BoxConstraints(
          minHeight: widget.onRowTap == null ? 0 : 48,
        ),
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(row.label),
                  if (row.detail != null) Text(row.detail!, style: muted),
                ],
              ),
            ),
            // The tag sits before the value
            if (row.isNew)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: AppColors.orangeTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'New',
                  style: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
                ),
              ),
            Text(row.value),
          ],
        ),
      ),
    );
  }
}
