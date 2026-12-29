import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_colors.dart';
import '../notifiers/weather_notifier.dart';
import 'app_card.dart';

/// The weather line on Home, such as "22°C, good for a walk".
/// It takes no space at all until the weather has been loaded.
class WeatherTipCard extends ConsumerWidget {
  const WeatherTipCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tip = ref.watch(weatherTipProvider);
    if (tip == null) return const SizedBox.shrink();

    final textTheme = Theme.of(context).textTheme;

    return Padding(
      // The space to the card above it
      padding: const EdgeInsets.only(top: 12),
      child: AppCard(
        child: Row(
          children: [
            const Icon(Icons.wb_sunny_rounded, color: AppColors.orange),
            const SizedBox(width: 12),
            Expanded(child: Text(tip.text, style: textTheme.bodyLarge)),
            const SizedBox(width: 12),
            // Open-Meteo is free, and asks to be named
            Text(
              'Open-Meteo',
              style: textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
