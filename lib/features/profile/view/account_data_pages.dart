import 'package:flutter/material.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'package:youmate/core/theme/app_theme.dart';

class SavedItemsPage extends StatefulWidget {
  const SavedItemsPage({super.key, required this.gifts});
  final bool gifts;

  @override
  State<SavedItemsPage> createState() => _SavedItemsPageState();
}

class _SavedItemsPageState extends State<SavedItemsPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  String get _path => widget.gifts
      ? '/youmate/v1/me/saved-gifts'
      : '/youmate/v1/me/saved-places';

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await context.read<YouMateApi>().get(_path);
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

  Future<void> _remove(Map<String, dynamic> item) async {
    final id = (widget.gifts ? item['id'] : item['place_id'])?.toString();
    if (id == null || id.isEmpty) return;
    try {
      final path = widget.gifts
          ? '/youmate/v1/me/saved-gifts/$id'
          : '/youmate/v1/me/saved-places/${Uri.encodeComponent(id)}';
      await context.read<YouMateApi>().delete(path);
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
        appBar: AppBar(title: Text(widget.gifts ? 'Saved gifts' : 'Saved places')),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
            : _error != null
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
                : _items.isEmpty
                    ? Center(child: Text(widget.gifts ? 'No saved gifts yet.' : 'No saved places yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(18),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final title = (widget.gifts
                                  ? item['name']
                                  : item['place_name'] ?? item['place_id'] ?? 'Saved place')
                              .toString();
                          final subtitle = widget.gifts
                              ? '${item['merchant_name'] ?? ''} · ${item['currency'] ?? ''} ${item['price_minor'] ?? ''}'
                              : 'Saved date-friendly place';
                          return Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              leading: Icon(widget.gifts ? Icons.card_giftcard_rounded : Icons.place_rounded, color: YouMateColors.primary),
                              title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text(subtitle, style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
                              trailing: IconButton(
                                tooltip: 'Remove',
                                onPressed: () => _remove(item),
                                icon: const Icon(Icons.bookmark_remove_outlined),
                              ),
                            ),
                          );
                        },
                      ),
      );
}

class SavedDatePlansPage extends StatefulWidget {
  const SavedDatePlansPage({super.key});

  @override
  State<SavedDatePlansPage> createState() => _SavedDatePlansPageState();
}

class _SavedDatePlansPageState extends State<SavedDatePlansPage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await context.read<YouMateApi>().get('/youmate/v1/date-plans');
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

  Future<void> _cancel(String planId) async {
    try {
      await context.read<YouMateApi>().post('/youmate/v1/date-plans/$planId/cancel');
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
        appBar: AppBar(title: const Text('Date plans')),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
            : _error != null
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
                : _items.isEmpty
                    ? const Center(child: Text('No date plans yet.'))
                    : ListView.separated(
                        padding: const EdgeInsets.all(18),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final planId = item['plan_id']?.toString() ?? '';
                          final venue = (item['place_name'] ?? item['activity_title'] ?? 'Date plan').toString();
                          final status = (item['status'] ?? 'draft').toString();
                          final starts = DateTime.tryParse((item['starts_at'] ?? '').toString());
                          final detail = starts == null ? 'Date not selected' : starts.toLocal().toString();
                          final canCancel = {'draft', 'pending', 'proposed', 'accepted'}.contains(status);
                          return Container(
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              leading: const Icon(Icons.event_available_rounded, color: YouMateColors.primary),
                              title: Text(venue, style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text('$detail · $status', style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
                              trailing: canCancel
                                  ? IconButton(
                                      tooltip: 'Cancel plan',
                                      onPressed: planId.isEmpty ? null : () => _cancel(planId),
                                      icon: const Icon(Icons.close_rounded),
                                    )
                                  : null,
                            ),
                          );
                        },
                      ),
      );
}

class BlockedPeoplePage extends StatefulWidget {
  const BlockedPeoplePage({super.key});

  @override
  State<BlockedPeoplePage> createState() => _BlockedPeoplePageState();
}

class _BlockedPeoplePageState extends State<BlockedPeoplePage> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      final data = await context.read<YouMateApi>().get('/youmate/v1/me/blocked-users');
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

  Future<void> _unblock(String userId) async {
    try {
      await context.read<YouMateApi>().delete('/youmate/v1/me/blocked-users/$userId');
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
        appBar: AppBar(title: const Text('Blocked people')),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
            : _error != null
                ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
                : _items.isEmpty
                    ? const Center(child: Text('You have not blocked anyone.'))
                    : ListView.builder(
                        padding: const EdgeInsets.all(18),
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          final id = (item['user_id'] ?? '').toString();
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                            child: ListTile(
                              leading: const Icon(Icons.block_rounded, color: YouMateColors.primary),
                              title: Text((item['display_name'] ?? 'YouMate member').toString()),
                              trailing: TextButton(onPressed: id.isEmpty ? null : () => _unblock(id), child: const Text('Unblock')),
                            ),
                          );
                        },
                      ),
      );
}
