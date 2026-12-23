import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'package:youmate/core/theme/app_theme.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await context.read<YouMateApi>().get(
        '/youmate/v1/me/notifications',
        queryParameters: {'limit': 50},
      );
      final items = data is Map ? data['items'] : null;
      if (!mounted) return;
      setState(() {
        _items = items is List
            ? items.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
            : [];
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() { _error = YouMateApi.errorMessage(error); _loading = false; });
    }
  }

  Future<void> _markRead(String id) async {
    try {
      await context.read<YouMateApi>().patch('/youmate/v1/me/notifications/$id/read');
      if (!mounted) return;
      setState(() {
        _items = _items.map((item) {
          if (item['notification_id']?.toString() == id) {
            return {...item, 'read_at': DateTime.now().toIso8601String()};
          }
          return item;
        }).toList();
      });
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  Future<void> _markAllRead() async {
    try {
      await context.read<YouMateApi>().post('/youmate/v1/me/notifications/read-all');
      await _load();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
          title: const Text('Notifications'),
          actions: [
            TextButton(onPressed: _markAllRead, child: const Text('Mark all read')),
          ],
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
            : _error != null
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
                : _items.isEmpty
                    ? const Center(child: Text('You are all caught up.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final id = (item['notification_id'] ?? '').toString();
                          final isRead = item['read_at'] != null;
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: isRead ? YouMateColors.border : YouMateColors.primary.withValues(alpha: .24)),
                            ),
                            child: ListTile(
                              leading: Icon(
                                isRead ? Icons.notifications_none_rounded : Icons.notifications_active_rounded,
                                color: isRead ? YouMateColors.muted : YouMateColors.primary,
                              ),
                              title: Text((item['title'] ?? 'YouMate notification').toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text((item['body'] ?? '').toString(), style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
                              trailing: isRead ? null : IconButton(
                                tooltip: 'Mark as read',
                                onPressed: id.isEmpty ? null : () => _markRead(id),
                                icon: const Icon(Icons.check_circle_outline_rounded),
                              ),
                            ),
                          );
                        },
                      ),
      );
}
