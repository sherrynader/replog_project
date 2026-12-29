import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_colors.dart';
import '../../core/app_dates.dart';
import '../../models/admin_stats.dart';
import '../../notifiers/admin_dashboard_notifier.dart';
import '../../notifiers/profile_notifier.dart';
import '../../widgets/admin/admin_avatar.dart';
import '../../widgets/admin/admin_chart_card.dart';
import '../../widgets/admin/admin_header.dart';
import '../../widgets/admin/admin_pill_row.dart';
import '../../widgets/admin/muscle_donut_chart.dart';
import '../../widgets/admin/top_exercises_chart.dart';
import '../../widgets/admin/user_growth_chart.dart';
import '../../widgets/admin/week_workouts_chart.dart';
import '../../widgets/number_card.dart';
import '../../widgets/state_views.dart';

/// The first admin tab: eight numbers and four charts about the whole app.
class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen> {
  int _growthDays = 30;

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(adminDashboardProvider);
    final profile = ref.watch(profileProvider);
    final name = profile?.fullName ?? '';
    final load = ref.read(adminDashboardProvider.notifier).load;
    final stats = state.items.firstOrNull;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(
          padding: EdgeInsets.zero, // the header goes behind the status bar
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            AdminHeader(
              title: 'Admin Dashboard',
              subtitle:
                  'Welcome, ${name.isEmpty ? 'Admin' : name.split(' ').first}\n'
                  '${formatDate(DateTime.now())}',
              trailing: AdminAvatar(
                name: name.isEmpty ? 'Admin' : name,
                url: profile?.avatarUrl,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  if (stats != null) ...[
                    // The old numbers stay when a refresh fails
                    if (state.error != null) _buildError(state.error!),
                    ..._buildNumbers(stats),
                    ..._buildCharts(stats),
                  ] else if (state.error != null)
                    ErrorView(message: state.error!, onRetry: load)
                  else
                    const LoadingView(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String error) {
    final style = Theme.of(context).textTheme.bodyLarge;
    return Text(
      error,
      style: style?.copyWith(color: Theme.of(context).colorScheme.error),
    );
  }

  List<Widget> _buildNumbers(AdminStats stats) {
    return [
      _buildPair(
        _card(
          'Total users',
          stats.totalUsers,
          AppColors.blueTint,
          Icons.group_rounded,
        ),
        _card(
          'Active, last 7 days',
          stats.activeUsers,
          AppColors.tealTint,
          Icons.bolt_rounded,
        ),
      ),
      _buildPair(
        _card(
          'Total workouts',
          stats.totalWorkouts,
          AppColors.orangeTint,
          Icons.fitness_center_rounded,
        ),
        _card(
          'Total exercises',
          stats.totalExercises,
          AppColors.purpleTint,
          Icons.menu_book_rounded,
        ),
      ),
      _buildPair(
        _card(
          'New users this week',
          stats.newUsersThisWeek,
          Theme.of(context).colorScheme.surface,
        ),
        _card(
          'Workouts this week',
          stats.workoutsThisWeek,
          Theme.of(context).colorScheme.surface,
        ),
      ),
      _buildPair(
        _card(
          'Total time',
          stats.totalMinutes,
          Theme.of(context).colorScheme.surface,
          null,
          'min',
        ),
        _card(
          'Average workout',
          stats.averageMinutes,
          Theme.of(context).colorScheme.surface,
          null,
          'min',
        ),
      ),
    ];
  }

  Widget _card(
    String label,
    int number,
    Color color, [
    IconData? icon,
    String? unit,
  ]) {
    return NumberCard(
      number: '$number',
      label: label,
      color: color,
      icon: icon,
      unit: unit,
    );
  }

  /// Two cards next to each other, both as tall as the taller one.
  Widget _buildPair(Widget left, Widget right) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Expanded(child: left),
          Expanded(child: right),
        ],
      ),
    );
  }

  List<Widget> _buildCharts(AdminStats stats) {
    return [
      AdminChartCard(
        title: 'User growth',
        subtitle: 'Total registered users on each day',
        isEmpty: stats.totalUsers == 0,
        emptyText: 'No users yet.',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            AdminPillRow<int>(
              choices: const {7: '7 days', 30: '30 days', 90: '90 days'},
              selected: _growthDays,
              onSelect: (days) => setState(() => _growthDays = days),
              sidePadding: 0,
            ),
            UserGrowthChart(
              key: ValueKey(_growthDays), // a new period forgets the tap
              points: stats.userGrowth(_growthDays),
            ),
          ],
        ),
      ),
      AdminChartCard(
        title: 'Workouts this week',
        subtitle: 'Workouts on each day, from Saturday',
        isEmpty: stats.workoutsThisWeek == 0,
        emptyText: 'No workouts this week yet.',
        child: WeekWorkoutsChart(
          days: stats.workoutsInWeek(startOfWeek(stats.today)),
          today: stats.today,
        ),
      ),
      AdminChartCard(
        title: 'Most used exercises',
        subtitle: 'How often each one was logged',
        isEmpty: stats.topExercises.isEmpty,
        emptyText: 'No exercises logged yet.',
        child: TopExercisesChart(exercises: stats.topExercises),
      ),
      AdminChartCard(
        title: 'Exercise library',
        subtitle: 'Exercises for each muscle group',
        isEmpty: stats.muscleGroups.isEmpty,
        emptyText: 'No exercises in the library.',
        child: MuscleDonutChart(muscles: stats.muscleGroups),
      ),
    ];
  }
}
