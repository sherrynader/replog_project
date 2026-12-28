import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/list_state.dart';
import '../../models/exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/favorites_notifier.dart';
import '../../widgets/state_views.dart';
import 'exercise_filter.dart';
import 'exercise_picker_header.dart';
import 'exercise_picker_row.dart';
import 'muscle_filter_row.dart';

/// Lets the user choose one exercise for a workout. It gives the chosen
/// exercise back to the screen that opened it, or nothing after going back.
class ExercisePickerScreen extends ConsumerStatefulWidget {
  const ExercisePickerScreen({super.key});

  @override
  ConsumerState<ExercisePickerScreen> createState() =>
      _ExercisePickerScreenState();
}

class _ExercisePickerScreenState extends ConsumerState<ExercisePickerScreen> {
  String _search = '';
  String? _muscle; // null means every muscle
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final exercisesState = ref.watch(exercisesProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider);

    // Dark status bar icons, because the header is orange.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.background,
        // Everything scrolls together, the same as in the exercise list.
        body: CustomScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          slivers: [
            SliverToBoxAdapter(
              child: ExercisePickerHeader(
                onSearchChanged: (text) => setState(() => _search = text),
                onBack: () => context.pop(),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: MuscleFilterRow(
                  muscle: _muscle,
                  favoritesOnly: _favoritesOnly,
                  onChanged: (muscle, favoritesOnly) => setState(() {
                    _muscle = muscle;
                    _favoritesOnly = favoritesOnly;
                  }),
                ),
              ),
            ),
            _buildBody(exercisesState, favoriteIds),
          ],
        ),
      ),
    );
  }

  /// Chooses between the states: data, loading, error and empty.
  Widget _buildBody(
    ListState<Exercise> exercisesState,
    Set<String> favoriteIds,
  ) {
    final exercises = filterExercises(
      exercisesState.items,
      search: _search,
      muscle: _muscle,
      favoriteIds: _favoritesOnly ? favoriteIds : null,
    );
    if (exercises.isNotEmpty) return _buildList(exercises);

    final error = exercisesState.error;
    if (exercisesState.items.isEmpty && exercisesState.isLoading) {
      return _buildMessage(const LoadingView());
    }
    if (exercisesState.items.isEmpty && error != null) {
      return _buildMessage(ErrorView(message: error, onRetry: _retry));
    }
    return _buildMessage(
      const EmptyView(
        icon: Icons.search_off_rounded,
        title: 'No exercises found',
        message: 'Try another name or filter.',
      ),
    );
  }

  void _retry() {
    ref.read(exercisesProvider.notifier).load();
    ref.read(favoriteIdsProvider.notifier).load();
  }

  /// Puts a message in the space that is left under the filters.
  Widget _buildMessage(Widget message) {
    return SliverToBoxAdapter(
      child: Padding(padding: const EdgeInsets.only(top: 24), child: message),
    );
  }

  Widget _buildList(List<Exercise> exercises) {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      sliver: SliverList.separated(
        itemCount: exercises.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final exercise = exercises[index];
          return ExercisePickerRow(
            exercise: exercise,
            // Closes the picker and gives the exercise to the workout form.
            onTap: () => context.pop(exercise),
          );
        },
      ),
    );
  }
}
