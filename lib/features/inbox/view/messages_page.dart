import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/avatar_badge.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';
import 'package:youmate/features/inbox/controller/inbox_state.dart';

class MessagesPage extends StatefulWidget {
  const MessagesPage({super.key, required this.name, required this.initial, this.variant = 0});
  final String name, initial;
  final int variant;

  @override
  State<MessagesPage> createState() => _MessagesPageState();
}

class _MessagesPageState extends State<MessagesPage> {
  final _controller = TextEditingController();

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
              Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: YouMateColors.border)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Row(children: [
                    Icon(Icons.event_available_rounded, color: YouMateColors.primary),
                    SizedBox(width: 8),
                    Text('Date plan', style: TextStyle(fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 9),
                  const Text('Brew Lane Café · Sunday, 5 PM', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  const Text('Not confirmed until the venue replies.', style: TextStyle(fontSize: 11, color: YouMateColors.muted)),
                  const SizedBox(height: 12),
                  Row(children: [
                    Expanded(child: OutlinedButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Date plan editing is ready for backend connection.'))),
                      child: const Text('Edit'),
                    )),
                    const SizedBox(width: 8),
                    Expanded(child: ElevatedButton(
                      onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Plan sent. Waiting for confirmation.'))),
                      child: const Text('Send plan'),
                    )),
                  ]),
                ]),
              ),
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
    context.read<InboxBloc>().add(ChatMessageSent(text));
    _controller.clear();
  }

  void _safetyAction(String action) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(action == 'Block'
          ? '${widget.name} has been blocked in this demo.'
          : 'Report flow will collect details before sending.'),
    ));
  }
}
