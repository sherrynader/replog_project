import 'package:flutter/material.dart';

import 'card_link.dart';

/// The title of one part of a page, with a link to see more of it.
class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.linkLabel,
    this.onTap,
  });

  final String title;

  /// Leave out both [linkLabel] and [onTap] when there is nothing to open.
  final String? linkLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final link = linkLabel;
    final onLinkTap = onTap;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          if (link != null && onLinkTap != null)
            // Both parts are Flexible, so very large text still fits
            Flexible(
              child: CardLink(label: link, onTap: onLinkTap),
            ),
        ],
      ),
    );
  }
}
