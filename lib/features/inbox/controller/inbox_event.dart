import 'package:equatable/equatable.dart';
import '../model/inbox_models.dart';

sealed class InboxEvent extends Equatable {
  const InboxEvent();
  @override
  List<Object?> get props => [];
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

class ChatMessageSent extends InboxEvent {
  const ChatMessageSent(this.text);
  final String text;
  @override
  List<Object?> get props => [text];
}
