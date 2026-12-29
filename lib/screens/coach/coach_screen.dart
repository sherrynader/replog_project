import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_colors.dart';
import '../../core/list_state.dart';
import '../../models/chat_message.dart';
import '../../notifiers/coach_notifier.dart';
import '../../widgets/chat_bubble.dart';
import '../../widgets/header_back_button.dart';
import '../../widgets/state_views.dart';
import '../../widgets/top_header.dart';

/// The chat with the AI Coach: the messages, and a text box under them.
class CoachScreen extends ConsumerStatefulWidget {
  const CoachScreen({super.key});

  @override
  ConsumerState<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends ConsumerState<CoachScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final question = _controller.text;
    if (question.trim().isEmpty || ref.read(coachProvider).isLoading) return;

    _controller.clear();
    final answered = await ref.read(coachProvider.notifier).ask(question);

    // Put the question back, so the user does not have to type it again
    if (!answered && mounted && _controller.text.isEmpty) {
      _controller.text = question;
    }
  }

  @override
  Widget build(BuildContext context) {
    final chat = ref.watch(coachProvider);
    final textTheme = Theme.of(context).textTheme;
    final error = chat.error;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Column(
        children: [
          TopHeader(
            color: AppColors.teal,
            laneColor: AppColors.tealLane,
            child: Row(
              children: [
                HeaderBackButton(onPressed: () => context.pop()),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'AI Coach',
                    style: textTheme.titleLarge?.copyWith(
                      color: AppColors.surface,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildMessages(chat)),
          if (error != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              child: Text(
                error,
                style: textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
          _buildInput(textTheme, chat.isLoading),
        ],
      ),
    );
  }

  Widget _buildMessages(ListState<ChatMessage> chat) {
    if (chat.items.isEmpty) {
      return const EmptyView(
        icon: Icons.forum_rounded,
        title: 'Ask your coach',
        message:
            'Ask about exercise, water or your progress. Your question and a '
            'short summary of your data are sent to Google Gemini. '
            'AI can be wrong, so see a doctor about pain or injuries.',
      );
    }

    // The newest message first, because the list is upside down. That keeps
    // the newest message visible above the text box.
    final newestFirst = chat.items.reversed.toList();

    return ListView(
      reverse: true,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      children: [
        if (chat.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 16),
            child: LoadingView(),
          ),
        for (final message in newestFirst) ChatBubble(message: message),
      ],
    );
  }

  Widget _buildInput(TextTheme textTheme, bool isLoading) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              maxLength: 500,
              textInputAction: TextInputAction.send,
              // Keeps the keyboard open after sending
              onEditingComplete: _send,
              style: textTheme.bodyLarge,
              decoration: InputDecoration(
                hintText: 'Ask a question',
                counterText: '', // hides 0/500
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: isLoading ? null : _send,
            tooltip: 'Send',
            icon: const Icon(Icons.send_rounded),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.orange,
              foregroundColor: AppColors.ink,
              fixedSize: const Size(56, 56),
            ),
          ),
        ],
      ),
    );
  }
}
