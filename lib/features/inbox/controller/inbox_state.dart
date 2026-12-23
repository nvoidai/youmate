import 'package:equatable/equatable.dart';
import '../model/inbox_models.dart';

enum InboxStatus { initial, loading, loaded, failure }

class InboxState extends Equatable {
  const InboxState({
    this.tab = InboxTab.messages,
    this.searchQuery = '',
    this.conversations = const [],
    this.matches = const [],
    this.datePlans = const [],
    this.messages = const [],
    this.currentConversationId,
    this.status = InboxStatus.initial,
    this.messageStatus = InboxStatus.initial,
    this.errorMessage,
  });

  final InboxTab tab;
  final String searchQuery;
  final List<InboxConversation> conversations;
  final List<MatchMember> matches;
  final List<DatePlanSummary> datePlans;
  final List<ChatMessage> messages;
  final String? currentConversationId;
  final InboxStatus status;
  final InboxStatus messageStatus;
  final String? errorMessage;

  List<InboxConversation> get visibleConversations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return conversations;
    return conversations
        .where((item) => item.name.toLowerCase().contains(query) ||
            item.preview.toLowerCase().contains(query))
        .toList(growable: false);
  }

  InboxState copyWith({
    InboxTab? tab,
    String? searchQuery,
    List<InboxConversation>? conversations,
    List<MatchMember>? matches,
    List<DatePlanSummary>? datePlans,
    List<ChatMessage>? messages,
    String? currentConversationId,
    InboxStatus? status,
    InboxStatus? messageStatus,
    String? errorMessage,
    bool clearError = false,
  }) => InboxState(
        tab: tab ?? this.tab,
        searchQuery: searchQuery ?? this.searchQuery,
        conversations: conversations ?? this.conversations,
        matches: matches ?? this.matches,
        datePlans: datePlans ?? this.datePlans,
        messages: messages ?? this.messages,
        currentConversationId: currentConversationId ?? this.currentConversationId,
        status: status ?? this.status,
        messageStatus: messageStatus ?? this.messageStatus,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        tab, searchQuery, conversations, matches, datePlans, messages,
        currentConversationId, status, messageStatus, errorMessage,
      ];
}
