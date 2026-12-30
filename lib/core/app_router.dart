import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/activity.dart';
import '../models/exercise.dart';
import '../models/goal.dart';
import '../models/workout.dart';
import '../notifiers/admin_role_notifier.dart';
import '../screens/activity/activity_form_screen.dart';
import '../screens/activity/goal_form_screen.dart';
import '../screens/activity/goals_screen.dart';
import '../screens/admin/admin_exercise_form_screen.dart';
import '../screens/admin/admin_user_details_screen.dart';
import '../screens/admin/change_password_screen.dart';
import '../screens/auth/auth_gate.dart';
import '../screens/auth/forgot_password_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/coach/coach_screen.dart';
import '../screens/exercises/exercise_details_screen.dart';
import '../screens/exercises/exercise_form_screen.dart';
import '../screens/exercises/exercise_picker_screen.dart';
import '../screens/home/home_theme.dart';
import '../screens/home/progress_screen.dart';
import '../screens/home/suggestion_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/workouts/live_workout_screen.dart';
import '../screens/workouts/workout_details_screen.dart';
import '../screens/workouts/workout_form_screen.dart';

/// Sends everyone who is not an admin back to the first screen.
String? _adminsOnly(BuildContext context, GoRouterState state) {
  final container = ProviderScope.containerOf(context, listen: false);
  return container.read(roleProvider) == UserRole.admin ? null : '/';
}

/// Every route in the app. Open screens only by these paths.
/// The five tabs are not routes: they sit inside / (see MainShell).
final appRouter = GoRouter(
  routes: [
    // Member 1: AuthGate shows MainShell after login
    GoRoute(path: '/', builder: (context, state) => const AuthGate()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/forgot-password',
      // The email typed on Login, so it is not typed twice
      builder: (context, state) =>
          ForgotPasswordScreen(email: state.extra as String? ?? ''),
    ),
    GoRoute(
      path: '/profile/edit',
      builder: (context, state) => const EditProfileScreen(),
    ),

    // Member 2
    GoRoute(
      path: '/exercises/details',
      // Without an exercise there is nothing to show, so go back to the tabs
      redirect: (context, state) => state.extra is Exercise ? null : '/',
      builder: (context, state) => HomeTheme(
        child: ExerciseDetailsScreen(exercise: state.extra! as Exercise),
      ),
    ),
    GoRoute(
      path: '/exercises/form',
      builder: (context, state) => HomeTheme(
        child: ExerciseFormScreen(exercise: state.extra as Exercise?),
      ),
    ),
    GoRoute(
      path: '/exercises/picker',
      builder: (context, state) =>
          const HomeTheme(child: ExercisePickerScreen()),
    ),

    // Member 3
    GoRoute(
      path: '/workouts/details',
      // Without a workout there is nothing to show, so go back to the tabs
      redirect: (context, state) => state.extra is Workout ? null : '/',
      builder: (context, state) => HomeTheme(
        child: WorkoutDetailsScreen(workout: state.extra! as Workout),
      ),
    ),
    GoRoute(
      path: '/workouts/live',
      // Without exercises there is nothing to do, so go back to the tabs
      redirect: (context, state) {
        final workout = state.extra;
        final canStart = workout is Workout && workout.exercises.isNotEmpty;
        return canStart ? null : '/';
      },
      builder: (context, state) =>
          HomeTheme(child: LiveWorkoutScreen(workout: state.extra! as Workout)),
    ),
    GoRoute(
      path: '/workouts/form',
      builder: (context, state) => HomeTheme(
        child: WorkoutFormScreen(args: state.extra as WorkoutFormArgs?),
      ),
    ),

    // Member 4
    GoRoute(
      path: '/activity/form',
      builder: (context, state) => HomeTheme(
        child: ActivityFormScreen(activity: state.extra as Activity?),
      ),
    ),
    GoRoute(
      path: '/goals',
      builder: (context, state) => const HomeTheme(child: GoalsScreen()),
    ),
    GoRoute(
      path: '/goals/form',
      // A saved goal to edit, or the type of a new one
      builder: (context, state) {
        final extra = state.extra;
        if (extra is Goal) {
          return HomeTheme(
            child: GoalFormScreen(type: extra.type, goal: extra),
          );
        }
        final type = extra is GoalType ? extra : GoalType.weeklyWorkouts;
        return HomeTheme(child: GoalFormScreen(type: type));
      },
    ),
    GoRoute(
      path: '/coach',
      builder: (context, state) => const HomeTheme(child: CoachScreen()),
    ),

    // Member 5
    GoRoute(
      path: '/progress',
      builder: (context, state) => const HomeTheme(child: ProgressScreen()),
    ),
    GoRoute(
      path: '/suggestion',
      // The muscle of the tapped suggestion, or null for the best one
      builder: (context, state) =>
          HomeTheme(child: SuggestionScreen(muscle: state.extra as String?)),
    ),

    // Admin Portal. The four admin tabs sit inside / too (see AdminShell).
    GoRoute(
      path: '/admin/user',
      redirect: _adminsOnly,
      builder: (context, state) =>
          AdminUserDetailsScreen(userId: state.extra as String?),
    ),
    GoRoute(
      path: '/admin/exercise',
      redirect: _adminsOnly,
      builder: (context, state) =>
          AdminExerciseFormScreen(exercise: state.extra as Exercise?),
    ),
    GoRoute(
      path: '/admin/password',
      redirect: _adminsOnly,
      builder: (context, state) => const ChangePasswordScreen(),
    ),
  ],
);
