import 'package:intl/intl.dart';

enum InboxTab { messages, datePlans }

class InboxConversation {
  const InboxConversation({
    required this.id,
    required this.userId,
    required this.name,
    required this.initial,
    required this.preview,
    required this.time,
    required this.variant,
    this.unread,
  });

  final String id;
  final String userId;
  final String name;
  final String initial;
  final String preview;
  final String time;
  final int variant;
  final String? unread;

  factory InboxConversation.fromJson(Map<String, dynamic> json, int index) {
    final name = (json['display_name'] ?? 'YouMate member').toString();
    final lastMessage = (json['last_message'] ?? '').toString();
    final unreadCount = (json['unread_count'] as num?)?.toInt() ?? 0;
    return InboxConversation(
      id: (json['conversation_id'] ?? '').toString(),
      userId: (json['user_id'] ?? '').toString(),
      name: name,
      initial: name.isEmpty ? 'Y' : name.substring(0, 1).toUpperCase(),
      preview: lastMessage,
      time: _timeLabel(json['last_message_at']),
      variant: index % 4,
      unread: unreadCount > 0 ? unreadCount.toString() : null,
    );
  }
}

class MatchMember {
  const MatchMember({
    required this.userId,
    required this.name,
    required this.initial,
    required this.conversationId,
    required this.variant,
  });

  final String userId;
  final String name;
  final String initial;
  final String conversationId;
  final int variant;

  factory MatchMember.fromJson(Map<String, dynamic> json, int index) {
    final name = (json['display_name'] ?? 'YouMate member').toString();
    return MatchMember(
      userId: (json['user_id'] ?? '').toString(),
      name: name,
      initial: name.isEmpty ? 'Y' : name.substring(0, 1).toUpperCase(),
      conversationId: (json['conversation_id'] ?? '').toString(),
      variant: index % 4,
    );
  }
}

class DatePlanSummary {
  const DatePlanSummary({
    required this.id,
    required this.venue,
    required this.participant,
    required this.detail,
    required this.status,
  });

  final String id;
  final String venue;
  final String participant;
  final String detail;
  final String status;

  factory DatePlanSummary.fromJson(Map<String, dynamic> json) {
    final startsAt = DateTime.tryParse((json['starts_at'] ?? '').toString());
    final detail = startsAt == null
        ? 'Draft · No date selected'
        : DateFormat('EEE · d MMM · h:mm a').format(startsAt.toLocal());
    return DatePlanSummary(
      id: (json['plan_id'] ?? '').toString(),
      venue: (json['place_name'] ?? json['activity_title'] ?? 'Date plan').toString(),
      participant: 'Your match',
      detail: detail,
      status: (json['status'] ?? 'draft').toString(),
    );
  }
}

class ChatMessage {
  const ChatMessage({
    required this.text,
    required this.isMine,
    this.id,
    this.createdAt,
  });

  final String text;
  final bool isMine;
  final String? id;
  final DateTime? createdAt;

  factory ChatMessage.fromJson(Map<String, dynamic> json, String accountId) {
    return ChatMessage(
      id: json['message_id']?.toString(),
      text: (json['body'] ?? '').toString(),
      isMine: (json['sender_account_id'] ?? json['sender_id'] ?? '').toString() == accountId,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()),
    );
  }
}

String _timeLabel(dynamic raw) {
  final date = DateTime.tryParse((raw ?? '').toString());
  if (date == null) return '';
  final minutes = DateTime.now().difference(date.toLocal()).inMinutes;
  if (minutes < 1) return 'now';
  if (minutes < 60) return '${minutes}m';
  if (minutes < 1440) return '${(minutes / 60).floor()}h';
  return DateFormat('EEE').format(date.toLocal());
}
