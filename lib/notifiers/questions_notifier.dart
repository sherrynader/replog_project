import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'auth_notifier.dart';
import 'profile_notifier.dart';

final questionsSkippedProvider = NotifierProvider<QuestionsNotifier, bool?>(
  QuestionsNotifier.new,
);

/// Whether to ask the first questions: true for a user without a goal and a
/// level who has not tapped Skip. Null while the profile is still loading.
final needsQuestionsProvider = Provider<bool?>((ref) {
  final profile = ref.watch(profileProvider);
  final hasSkipped = ref.watch(questionsSkippedProvider);

  if (profile == null) {
    // Without internet the answers could not be saved, so open the app
    final hasFailed = ref.watch(profileErrorProvider) != null;
    return hasFailed ? false : null;
  }
  if (profile.fitnessGoal != null || profile.level != null) return false;
  return hasSkipped == null ? null : !hasSkipped;
});

/// Remembers on the phone that this user skipped the questions.
/// The state is null until the phone's memory has been read.
class QuestionsNotifier extends Notifier<bool?> {
  String? _userId;

  // Every user has their own key, so a new user is always asked
  String get _key => 'questions_skipped_$_userId';

  @override
  bool? build() {
    _userId = ref.watch(currentUserIdProvider);
    Future.microtask(_load);
    return null;
  }

  Future<void> _load() async {
    if (!ref.mounted) return;
    final key = _key;
    var hasSkipped = false;
    try {
      final memory = await SharedPreferences.getInstance();
      hasSkipped = memory.getBool(key) ?? false;
    } catch (error) {
      debugPrint('Reading questions_skipped failed: $error');
    }
    // Ignore the answer if another user logged in while we waited
    if (ref.mounted && key == _key) state ??= hasSkipped;
  }

  Future<void> skip() async {
    state = true;
    try {
      final memory = await SharedPreferences.getInstance();
      await memory.setBool(_key, true);
    } catch (error) {
      debugPrint('Saving questions_skipped failed: $error');
    }
  }
}
