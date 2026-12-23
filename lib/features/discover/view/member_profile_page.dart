import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/youmate_button.dart';
import 'package:youmate/features/discover/controller/discover_bloc.dart';
import 'package:youmate/features/discover/controller/discover_event.dart';
import 'package:youmate/features/discover/model/discovery_profile.dart';

class MemberProfilePage extends StatefulWidget {
  const MemberProfilePage({super.key, required this.profile});
  final DiscoveryProfile profile;

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  Map<String, dynamic> _details = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    try {
      final data = await context.read<YouMateApi>().get(
        '/youmate/v1/discovery/profiles/${widget.profile.id}',
      );
      if (!mounted) return;
      setState(() {
        _details = data is Map ? Map<String, dynamic>.from(data) : {};
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  Future<void> _safetyAction(String action) async {
    try {
      if (action == 'Block') {
        await context.read<YouMateApi>().post(
          '/youmate/v1/users/${widget.profile.id}/block',
          data: {'source': 'profile'},
        );
      } else {
        await context.read<YouMateApi>().post('/youmate/v1/reports', data: {
          'target_user_id': widget.profile.id,
          'category': 'other',
          'description': 'Reported from a member profile.',
          'source': 'profile',
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(action == 'Block' ? 'Member blocked.' : 'Report submitted.'),
        ));
        if (action == 'Block') Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = _details['photos'];
    final firstPhoto = photos is List && photos.isNotEmpty && photos.first is Map
        ? (photos.first as Map)['image_url']?.toString()
        : widget.profile.imageUrl;
    final interests = _details['interests'] is List
        ? (_details['interests'] as List).map((item) {
            if (item is Map) return (item['name'] ?? item['slug'] ?? '').toString();
            return item.toString();
          }).where((item) => item.isNotEmpty).toList()
        : widget.profile.interests;
    final name = (_details['display_name'] ?? widget.profile.name).toString();
    final bio = (_details['bio'] ?? widget.profile.bio).toString();
    final occupation = (_details['occupation'] ?? widget.profile.occupation ?? 'YouMate member').toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile detail'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _safetyAction,
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'Report', child: Text('Report')),
              PopupMenuItem(value: 'Block', child: Text('Block')),
            ],
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
              children: [
                Container(
                  height: 260,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF312E81), YouMateColors.primary, YouMateColors.orange],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: firstPhoto == null || firstPhoto.isEmpty
                      ? Center(child: Text(widget.profile.initial, style: const TextStyle(color: Colors.white70, fontSize: 150, fontWeight: FontWeight.w900)))
                      : Image.network(firstPhoto, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Center(
                          child: Text(widget.profile.initial, style: const TextStyle(color: Colors.white70, fontSize: 150, fontWeight: FontWeight.w900)),
                        )),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: Text('$name, ${widget.profile.age}', style: Theme.of(context).textTheme.headlineMedium)),
                  const Icon(Icons.verified_rounded, color: YouMateColors.green),
                ]),
                const SizedBox(height: 5),
                Text('$occupation · ${widget.profile.distance}', style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
                const SizedBox(height: 18),
                const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 7),
                Text(bio, style: const TextStyle(height: 1.45)),
                const SizedBox(height: 18),
                const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: interests.map((interest) => Chip(
                    label: Text(interest),
                    backgroundColor: YouMateColors.blush,
                    side: BorderSide.none,
                    labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                  )).toList(),
                ),
                const SizedBox(height: 18),
                YouMateButton(
                  label: 'Like $name',
                  icon: Icons.favorite_rounded,
                  onPressed: () {
                    context.read<DiscoverBloc>().add(const DiscoverLikePressed());
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
    );
  }
}
