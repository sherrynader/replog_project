import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../notifiers/profile_notifier.dart';
import 'state_views.dart';

/// Shown while there is no profile: a spinner, or the error with Retry.
class ProfileStatus extends ConsumerWidget {
  const ProfileStatus({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final error = ref.watch(profileErrorProvider);

    if (error == null) return const LoadingView();
    return ErrorView(
      message: error,
      onRetry: () => ref.read(profileProvider.notifier).load(),
    );
  }
}
