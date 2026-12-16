import 'package:equatable/equatable.dart';
import '../model/inbox_models.dart';

class InboxState extends Equatable {
  const InboxState({
    this.tab = InboxTab.messages, this.searchQuery = '',
    this.messages = const [
      ChatMessage(text: 'Hey! Saw you like live music too', isMine: false),
      ChatMessage(text: 'Yes! Any good café with open mics nearby?', isMine: false),
      ChatMessage(text: 'Try Brew Lane, it is quiet there', isMine: true),
    ],
  });
  final InboxTab tab;
  final String searchQuery;
  final List<ChatMessage> messages;

  List<InboxConversation> get visibleConversations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return InboxConversation.samples;
    return InboxConversation.samples.where((item) =>
      item.name.toLowerCase().contains(query) ||
      item.preview.toLowerCase().contains(query)).toList(growable: false);
  }

  InboxState copyWith({InboxTab? tab, String? searchQuery, List<ChatMessage>? messages}) =>
      InboxState(
        tab: tab ?? this.tab,
        searchQuery: searchQuery ?? this.searchQuery,
        messages: messages ?? this.messages,
      );

  @override
  List<Object?> get props => [tab, searchQuery, messages];
}
