import 'package:flutter/material.dart';

/// A titled list of labels and values. The charts replace some of these later.
class StatList extends StatelessWidget {
  const StatList({
    super.key,
    required this.title,
    required this.rows,
    this.emptyText = 'Nothing yet.',
    this.onRowTap,
  });

  final String title;
  final List<({String label, String value})> rows;
  final String emptyText;

  /// When given, rows can be tapped. It receives the row's position.
  final void Function(int index)? onRowTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: textTheme.titleLarge),
            const SizedBox(height: 8),
            if (rows.isEmpty) Text(emptyText),
            for (final (index, row) in rows.indexed)
              InkWell(
                onTap: onRowTap == null ? null : () => onRowTap!(index),
                child: Padding(
                  // Taller when tappable, so it is easy to hit
                  padding: EdgeInsets.symmetric(
                    vertical: onRowTap == null ? 4 : 12,
                  ),
                  child: Row(
                    children: [
                      Expanded(child: Text(row.label)),
                      Text(row.value),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
