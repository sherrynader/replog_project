import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../notifiers/welcome_notifier.dart';
import '../../widgets/track_circles.dart';

/// The first thing a new user sees. It is shown once.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.blue,
        body: Stack(
          children: [
            // Nine circles around the runner, partly off the screen
            Positioned(
              top: 250 - 812 / 2,
              right: 60 - 812 / 2,
              child: TrackCircles(
                color: AppColors.blueLane,
                lineWidth: 20,
                sizes: [for (var i = 0; i < 9; i++) 108.0 + 88 * i],
              ),
            ),
            const Positioned(
              top: 250 - 56,
              right: 60 - 56,
              child: Icon(
                Icons.directions_run_rounded,
                size: 112,
                color: AppColors.surface,
              ),
            ),
            // The text goes last, so it sits on top
            SafeArea(
              minimum: const EdgeInsets.fromLTRB(28, 64, 28, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'MoveMate',
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      // Scrolls on a small phone or with large text
                      child: SingleChildScrollView(
                        child: _buildBottom(context, ref, textTheme),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottom(
    BuildContext context,
    WidgetRef ref,
    TextTheme textTheme,
  ) {
    // After either button, the next visit starts at Login
    final welcome = ref.read(welcomeSeenProvider.notifier);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // FittedBox makes the big headline fit any phone
        Align(
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: 0.85,
            child: FittedBox(
              child: Text(
                'Every move\ncounts',
                style: textTheme.displayLarge?.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Track workouts, walks, water and goals in one place.',
          style: textTheme.bodyLarge?.copyWith(color: AppColors.blueTint),
        ),
        const SizedBox(height: 24),
        FilledButton(
          onPressed: () {
            context.push('/register');
            welcome.markSeen();
          },
          child: const Text('Create account'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.surface,
            side: const BorderSide(color: AppColors.surface, width: 2),
          ),
          onPressed: welcome.markSeen, // AuthGate then shows Login
          child: const Text('Log in'),
        ),
      ],
    );
  }
}
