import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/list_state.dart';
import '../../models/exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../widgets/state_views.dart';
import 'exercise_filter.dart';
import 'exercise_list_header.dart';
import 'exercise_tile.dart';
import 'muscle_filter_row.dart';

/// The Exercises tab: search, muscle filter and a grid of exercises.
class ExerciseListScreen extends ConsumerStatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  ConsumerState<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends ConsumerState<ExerciseListScreen> {
  // Only this screen needs these two, so setState is enough.
  String _search = '';
  String? _muscle; // null means All

  @override
  Widget build(BuildContext context) {
    final exercisesState = ref.watch(exercisesProvider);

    // Dark status bar icons, because the header is orange.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        // Everything scrolls together, so the list keeps enough room when the
        // keyboard is open. Each part of a CustomScrollView is a "sliver".
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: ExerciseListHeader(
                count: exercisesState.items.length,
                onSearchChanged: (text) => setState(() => _search = text),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: MuscleFilterRow(
                  selected: _muscle,
                  onSelected: (muscle) => setState(() => _muscle = muscle),
                ),
              ),
            ),
            _buildBody(exercisesState),
          ],
        ),
      ),
    );
  }

  /// Chooses between the states: data, loading, error and empty.
  Widget _buildBody(ListState<Exercise> exercisesState) {
    if (exercisesState.items.isNotEmpty) {
      final exercises = filterExercises(
        exercisesState.items,
        search: _search,
        muscle: _muscle,
      );
      if (exercises.isNotEmpty) return _buildGrid(exercises);

      // There are exercises, but none match the search and the filter.
      return _buildMessage(
        const EmptyView(
          icon: Icons.search_off_rounded,
          title: 'No exercises found',
          message: 'Try another name or muscle group.',
        ),
      );
    }

    final error = exercisesState.error;
    if (exercisesState.isLoading) {
      return _buildMessage(const LoadingView());
    }
    if (error != null) {
      return _buildMessage(
        ErrorView(
          message: error,
          onRetry: () => ref.read(exercisesProvider.notifier).load(),
        ),
      );
    }
    return _buildMessage(
      const EmptyView(
        icon: Icons.menu_book_rounded,
        title: 'No exercises yet',
        message: 'Your exercise library is empty.',
      ),
    );
  }

  /// Puts a message in the space that is left under the filters.
  Widget _buildMessage(Widget message) {
    return SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(top: 24), child: message),
    );
  }

  Widget _buildGrid(List<Exercise> exercises) {
    // Taller tiles when the user chose a larger font size.
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverGrid.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          mainAxisExtent: 136 * textScale, // the height of a tile
        ),
        itemCount: exercises.length,
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          return ExerciseTile(
            exercise: exercise,
            onTap: () => context.push('/exercises/details', extra: exercise),
          );
        },
      ),
    );
  }
}
