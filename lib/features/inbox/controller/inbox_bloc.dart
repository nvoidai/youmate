import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/youmate_api.dart';
import '../../../core/network/youmate_realtime.dart';
import '../model/inbox_models.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

class InboxBloc extends Bloc<InboxEvent, InboxState> {
  InboxBloc({required YouMateApi api, YouMateRealtime? realtime})
      : _api = api,
        _realtime = realtime ?? YouMateRealtime(),
        super(const InboxState()) {
    _realtimeSubscription = _realtime.events.listen(
      (event) => add(InboxRealtimeEventReceived(event)),
    );
    on<InboxLoadRequested>(_load);
    on<InboxTabSelected>((event, emit) => emit(state.copyWith(tab: event.tab)));
    on<InboxSearchChanged>((event, emit) => emit(state.copyWith(searchQuery: event.query)));
    on<InboxConversationSelected>(_loadMessages);
    on<ChatMessageSent>(_sendMessage);
    on<InboxRealtimeEventReceived>(_handleRealtimeEvent);
  }

  final YouMateApi _api;
  final YouMateRealtime _realtime;
  late final StreamSubscription<Map<String, dynamic>> _realtimeSubscription;
  String _accountId = '';

  Future<void> _load(InboxLoadRequested event, Emitter<InboxState> emit) async {
    emit(state.copyWith(status: InboxStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _api.get('/youmate/v1/me'),
        _api.get('/youmate/v1/conversations'),
        _api.get('/youmate/v1/matches'),
        _api.get('/youmate/v1/date-plans'),
      ]);
      final me = results[0] is Map ? results[0] as Map : const {};
      _accountId = (me['account_id'] ?? me['id'] ?? '').toString();
      final conversationsData = results[1] is Map ? results[1]['items'] : null;
      final matchesData = results[2] is Map ? results[2]['items'] : null;
      final plansData = results[3] is Map ? results[3]['items'] : null;
      final accessToken = ApiSession.accessToken;
      if (accessToken != null) unawaited(_connectRealtime(accessToken));
      emit(state.copyWith(
        conversations: conversationsData is List
            ? conversationsData.whereType<Map>().toList().asMap().entries.map((entry) =>
                InboxConversation.fromJson(Map<String, dynamic>.from(entry.value), entry.key)).toList()
            : const [],
        matches: matchesData is List
            ? matchesData.whereType<Map>().toList().asMap().entries.map((entry) =>
                MatchMember.fromJson(Map<String, dynamic>.from(entry.value), entry.key)).toList()
            : const [],
        datePlans: plansData is List
            ? plansData.whereType<Map>().map((item) =>
                DatePlanSummary.fromJson(Map<String, dynamic>.from(item))).toList()
            : const [],
        status: InboxStatus.loaded,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: InboxStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _loadMessages(
    InboxConversationSelected event,
    Emitter<InboxState> emit,
  ) async {
    emit(state.copyWith(
      currentConversationId: event.conversationId,
      messageStatus: InboxStatus.loading,
      messages: const [],
      clearError: true,
    ));
    try {
      final data = await _api.get(
        '/youmate/v1/conversations/${event.conversationId}/messages',
        queryParameters: {'limit': 50},
      );
      final items = data is Map ? data['items'] : null;
      final messages = items is List
          ? items.whereType<Map>().map((item) =>
              ChatMessage.fromJson(Map<String, dynamic>.from(item), _accountId)).toList()
          : <ChatMessage>[];
      emit(state.copyWith(messages: messages, messageStatus: InboxStatus.loaded, clearError: true));
      await _api.post(
        '/youmate/v1/conversations/${event.conversationId}/read',
        data: messages.isEmpty ? {} : {'last_read_message_id': messages.last.id},
      );
    } catch (error) {
      emit(state.copyWith(
        messageStatus: InboxStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _sendMessage(
    ChatMessageSent event,
    Emitter<InboxState> emit,
  ) async {
    final text = event.text.trim();
    if (text.isEmpty) return;
    try {
      final data = await _api.post(
        '/youmate/v1/conversations/${event.conversationId}/messages',
        data: {'client_message_id': newClientUuid(), 'text': text, 'type': 'text'},
      );
      final json = data is Map ? Map<String, dynamic>.from(data) : <String, dynamic>{};
      json['sender_account_id'] = _accountId;
      json.putIfAbsent('body', () => text);
      json.putIfAbsent('created_at', () => DateTime.now().toIso8601String());
      final message = ChatMessage.fromJson(json, _accountId);
      emit(state.copyWith(
        messages: [...state.messages, message],
        messageStatus: InboxStatus.loaded,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        messageStatus: InboxStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _connectRealtime(String token) async {
    try {
      await _realtime.connect(token);
    } catch (_) {
      // REST history remains available when the realtime connection is offline.
    }
  }

  void _handleRealtimeEvent(
    InboxRealtimeEventReceived event,
    Emitter<InboxState> emit,
  ) {
    final type = event.event['type']?.toString();
    final data = event.event['data'];
    if (data is! Map) return;
    if (type == 'match.created' || type == 'date_plan.updated') {
      add(const InboxLoadRequested());
      return;
    }
    if (type == 'message.new') {
      final conversationId = data['conversation_id']?.toString() ?? '';
      if (conversationId != state.currentConversationId) {
        add(const InboxLoadRequested());
        return;
      }
      final message = ChatMessage.fromJson(
        Map<String, dynamic>.from(data),
        _accountId,
      );
      if (state.messages.any((item) => item.id == message.id)) return;
      emit(state.copyWith(
        messages: [...state.messages, message],
        messageStatus: InboxStatus.loaded,
        clearError: true,
      ));
    }
  }

  @override
  Future<void> close() async {
    await _realtimeSubscription.cancel();
    await _realtime.dispose();
    return super.close();
  }
}
