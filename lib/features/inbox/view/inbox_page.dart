import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/avatar_badge.dart';
import 'package:youmate/core/widgets/section_title.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';
import 'package:youmate/features/inbox/controller/inbox_state.dart';
import 'package:youmate/features/inbox/model/inbox_models.dart';
import 'package:youmate/features/inbox/view/messages_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<InboxBloc, InboxState>(
    builder: (context, state) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Expanded(child: Text('Inbox', style: Theme.of(context).textTheme.headlineMedium)),
              IconButton(
                tooltip: 'Refresh inbox',
                onPressed: () => context.read<InboxBloc>().add(const InboxLoadRequested()),
                icon: const Icon(Icons.refresh_rounded, color: YouMateColors.navy),
              ),
            ]),
            const SizedBox(height: 6),
            TextField(
              onChanged: (value) => context.read<InboxBloc>().add(InboxSearchChanged(value)),
              decoration: const InputDecoration(hintText: 'Search conversations', prefixIcon: Icon(Icons.search_rounded)),
            ),
            const SizedBox(height: 17),
            const SectionTitle('Your matches'),
            const SizedBox(height: 10),
            SizedBox(
              height: 86,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: state.conversations
                    .map((match) => Padding(
                      padding: const EdgeInsets.only(right: 15),
                      child: _MatchAvatar(match.name, match.initial, match.variant),
                    ))
                    .toList(),
              ),
            ),
            const SizedBox(height: 12),
            Row(children: [
              _InboxToggle(
                label: 'Messages',
                selected: state.tab == InboxTab.messages,
                onTap: () => context.read<InboxBloc>().add(const InboxTabSelected(InboxTab.messages)),
              ),
              const SizedBox(width: 8),
              _InboxToggle(
                label: 'Date plans',
                selected: state.tab == InboxTab.datePlans,
                onTap: () => context.read<InboxBloc>().add(const InboxTabSelected(InboxTab.datePlans)),
              ),
            ]),
            const SizedBox(height: 12),
            Expanded(
              child: state.tab == InboxTab.messages
                  ? ListView(
                      children: state.visibleConversations.map((conversation) => _Conversation(
                        matchId: conversation.matchId,
                        userId: conversation.userId,
                        name: conversation.name,
                        initial: conversation.initial,
                        preview: conversation.preview,
                        time: conversation.time,
                        unread: conversation.unread,
                        variant: conversation.variant,
                      )).toList(),
                    )
                  : ListView(
                      children: state.datePlans.map((plan) {
                        final scheduled = DateTime.tryParse((plan['scheduled_at'] ?? '').toString())?.toLocal();
                        final name = (plan['invited_user_name'] ?? plan['created_by_name'] ?? 'Your match').toString();
                        final venue = (plan['place_name'] ?? plan['title'] ?? 'Date plan').toString();
                        final detail = scheduled == null
                            ? 'Time not set'
                            : '${scheduled.day}/${scheduled.month}/${scheduled.year} · ${scheduled.hour.toString().padLeft(2, '0')}:${scheduled.minute.toString().padLeft(2, '0')}';
                        final status = (plan['status'] ?? 'PENDING').toString();
                        return _DatePlanRow(
                          datePlanId: (plan['id'] as num).toInt(),
                          name: name,
                          venue: venue,
                          detail: detail,
                          status: status,
                          canRespond: (plan['invited_user_id'] as num?)?.toInt() == state.currentUserId,
                          color: status == 'ACCEPTED' ? YouMateColors.greenSoft : const Color(0xFFFFF3D6),
                        );
                      }).toList(),
                    ),

            ),
          ],
        ),
      ),
    ),
  );
}

class _MatchAvatar extends StatelessWidget {
  const _MatchAvatar(this.name, this.initial, this.variant);
  final String name, initial;
  final int variant;

  @override
  Widget build(BuildContext context) => Column(children: [
    Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: YouMateColors.primary, width: 1.5)),
      child: AvatarBadge(initial: initial, size: 55, variant: variant),
    ),
    const SizedBox(height: 5),
    Text(name, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
  ]);
}

class _InboxToggle extends StatelessWidget {
  const _InboxToggle({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(99),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: BoxDecoration(color: selected ? YouMateColors.navy : Colors.white, borderRadius: BorderRadius.circular(99)),
      child: Text(label, style: TextStyle(color: selected ? Colors.white : YouMateColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
    ),
  );
}

class _Conversation extends StatelessWidget {
  const _Conversation({
    required this.matchId,
    required this.userId,
    required this.name, required this.initial, required this.preview,
    required this.time, this.unread, required this.variant,
  });
  final int matchId, userId;
  final String name, initial, preview, time;
  final String? unread;
  final int variant;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MessagesPage(
        matchId: matchId,
        userId: userId,
        name: name,
        initial: initial,
        variant: variant,
      ),
    )),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(children: [
        AvatarBadge(initial: initial, size: 54, variant: variant),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
            const SizedBox(height: 4),
            Text(preview, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
          ],
        )),
        const SizedBox(width: 8),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(time, style: const TextStyle(color: YouMateColors.muted, fontSize: 10)),
          if (unread != null) ...[
            const SizedBox(height: 6),
            Container(
              width: 20,
              height: 20,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: YouMateColors.primary, shape: BoxShape.circle),
              child: Text(unread!, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
            ),
          ],
        ]),
      ]),
    ),
  );
}

class _DatePlanRow extends StatelessWidget {
  const _DatePlanRow({
    required this.datePlanId,
    required this.name, required this.venue, required this.detail,
    required this.status, required this.canRespond, required this.color,
  });
  final int datePlanId;
  final String name, venue, detail, status;
  final bool canRespond;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      const Icon(Icons.event_available_rounded, color: YouMateColors.primary, size: 25),
      const SizedBox(width: 12),
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$venue · with $name', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 4),
          Text(detail, style: const TextStyle(color: YouMateColors.muted, fontSize: 11)),
          const SizedBox(height: 6),
          Text(status, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: YouMateColors.navy)),
        ],
      )),
      if (status != 'CANCELLED' && status != 'DECLINED')
        PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'CANCEL') {
              context.read<InboxBloc>().add(DatePlanCancelRequested(datePlanId));
            } else {
              context.read<InboxBloc>().add(
                DatePlanResponseRequested(datePlanId: datePlanId, response: value),
              );
            }
          },
          itemBuilder: (_) => [
            if (status == 'PENDING' && canRespond) ...[
              const PopupMenuItem(value: 'ACCEPTED', child: Text('Accept')),
              const PopupMenuItem(value: 'DECLINED', child: Text('Decline')),
            ],
            const PopupMenuItem(value: 'CANCEL', child: Text('Cancel plan')),
          ],
        )
      else
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
          child: Text(status, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
        ),
    ]),
  );
}
