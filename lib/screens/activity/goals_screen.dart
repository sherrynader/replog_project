import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/goal_progress.dart';
import '../../core/list_state.dart';
import '../../models/goal.dart';
import '../../notifiers/goals_notifier.dart';
import '../../widgets/activity_page_header.dart';
import '../../widgets/app_card.dart';
import '../../widgets/goal_bar.dart';
import '../../widgets/state_views.dart';

/// The four goals, always in the same order. Tapping one sets or changes it.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsState = ref.watch(goalsProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Column(
          children: [
            ActivityPageHeader(title: 'Goals', onBack: () => context.pop()),
            Expanded(child: _buildBody(context, ref, goalsState)),
          ],
        ),
      ),
    );
  }

  /// Chooses between loading, an error and the goals.
  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    ListState<Goal> goalsState,
  ) {
    final error = goalsState.error;

    if (goalsState.items.isNotEmpty) return _buildGoals(ref);
    if (goalsState.isLoading) return const LoadingView();
    if (error != null) {
      return ErrorView(
        message: error,
        onRetry: () => ref.read(goalsProvider.notifier).load(),
      );
    }
    return _buildGoals(ref);
  }

  Widget _buildGoals(WidgetRef ref) {
    final saved = ref.watch(goalProgressProvider);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      itemCount: GoalType.values.length,
      itemBuilder: (context, index) {
        final type = GoalType.values[index];
        GoalProgress? progress; // stays null when this goal is not set
        for (final item in saved) {
          if (item.goal.type == type) progress = item;
        }
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () =>
                context.push('/goals/form', extra: progress?.goal ?? type),
            child: progress == null
                ? _buildUnset(context, type)
                : GoalBar(progress: progress),
          ),
        );
      },
    );
  }

  /// A goal the user has not set yet: its name, and a plus.
  Widget _buildUnset(BuildContext context, GoalType type) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(type.label, style: textTheme.bodyMedium),
              const SizedBox(height: 4),
              Text(
                'Not set. Tap to choose a target.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.add_circle_rounded, color: colors.primary),
      ],
    );
  }
}
