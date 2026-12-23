import 'package:equatable/equatable.dart';
import '../model/inbox_models.dart';

sealed class InboxEvent extends Equatable {
  const InboxEvent();
  @override
  List<Object?> get props => [];
}

class InboxLoadRequested extends InboxEvent {
  const InboxLoadRequested();
}

class InboxTabSelected extends InboxEvent {
  const InboxTabSelected(this.tab);
  final InboxTab tab;
  @override
  List<Object?> get props => [tab];
}

class InboxSearchChanged extends InboxEvent {
  const InboxSearchChanged(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class InboxConversationSelected extends InboxEvent {
  const InboxConversationSelected(this.conversationId);
  final String conversationId;
  @override
  List<Object?> get props => [conversationId];
}

class ChatMessageSent extends InboxEvent {
  const ChatMessageSent(this.conversationId, this.text);
  final String conversationId;
  final String text;
  @override
  List<Object?> get props => [conversationId, text];
}

class InboxRealtimeEventReceived extends InboxEvent {
  const InboxRealtimeEventReceived(this.event);
  final Map<String, dynamic> event;
  @override
  List<Object?> get props => [event];
}
