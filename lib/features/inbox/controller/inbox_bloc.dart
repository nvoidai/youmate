import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import '../model/inbox_models.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

class InboxBloc extends Bloc<InboxEvent, InboxState> {
  InboxBloc({required YouMateApi api}) : _api = api, super(const InboxState()) {
    on<InboxLoadRequested>(_load);
    on<BlockedPeopleLoadRequested>(_loadBlockedPeople);
    on<UnblockPersonRequested>(_unblockPerson);
    on<UnmatchRequested>(_unmatch);
    on<InboxTabSelected>((event, emit) => emit(state.copyWith(tab: event.tab)));
    on<InboxSearchChanged>((event, emit) => emit(state.copyWith(searchQuery: event.query)));
    on<ConversationOpened>(_openConversation);
    on<ChatMessageSent>(_sendMessage);
    on<InboxBlockUserRequested>(_blockUser);
    on<InboxReportUserRequested>(_reportUser);
    on<DatePlanResponseRequested>(_respondToPlan);
    on<DatePlanCancelRequested>(_cancelDatePlan);
  }

  final YouMateApi _api;

  Future<void> _load(InboxLoadRequested event, Emitter<InboxState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final matches = await _api.matches();
      final currentUserId = await _api.sessionStore.userId;
      var plans = <Map<String, dynamic>>[];
      try {
        plans = await _api.datePlans();
      } catch (_) {
        // The match inbox remains usable if date planning is temporarily down.
      }
      final conversations = matches.map((item) {
        final name = (item['name'] ?? 'YouMate member').toString();
        final preview = (item['last_message'] ?? 'You matched. Say hello!').toString();
        return InboxConversation(
          matchId: (item['match_id'] as num).toInt(),
          userId: (item['user_id'] as num).toInt(),
          name: name,
          initial: name.isEmpty ? 'Y' : name.substring(0, 1).toUpperCase(),
          preview: preview,
          time: _relativeTime(item['last_message_at'] ?? item['matched_at']),
          variant: (item['user_id'] as num).toInt() % 4,
        );
      }).toList(growable: false);
      emit(state.copyWith(
        conversations: conversations,
        datePlans: plans,
        currentUserId: int.tryParse(currentUserId ?? ''),
        isLoading: false,
        clearError: true,
      ));
      if (state.activeMatchId != null) {
        await _loadMessages(state.activeMatchId!, emit, currentUserId);
      }
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _openConversation(ConversationOpened event, Emitter<InboxState> emit) async {
    emit(state.copyWith(
      isLoading: true,
      activeMatchId: event.matchId,
      messages: const [],
      clearError: true,
    ));
    try {
      final currentUserId = await _api.sessionStore.userId;
      await _loadMessages(event.matchId, emit, currentUserId);
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _loadMessages(int matchId, Emitter<InboxState> emit, String? userId) async {
    final rows = await _api.messages(matchId: matchId, size: 50);
    final currentId = int.tryParse(userId ?? '');
    final unreadIncoming = rows.where((row) =>
      (row['read_at'] == null) &&
      currentId != null &&
      (row['sender_user_id'] as num?)?.toInt() != currentId &&
      (row['id'] as num?) != null,
    ).toList(growable: false);
    await Future.wait(unreadIncoming.map((row) async {
      try {
        await _api.markMessageRead((row['id'] as num).toInt());
      } catch (_) {
        // A read-receipt failure should not hide a message from the user.
      }
    }));
    final ordered = rows.reversed.map((row) => ChatMessage(
      id: (row['id'] as num?)?.toInt(),
      text: (row['body'] ?? '').toString(),
      isMine: currentId != null && (row['sender_user_id'] as num?)?.toInt() == currentId,
    )).toList(growable: false);
    emit(state.copyWith(messages: ordered, isLoading: false, activeMatchId: matchId, clearError: true));
  }

  Future<void> _sendMessage(ChatMessageSent event, Emitter<InboxState> emit) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    try {
      await _api.sendMessage(matchId: event.matchId, body: text);
      final userId = await _api.sessionStore.userId;
      await _loadMessages(event.matchId, emit, userId);
      await _load(InboxLoadRequested(), emit);
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _loadBlockedPeople(
    BlockedPeopleLoadRequested event,
    Emitter<InboxState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final blocked = await _api.blocks();
      emit(state.copyWith(blockedUsers: blocked, isLoading: false, clearError: true));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _unblockPerson(
    UnblockPersonRequested event,
    Emitter<InboxState> emit,
  ) async {
    try {
      await _api.unblock(event.userId);
      final blocked = await _api.blocks();
      emit(state.copyWith(blockedUsers: blocked, clearError: true));
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _unmatch(UnmatchRequested event, Emitter<InboxState> emit) async {
    try {
      await _api.unmatch(event.matchId);
      emit(state.copyWith(clearActiveMatch: true, messages: const []));
      await _load(const InboxLoadRequested(), emit);
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _blockUser(InboxBlockUserRequested event, Emitter<InboxState> emit) async {
    try {
      await _api.block(event.userId);
      await _load(InboxLoadRequested(), emit);
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _reportUser(InboxReportUserRequested event, Emitter<InboxState> emit) async {
    try {
      await _api.report(reportedUserId: event.userId, category: 'INAPPROPRIATE_BEHAVIOUR');
      emit(state.copyWith(errorMessage: 'Report submitted.'));
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _cancelDatePlan(DatePlanCancelRequested event, Emitter<InboxState> emit) async {
    try {
      await _api.cancelDatePlan(event.datePlanId);
      await _load(const InboxLoadRequested(), emit);
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  Future<void> _respondToPlan(DatePlanResponseRequested event, Emitter<InboxState> emit) async {
    try {
      await _api.respondToDatePlan(event.datePlanId, event.response);
      await _load(InboxLoadRequested(), emit);
    } catch (error) {
      emit(state.copyWith(errorMessage: _message(error)));
    }
  }

  String _relativeTime(dynamic raw) {
    final date = DateTime.tryParse((raw ?? '').toString());
    if (date == null) return '';
    final difference = DateTime.now().difference(date.toLocal());
    if (difference.inMinutes < 1) return 'now';
    if (difference.inHours < 1) return '${difference.inMinutes}m';
    if (difference.inDays < 1) return '${difference.inHours}h';
    return '${difference.inDays}d';
  }

  String _message(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'Could not connect to your inbox. Check your connection and try again.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}
