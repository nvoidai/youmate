enum InboxTab { messages, datePlans }

class InboxConversation {
  const InboxConversation({
    required this.name, required this.initial, required this.preview,
    required this.time, required this.variant, this.unread,
  });
  final String name;
  final String initial;
  final String preview;
  final String time;
  final int variant;
  final String? unread;

  static const samples = <InboxConversation>[
    InboxConversation(name: 'Aanya', initial: 'A', preview: 'Is Sunday 5 PM okay for Brew Lane?', time: '2m', unread: '2', variant: 0),
    InboxConversation(name: 'Riya', initial: 'R', preview: 'Date plan sent · waiting for reply', time: '1h', variant: 1),
    InboxConversation(name: 'Kabir', initial: 'K', preview: 'Haha that open mic was great', time: 'Mon', variant: 2),
    InboxConversation(name: 'Meera', initial: 'M', preview: 'Would love to try that bookshop', time: 'Tue', variant: 3),
  ];
}

class ChatMessage {
  const ChatMessage({required this.text, required this.isMine});
  final String text;
  final bool isMine;
}
