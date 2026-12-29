import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../notifiers/favorites_notifier.dart';
import '../../widgets/app_message.dart';

/// The heart that adds an exercise to the favourites or removes it.
class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.exerciseId});

  final String exerciseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoriteIdsProvider).contains(exerciseId);

    return IconButton(
      onPressed: () => _toggle(context, ref),
      tooltip: isFavorite ? 'Remove from favourites' : 'Add to favourites',
      style: IconButton.styleFrom(backgroundColor: AppColors.surface),
      // When the icon changes, the new heart grows into place.
      icon: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) =>
            ScaleTransition(scale: animation, child: child),
        child: Icon(
          isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
          // AnimatedSwitcher needs a different key to see that it changed.
          key: ValueKey(isFavorite),
          color: isFavorite ? AppColors.orange : AppColors.ink,
        ),
      ),
    );
  }

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    final isSaved = await ref
        .read(favoriteIdsProvider.notifier)
        .toggle(exerciseId);

    if (isSaved || !context.mounted) return;
    showAppMessage(
      context,
      'Could not save the favourite. Try again.',
      isError: true,
    );
  }
}
