import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/list_state.dart';
import '../../models/goal.dart';
import '../../notifiers/goals_notifier.dart';
import '../../widgets/activity_page_header.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_card.dart';
import '../../widgets/goal_bar.dart';
import '../../widgets/state_views.dart';

/// Every goal of the user with its progress. Tapping one edits it.
class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsState = ref.watch(goalsProvider);
    // There is one goal for each type, so with all four nothing can be added
    final canAdd =
        goalsState.items.length < GoalType.values.length &&
        (goalsState.items.isNotEmpty ||
            (!goalsState.isLoading && goalsState.error == null));

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            ActivityPageHeader(title: 'Goals', onBack: () => context.pop()),
            Expanded(child: _buildBody(context, ref, goalsState)),
            if (canAdd)
              SafeArea(
                top: false,
                minimum: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: AppButton(
                  label: 'Add goal',
                  onPressed: () => context.push('/goals/form'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Chooses between the four states: data, loading, error and empty.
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
    return const EmptyView(
      icon: Icons.flag_rounded,
      title: 'No goals yet',
      message: 'Set a goal for your workouts, active minutes, water or weight.',
    );
  }

  Widget _buildGoals(WidgetRef ref) {
    final goals = ref.watch(goalProgressProvider);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      itemCount: goals.length,
      itemBuilder: (context, index) {
        final progress = goals[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: AppCard(
            onTap: () => context.push('/goals/form', extra: progress.goal),
            child: GoalBar(progress: progress),
          ),
        );
      },
    );
  }
}
