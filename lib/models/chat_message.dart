/// One message in the AI Coach chat. It is not saved in the database.
class ChatMessage {
  const ChatMessage({required this.text, required this.isUser});

  final String text;

  /// True for the user's questions, false for the coach's answers.
  final bool isUser;

  /// The values sent to the Supabase function.
  Map<String, dynamic> toMap() {
    return {'text': text, 'is_user': isUser};
  }
}
