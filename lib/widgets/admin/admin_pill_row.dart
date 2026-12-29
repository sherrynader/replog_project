import 'package:flutter/material.dart';

import '../../screens/exercises/filter_pill.dart';

/// One row of pills that scrolls sideways. One of them is always chosen.
/// [choices] maps each value to its text on screen.
class AdminPillRow<T> extends StatelessWidget {
  const AdminPillRow({
    super.key,
    required this.choices,
    required this.selected,
    required this.onSelect,
    this.sidePadding = 20,
  });

  final Map<T, String> choices;
  final T selected;
  final ValueChanged<T> onSelect;
  final double sidePadding;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: sidePadding),
      child: Row(
        spacing: 8,
        children: [
          for (final choice in choices.entries)
            FilterPill(
              label: choice.value,
              isSelected: choice.key == selected,
              onTap: () => onSelect(choice.key),
            ),
        ],
      ),
    );
  }
}
