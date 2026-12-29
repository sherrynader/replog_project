import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/admin_filters.dart';
import '../../core/app_colors.dart';
import '../../models/exercise.dart';
import '../../notifiers/admin_dashboard_notifier.dart';
import '../../notifiers/admin_exercises_notifier.dart';
import '../../widgets/admin/admin_exercise_card.dart';
import '../../widgets/admin/admin_header.dart';
import '../../widgets/admin/admin_pill_row.dart';
import '../../widgets/admin/admin_search_field.dart';
import '../../widgets/app_message.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/form_dropdown.dart';
import '../../widgets/state_views.dart';

/// The Exercises tab: the shared exercises, with search and filters.
class AdminExercisesScreen extends ConsumerStatefulWidget {
  const AdminExercisesScreen({super.key});

  @override
  ConsumerState<AdminExercisesScreen> createState() =>
      _AdminExercisesScreenState();
}

class _AdminExercisesScreenState extends ConsumerState<AdminExercisesScreen> {
  String _search = '';
  String? _muscle; // null means every muscle
  String _equipment = ''; // empty means all equipment
  bool _showsArchived = false;
  String? _savingId; // the exercise that is being archived now

  /// Asks first, and tells the admin how many workouts use the exercise.
  Future<void> _toggleArchived(Exercise exercise) async {
    final notifier = ref.read(adminExercisesProvider.notifier);
    final id = exercise.id!;
    setState(() => _savingId = id);

    if (!exercise.isArchived) {
      final count = await notifier.countWorkouts(id);
      if (!mounted) return;
      final usage = switch (count) {
        null => 'Saved workouts that use it will not change.',
        0 => 'No saved workout uses it.',
        1 => '1 saved workout uses it and will not change.',
        _ => '$count saved workouts use it and will not change.',
      };
      final isSure = await showConfirmDialog(
        context,
        title: 'Archive ${exercise.name}?',
        message:
            'Users will not find it in the library or when they build a '
            'workout. $usage You can restore it later.',
        confirmLabel: 'Archive',
      );
      if (!mounted) return;
      if (!isSure) {
        setState(() => _savingId = null);
        return;
      }
    }

    final error = await notifier.setArchived(id, !exercise.isArchived);
    if (error == null) ref.invalidate(adminDashboardProvider); // new totals
    if (!mounted) return;
    setState(() => _savingId = null);

    final done = exercise.isArchived ? 'restored' : 'archived';
    showAppMessage(
      context,
      error ?? '${exercise.name} was $done.',
      isError: error != null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminExercisesProvider);
    final exercises = filterSharedExercises(
      state.items,
      search: _search,
      muscle: _muscle,
      equipment: _equipment.isEmpty ? null : _equipment,
      archived: _showsArchived,
    );
    final inLibrary = filterSharedExercises(state.items).length;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: ref.read(adminExercisesProvider.notifier).load,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: AdminHeader(
                title: 'Exercises',
                subtitle: '$inLibrary in the library',
                trailing: _buildAddButton(),
                child: AdminSearchField(
                  hint: 'Search exercises',
                  onChanged: (text) => setState(() => _search = text),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _buildFilters(state.items)),
            if (exercises.isEmpty)
              SliverToBoxAdapter(
                child: _buildMessage(
                  state.isLoading,
                  state.error,
                  state.items.isEmpty,
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                sliver: SliverList.separated(
                  itemCount: exercises.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) => _buildCard(exercises[index]),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildAddButton() {
    return IconButton(
      onPressed: () => context.push('/admin/exercise'),
      tooltip: 'Add exercise',
      icon: const Icon(Icons.add_rounded, size: 28),
      color: AppColors.ink,
      style: IconButton.styleFrom(
        backgroundColor: AppColors.orange,
        fixedSize: const Size(56, 56),
      ),
    );
  }

  Widget _buildFilters(List<Exercise> items) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          AdminPillRow<bool>(
            choices: const {false: 'In library', true: 'Archived'},
            selected: _showsArchived,
            onSelect: (value) => setState(() => _showsArchived = value),
          ),
          AdminPillRow<String?>(
            choices: {
              null: 'All muscles',
              for (final muscle in muscleGroups)
                muscle: muscleGroupLabel(muscle),
            },
            selected: _muscle,
            onSelect: (value) => setState(() => _muscle = value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FormDropdown<String>(
              label: 'Equipment',
              value: _equipment,
              items: {
                '': 'All equipment',
                for (final name in equipmentChoices(items)) name: name,
                // Stays valid when the last exercise with it was changed
                if (_equipment.isNotEmpty) _equipment: _equipment,
              },
              onChanged: (value) => setState(() => _equipment = value),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCard(Exercise exercise) {
    return AdminExerciseCard(
      exercise: exercise,
      onEdit: () => context.push('/admin/exercise', extra: exercise),
      onArchive: _savingId == null ? () => _toggleArchived(exercise) : null,
    );
  }

  /// Chooses between the states: loading, error and empty.
  Widget _buildMessage(bool isLoading, String? error, bool hasNothing) {
    if (hasNothing && isLoading) return const LoadingView();
    if (hasNothing && error != null) {
      return ErrorView(
        message: error,
        onRetry: ref.read(adminExercisesProvider.notifier).load,
      );
    }
    return EmptyView(
      icon: Icons.search_off_rounded,
      title: _showsArchived ? 'Nothing archived here' : 'No exercises found',
      message: 'Try another name or filter.',
    );
  }
}
