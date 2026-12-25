import 'package:equatable/equatable.dart';
import '../model/inbox_models.dart';

class InboxState extends Equatable {
  const InboxState({
    this.tab = InboxTab.messages,
    this.searchQuery = '',
    this.messages = const [],
    this.conversations = const [],
    this.datePlans = const [],
    this.blockedUsers = const [],
    this.activeMatchId,
    this.currentUserId,
    this.isLoading = false,
    this.errorMessage,
  });

  final InboxTab tab;
  final String searchQuery;
  final List<ChatMessage> messages;
  final List<InboxConversation> conversations;
  final List<Map<String, dynamic>> datePlans;
  final List<Map<String, dynamic>> blockedUsers;
  final int? activeMatchId;
  final int? currentUserId;
  final bool isLoading;
  final String? errorMessage;

  List<InboxConversation> get visibleConversations {
    final query = searchQuery.trim().toLowerCase();
    if (query.isEmpty) return conversations;
    return conversations.where((item) =>
      item.name.toLowerCase().contains(query) ||
      item.preview.toLowerCase().contains(query)).toList(growable: false);
  }

  InboxState copyWith({
    InboxTab? tab,
    String? searchQuery,
    List<ChatMessage>? messages,
    List<InboxConversation>? conversations,
    List<Map<String, dynamic>>? datePlans,
    List<Map<String, dynamic>>? blockedUsers,
    int? activeMatchId,
    int? currentUserId,
    bool clearActiveMatch = false,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => InboxState(
    tab: tab ?? this.tab,
    searchQuery: searchQuery ?? this.searchQuery,
    messages: messages ?? this.messages,
    conversations: conversations ?? this.conversations,
    datePlans: datePlans ?? this.datePlans,
    blockedUsers: blockedUsers ?? this.blockedUsers,
    activeMatchId: clearActiveMatch ? null : activeMatchId ?? this.activeMatchId,
    currentUserId: currentUserId ?? this.currentUserId,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    tab, searchQuery, messages, conversations, datePlans, blockedUsers,
    activeMatchId, currentUserId, isLoading, errorMessage,
  ];
}
