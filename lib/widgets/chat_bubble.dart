import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../models/chat_message.dart';

/// One message in the AI Coach chat. The user's messages are blue and on the
/// right. The coach's have the colour of a card and are on the left.
class ChatBubble extends StatelessWidget {
  const ChatBubble({super.key, required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final colors = Theme.of(context).colorScheme;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        // Leaves some space on the other side
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.8,
        ),
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isUser ? AppColors.blue : colors.surface,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Text(
          message.text,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: isUser ? AppColors.surface : colors.onSurface),
        ),
      ),
    );
  }
}
