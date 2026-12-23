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
import 'package:youmate/features/inbox/view/notifications_page.dart';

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
                tooltip: 'Notifications',
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const NotificationsPage()),
                ),
                icon: const Icon(Icons.notifications_none_rounded, color: YouMateColors.navy),
              ),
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
            const SectionTitle('Matches'),
            const SizedBox(height: 10),
            SizedBox(
              height: 86,
              child: state.matches.isEmpty
                  ? const Align(alignment: Alignment.centerLeft, child: Text('Your new matches will appear here.', style: TextStyle(color: YouMateColors.muted, fontSize: 12)))
                  : ListView(
                      scrollDirection: Axis.horizontal,
                      children: state.matches.map((match) => Padding(
                        padding: const EdgeInsets.only(right: 15),
                        child: InkWell(
                          onTap: match.conversationId.isEmpty ? null : () {
                            Navigator.of(context).push(MaterialPageRoute(
                              builder: (_) => MessagesPage(
                                name: match.name,
                                initial: match.initial,
                                variant: match.variant,
                                conversationId: match.conversationId,
                                userId: match.userId,
                              ),
                            ));
                          },
                          child: _MatchAvatar(match.name, match.initial, match.variant),
                        ),
                      )).toList(),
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
              child: state.status == InboxStatus.initial || state.status == InboxStatus.loading
                  ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
                  : state.status == InboxStatus.failure
                      ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(state.errorMessage ?? 'Could not load inbox.', textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          ElevatedButton(onPressed: () => context.read<InboxBloc>().add(const InboxLoadRequested()), child: const Text('Retry')),
                        ]))
                      : state.tab == InboxTab.messages
                          ? state.visibleConversations.isEmpty
                              ? const Center(child: Text('No conversations yet.'))
                              : ListView(
                                  children: state.visibleConversations.map((conversation) => _Conversation(
                                    conversationId: conversation.id,
                                    userId: conversation.userId,
                                    name: conversation.name,
                                    initial: conversation.initial,
                                    preview: conversation.preview,
                                    time: conversation.time,
                                    unread: conversation.unread,
                                    variant: conversation.variant,
                                  )).toList(),
                                )
                          : state.datePlans.isEmpty
                              ? const Center(child: Text('No date plans yet.'))
                              : ListView(
                                  children: state.datePlans.map((plan) => _DatePlanRow(
                                    name: plan.participant,
                                    venue: plan.venue,
                                    detail: plan.detail,
                                    status: plan.status,
                                    color: plan.status == 'accepted' ? YouMateColors.greenSoft : const Color(0xFFFFF3D6),
                                  )).toList(),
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
    required this.conversationId, required this.userId,
    required this.name, required this.initial, required this.preview,
    required this.time, this.unread, required this.variant,
  });
  final String conversationId, userId;
  final String name, initial, preview, time;
  final String? unread;
  final int variant;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => MessagesPage(
        name: name,
        initial: initial,
        variant: variant,
        conversationId: conversationId,
        userId: userId,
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
    required this.name, required this.venue, required this.detail,
    required this.status, required this.color,
  });
  final String name, venue, detail, status;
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
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
        child: const Text('Plan', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
      ),
    ]),
  );
}
