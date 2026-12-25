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

class BlockedPeopleLoadRequested extends InboxEvent {
  const BlockedPeopleLoadRequested();
}

class UnblockPersonRequested extends InboxEvent {
  const UnblockPersonRequested(this.userId);
  final int userId;
  @override
  List<Object?> get props => [userId];
}

class UnmatchRequested extends InboxEvent {
  const UnmatchRequested(this.matchId);
  final int matchId;
  @override
  List<Object?> get props => [matchId];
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

class ConversationOpened extends InboxEvent {
  const ConversationOpened(this.matchId);
  final int matchId;
  @override
  List<Object?> get props => [matchId];
}

class ChatMessageSent extends InboxEvent {
  const ChatMessageSent({required this.matchId, required this.text});
  final int matchId;
  final String text;
  @override
  List<Object?> get props => [matchId, text];
}

class InboxBlockUserRequested extends InboxEvent {
  const InboxBlockUserRequested(this.userId);
  final int userId;
  @override
  List<Object?> get props => [userId];
}

class InboxReportUserRequested extends InboxEvent {
  const InboxReportUserRequested(this.userId);
  final int userId;
  @override
  List<Object?> get props => [userId];
}

class DatePlanCancelRequested extends InboxEvent {
  const DatePlanCancelRequested(this.datePlanId);
  final int datePlanId;
  @override
  List<Object?> get props => [datePlanId];
}

class DatePlanResponseRequested extends InboxEvent {
  const DatePlanResponseRequested({required this.datePlanId, required this.response});
  final int datePlanId;
  final String response;
  @override
  List<Object?> get props => [datePlanId, response];
}
