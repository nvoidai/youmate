import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import '../controller/inbox_bloc.dart';
import '../controller/inbox_event.dart';
import '../controller/inbox_state.dart';

class BlockedPeoplePage extends StatefulWidget {
  const BlockedPeoplePage({super.key});

  @override
  State<BlockedPeoplePage> createState() => _BlockedPeoplePageState();
}

class _BlockedPeoplePageState extends State<BlockedPeoplePage> {
  @override
  void initState() {
    super.initState();
    context.read<InboxBloc>().add(const BlockedPeopleLoadRequested());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Blocked people')),
    body: BlocBuilder<InboxBloc, InboxState>(
      builder: (context, state) {
        if (state.isLoading && state.blockedUsers.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: YouMateColors.primary));
        }
        if (state.errorMessage != null && state.blockedUsers.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(state.errorMessage!, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<InboxBloc>().add(const BlockedPeopleLoadRequested()),
                    child: const Text('Try again'),
                  ),
                ],
              ),
            ),
          );
        }
        if (state.blockedUsers.isEmpty) {
          return const Center(child: Text('You have not blocked anyone.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.blockedUsers.length,
          separatorBuilder: (_, __) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final person = state.blockedUsers[index];
            final userId = (person['blocked_user_id'] as num).toInt();
            final name = (person['name'] ?? 'YouMate member').toString();
            return Material(
              color: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person_outline_rounded)),
                title: Text(name, style: const TextStyle(fontWeight: FontWeight.w800)),
                trailing: TextButton(
                  onPressed: () => context.read<InboxBloc>().add(UnblockPersonRequested(userId)),
                  child: const Text('Unblock'),
                ),
              ),
            );
          },
        );
      },
    ),
  );
}
