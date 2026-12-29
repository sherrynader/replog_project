import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/app_dates.dart';
import '../core/progress_stats.dart';
import '../screens/home/home_header.dart';
import 'card_link.dart';
import 'progress_ring.dart';
import 'theme_button.dart';

/// The blue block on Home: greeting, this week's workouts and the goal ring.
class HomeTop extends StatelessWidget {
  const HomeTop({
    super.key,
    required this.name,
    this.photoUrl,
    required this.count,
    required this.goal,
    required this.streak,
    this.isBack = false,
    required this.height,
    required this.onSetGoal,
  });

  final String name;
  final String? photoUrl;
  final int count;
  final int? goal;

  /// Weeks in a row with a workout.
  final int streak;

  /// The user is back after a break.
  final bool isBack;
  final double height;
  final VoidCallback onSetGoal;

  /// The name is empty until the profile has loaded.
  String get _greeting {
    final hello = isBack ? 'Welcome back' : 'Hi';
    if (name.isEmpty) return isBack ? hello : '$hello there';
    return isBack ? '$hello, $name' : '$hello $name';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final small = textTheme.bodyMedium?.copyWith(color: AppColors.blueTint);
    final white = AppColors.surface;

    return HomeHeader(
      color: AppColors.blue,
      laneColor: AppColors.blueLane,
      height: height,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Date, greeting and the user's initial
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(formatDate(DateTime.now()), style: small),
                    // Shrinks rather than wrapping into the number below
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _greeting,
                        style: textTheme.titleLarge?.copyWith(color: white),
                      ),
                    ),
                  ],
                ),
              ),
              const ThemeButton(),
              const SizedBox(width: 8),
              CircleAvatar(
                backgroundColor: white,
                // Without a photo, or without internet, the letter shows
                foregroundImage: photoUrl == null
                    ? null
                    : NetworkImage(photoUrl!),
                onForegroundImageError: photoUrl == null
                    ? null
                    : (error, stackTrace) {},
                child: name.isEmpty
                    ? const Icon(Icons.person_rounded, color: AppColors.ink)
                    : Text(
                        name[0],
                        style: textTheme.titleLarge?.copyWith(
                          color: AppColors.ink,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // The big number with the ring beside it
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '$count',
                        style: textTheme.displayLarge?.copyWith(color: white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        goal == null ? 'done' : 'of $goal',
                        style: textTheme.displaySmall?.copyWith(color: white),
                      ),
                    ],
                  ),
                ),
              ),
              ProgressRing(
                value: count.toDouble(),
                target: (goal ?? 0).toDouble(),
                color: AppColors.orange,
                trackColor: AppColors.blueLane,
                size: 88,
                strokeWidth: 12,
                child: Icon(Icons.fitness_center_rounded, color: white),
              ),
            ],
          ),
          Text('workouts this week', style: small),
          if (goal == null)
            CardLink(label: 'Set a goal', color: white, onTap: onSetGoal)
          else
            // Shrinks rather than wrapping into the week strip
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                goalMessage(count, goal!),
                style: small?.copyWith(
                  color: white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          // One week is not a streak yet
          if (streak >= 2) Text('$streak weeks in a row', style: small),
        ],
      ),
    );
  }
}
