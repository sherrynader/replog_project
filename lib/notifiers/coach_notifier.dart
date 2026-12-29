import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/coach_summary.dart';
import '../core/list_state.dart';
import '../models/chat_message.dart';
import 'activities_notifier.dart';
import 'auth_notifier.dart';
import 'goals_notifier.dart';
import 'water_notifier.dart';

final coachProvider = NotifierProvider<CoachNotifier, ListState<ChatMessage>>(
  CoachNotifier.new,
);

/// Holds the AI Coach chat, the oldest message first. The chat is kept only
/// while the app is open. When the coach cannot answer, the message for the
/// user is in state.error.
class CoachNotifier extends Notifier<ListState<ChatMessage>> {
  String? _userId;

  // Tests replace this with a client that talks to a fake server.
  @protected
  SupabaseClient get supabase => Supabase.instance.client;

  @override
  ListState<ChatMessage> build() {
    // build() runs again when the user changes, so the old chat is dropped.
    _userId = ref.watch(currentUserIdProvider);
    return const ListState();
  }

  /// Sends [question] to the coach and adds the answer to the chat.
  /// Returns false when it failed, so the screen can keep the question.
  Future<bool> ask(String question) async {
    final userId = _userId;
    final oldMessages = state.items;
    if (question.trim().isEmpty || state.isLoading) return false;

    final activities = ref.read(activitiesProvider);
    final water = ref.read(waterLogsProvider);
    final goals = ref.read(goalsProvider);
    // Without this check the coach could say that the user has no activities
    if (_isMissing(activities) || _isMissing(water) || _isMissing(goals)) {
      state = ListState(
        items: oldMessages,
        error: 'Your data has not loaded yet. Try again in a moment.',
      );
      return false;
    }

    // Show the question right away, while the coach is thinking
    final messages = [
      ...oldMessages,
      ChatMessage(text: question.trim(), isUser: true),
    ];
    state = ListState(items: messages, isLoading: true);

    try {
      // Runs supabase/functions/ai-coach, which asks Gemini
      final response = await supabase.functions
          .invoke(
            'ai-coach',
            body: {
              'messages': [for (final message in messages) message.toMap()],
              'summary': coachSummary(
                activities: activities.items,
                water: water.items,
                goals: ref.read(goalProgressProvider),
              ),
            },
          )
          .timeout(const Duration(seconds: 40));
      final answer = response.data['answer'] as String;

      // Ignore the answer if another user logged in while we waited.
      if (!_isCurrentUser(userId)) return false;
      state = ListState(
        items: [
          ...messages,
          ChatMessage(text: answer, isUser: false),
        ],
      );
      return true;
    } catch (error) {
      debugPrint('Asking the coach failed: $error');
      if (!_isCurrentUser(userId)) return false;
      state = ListState(items: oldMessages, error: _messageFor(error));
      return false;
    }
  }

  /// True while a list is loading, or when it could not be loaded.
  bool _isMissing(ListState<Object> list) {
    return list.isLoading || (list.items.isEmpty && list.error != null);
  }

  bool _isCurrentUser(String? userId) => ref.mounted && userId == _userId;

  String _messageFor(Object error) {
    // 429 means that the free Gemini limit was reached
    if (error is FunctionException && error.status == 429) {
      return 'The coach is busy right now. Try again in a minute.';
    }
    return 'The coach could not answer. Check your internet and try again.';
  }
}
