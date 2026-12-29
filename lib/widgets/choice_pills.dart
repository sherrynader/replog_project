import 'package:flutter/material.dart';

/// A title with a few pills under it. One pill can be chosen.
class ChoicePills extends StatelessWidget {
  const ChoicePills({
    super.key,
    required this.title,
    required this.choices,
    required this.selected,
    required this.onSelect,
  });

  final String title;

  /// The value for the database, then the text for the user.
  final Map<String, String> choices;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: textTheme.titleLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final choice in choices.entries)
              ChoiceChip(
                label: Text(choice.value),
                selected: choice.key == selected,
                onSelected: (isOn) => onSelect(choice.key),
                showCheckmark: false,
                shape: const StadiumBorder(),
                side: BorderSide.none,
                backgroundColor: Theme.of(context).colorScheme.surface,
                selectedColor: Theme.of(context).colorScheme.onSurface,
                labelStyle: textTheme.bodyLarge?.copyWith(
                  color: choice.key == selected
                      ? Theme.of(context).colorScheme.surface
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
