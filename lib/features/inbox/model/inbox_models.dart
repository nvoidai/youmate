enum InboxTab { messages, datePlans }

class InboxConversation {
  const InboxConversation({
    required this.matchId,
    required this.userId,
    required this.name,
    required this.initial,
    required this.preview,
    required this.time,
    required this.variant,
    this.unread,
  });

  final int matchId;
  final int userId;
  final String name;
  final String initial;
  final String preview;
  final String time;
  final int variant;
  final String? unread;
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isMine, this.id});
  final String text;
  final bool isMine;
  final int? id;
}
