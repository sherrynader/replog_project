import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/list_state.dart';
import '../../models/exercise.dart';
import '../../notifiers/exercises_notifier.dart';
import '../../notifiers/favorites_notifier.dart';
import '../../widgets/state_views.dart';
import 'exercise_filter.dart';
import 'exercise_list_header.dart';
import 'exercise_tile.dart';
import 'muscle_filter_row.dart';

/// The Exercises tab: search, filters and a grid of exercises.
class ExerciseListScreen extends ConsumerStatefulWidget {
  const ExerciseListScreen({super.key});

  @override
  ConsumerState<ExerciseListScreen> createState() => _ExerciseListScreenState();
}

class _ExerciseListScreenState extends ConsumerState<ExerciseListScreen> {
  // only this screen needs these three, so setState is enough.
  String _search = '';
  String? _muscle; // null means every muscle
  bool _favoritesOnly = false;

  @override
  Widget build(BuildContext context) {
    final exercisesState = ref.watch(exercisesProvider);
    final favoriteIds = ref.watch(favoriteIdsProvider);
    final exercises = filterExercises(
      exercisesState.items,
      search: _search,
      muscle: _muscle,
      favoriteIds: _favoritesOnly ? favoriteIds : null,
    );

    // Dark status bar icons, because the header is orange.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        // Everything scrolls together, so the list keeps enough room when the
        // keyboard is open. Each part of a CustomScrollView is a "sliver".
        body: RefreshIndicator(
          onRefresh: ref.read(exercisesProvider.notifier).load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: ExerciseListHeader(
                  count: exercises.length,
                  total: filterExercises(exercisesState.items).length,
                  onSearchChanged: (text) => setState(() => _search = text),
                  onAdd: () => context.push('/exercises/form'),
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
              _buildBody(exercisesState, exercises, favoriteIds),
            ],
          ),
        ),
      ),
    );
  }

  /// Chooses between the states: data, loading, error and empty.
  Widget _buildBody(
    ListState<Exercise> exercisesState,
    List<Exercise> exercises,
    Set<String> favoriteIds,
  ) {
    if (exercisesState.items.isNotEmpty) {
      if (exercises.isNotEmpty) return _buildGrid(exercises);

      if (_favoritesOnly && favoriteIds.isEmpty) {
        return _buildMessage(
          const EmptyView(
            icon: Icons.favorite_border_rounded,
            title: 'No favourites yet',
            message: 'Tap the heart on an exercise to add it here.',
          ),
        );
      }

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
      return _buildMessage(ErrorView(message: error, onRetry: _retry));
    }
    return _buildMessage(
      const EmptyView(
        icon: Icons.menu_book_rounded,
        title: 'No exercises yet',
        message: 'Tap the plus button to add one.',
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
          // The photo keeps its height, and only the text part grows.
          mainAxisExtent: ExerciseTile.photoHeight + 96 * textScale,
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
