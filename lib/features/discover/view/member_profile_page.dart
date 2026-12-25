import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/youmate_button.dart';
import 'package:youmate/features/discover/controller/discover_bloc.dart';
import 'package:youmate/features/discover/controller/discover_event.dart';
import 'package:youmate/features/discover/model/discovery_profile.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';

class MemberProfilePage extends StatefulWidget {
  const MemberProfilePage({super.key, required this.profile});

  final DiscoveryProfile profile;

  @override
  State<MemberProfilePage> createState() => _MemberProfilePageState();
}

class _MemberProfilePageState extends State<MemberProfilePage> {
  late final Future<Map<String, dynamic>> _profileFuture;

  @override
  void initState() {
    super.initState();
    _profileFuture = context.read<YouMateApi>().getPublicProfile(widget.profile.userId);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<Map<String, dynamic>>(
    future: _profileFuture,
    builder: (context, snapshot) {
      final data = snapshot.data ?? const <String, dynamic>{};
      final name = (data['name'] ?? widget.profile.name).toString();
      final headline = (data['headline'] ?? '').toString();
      final occupation = (data['occupation'] ?? '').toString();
      final about = (data['about_me'] ?? widget.profile.bio).toString();
      final city = (data['city'] ?? widget.profile.city ?? '').toString();
      final interests = data['interests'] is List
          ? (data['interests'] as List).map((item) => item.toString()).toList()
          : widget.profile.interests;
      String? photoUrl = widget.profile.photoUrl;
      final photos = data['photos'];
      if (photos is List && photos.isNotEmpty) {
        final primary = photos.cast<Map>().where((photo) => photo['is_primary'] == true).toList();
        final selected = primary.isNotEmpty ? primary.first : photos.first;
        photoUrl = (selected['photo_url'] ?? photoUrl)?.toString();
      }
      final dob = DateTime.tryParse((data['dob'] ?? '').toString());
      final age = dob == null ? widget.profile.age : _age(dob);

      return Scaffold(
        appBar: AppBar(
          title: const Text('Profile detail'),
          actions: [
            PopupMenuButton<String>(
              onSelected: (value) {
                context.read<InboxBloc>().add(
                  value == 'Block'
                      ? InboxBlockUserRequested(widget.profile.userId)
                      : InboxReportUserRequested(widget.profile.userId),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(value == 'Block' ? 'Blocking $name...' : 'Submitting report...')),
                );
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'Report', child: Text('Report')),
                PopupMenuItem(value: 'Block', child: Text('Block')),
              ],
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
          children: [
            Container(
              height: 260,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(26),
                gradient: const LinearGradient(
                  colors: [Color(0xFF312E81), YouMateColors.primary, YouMateColors.orange],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: photoUrl == null || photoUrl.isEmpty
                  ? Center(child: Text(widget.profile.initial, style: const TextStyle(color: Colors.white70, fontSize: 150, fontWeight: FontWeight.w900)))
                  : Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(child: Text(widget.profile.initial, style: const TextStyle(color: Colors.white70, fontSize: 150, fontWeight: FontWeight.w900))),
                    ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: Text('$name, $age', style: Theme.of(context).textTheme.headlineMedium)),
                const Icon(Icons.verified_rounded, color: YouMateColors.green),
              ],
            ),
            const SizedBox(height: 5),
            Text(
              [occupation.isNotEmpty ? occupation : headline, city, widget.profile.distance]
                  .where((value) => value.isNotEmpty)
                  .join(' · '),
              style: const TextStyle(color: YouMateColors.muted, fontSize: 12),
            ),
            if (snapshot.connectionState == ConnectionState.waiting) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(minHeight: 2),
            ],
            if (snapshot.hasError) ...[
              const SizedBox(height: 8),
              const Text('Some profile details could not be loaded. Showing discovery information.', style: TextStyle(color: YouMateColors.muted, fontSize: 11)),
            ],
            const SizedBox(height: 18),
            const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
            const SizedBox(height: 7),
            Text(about, style: const TextStyle(height: 1.45)),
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
    },
  );

  int _age(DateTime dob) {
    final now = DateTime.now();
    var years = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) years--;
    return years;
  }
}
