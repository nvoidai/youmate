import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/avatar_badge.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';
import 'package:youmate/features/inbox/controller/inbox_state.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({
    super.key,
    required this.matchId,
    required this.userId,
    required this.name,
    required this.initial,
    this.variant = 0,
  });
  final int matchId;
  final int userId;
  final String name, initial;
  final int variant;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<InboxBloc>().add(ConversationOpened(widget.matchId));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(children: [
        AvatarBadge(initial: widget.initial, size: 38, variant: widget.variant),
        const SizedBox(width: 10),
        Text(widget.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
      ]),
      actions: [
        PopupMenuButton<String>(
          onSelected: _safetyAction,
          itemBuilder: (_) => const [
            PopupMenuItem(value: 'Block', child: Text('Block')),
            PopupMenuItem(value: 'Report', child: Text('Report')),
            PopupMenuItem(value: 'Unmatch', child: Text('Unmatch')),
          ],
        ),
      ],
    ),
    body: Column(children: [
      Container(
        margin: const EdgeInsets.fromLTRB(16, 2, 16, 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(14)),
        child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(Icons.shield_outlined, color: Color(0xFF5A4300), size: 19),
          SizedBox(width: 9),
          Expanded(child: Text('First meeting? Choose a public place and tell a friend your plan.', style: TextStyle(color: Color(0xFF5A4300), fontSize: 11, height: 1.35, fontWeight: FontWeight.w600))),
        ]),
      ),
      Expanded(
        child: BlocBuilder<InboxBloc, InboxState>(
          builder: (context, state) => ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            children: [
              if (state.isLoading && state.messages.isEmpty)
        const Center(child: CircularProgressIndicator())
      else
      ...state.messages.map((message) => Align(
                alignment: message.isMine ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                  constraints: const BoxConstraints(maxWidth: 290),
                  decoration: BoxDecoration(
                    color: message.isMine ? YouMateColors.blush : Colors.white,
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: Text(message.text, style: const TextStyle(fontSize: 13, height: 1.35)),
                ),
              )),

            ],
          ),
        ),
      ),
      SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
          child: Row(children: [
            Expanded(child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: const InputDecoration(hintText: 'Write a message', contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
            )),
            const SizedBox(width: 8),
            IconButton.filled(
              onPressed: _send,
              style: IconButton.styleFrom(backgroundColor: YouMateColors.primary, foregroundColor: Colors.white),
              icon: const Icon(Icons.send_rounded),
            ),
          ]),
        ),
      ),
    ]),
  );

  void _send() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    context.read<InboxBloc>().add(ChatMessageSent(matchId: widget.matchId, text: text));
    _controller.clear();
  }

  Future<void> _safetyAction(String action) async {
    if (action == 'Unmatch') {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Unmatch this person?'),
          content: const Text('This will close the conversation and remove the match.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Keep match')),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Unmatch')),
          ],
        ),
      );
      if (confirmed == true && mounted) {
        context.read<InboxBloc>().add(UnmatchRequested(widget.matchId));
        Navigator.of(context).pop();
      }
      return;
    }
    context.read<InboxBloc>().add(
      action == 'Block'
          ? InboxBlockUserRequested(widget.userId)
          : InboxReportUserRequested(widget.userId),
    );
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(action == 'Block' ? 'Blocking ${widget.name}...' : 'Submitting report...'),
    ));
  }
}
