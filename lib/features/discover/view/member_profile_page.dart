import 'package:flutter/material.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/youmate_button.dart';
import 'package:youmate/features/discover/model/discovery_profile.dart';

class MemberProfilePage extends StatelessWidget {
  const MemberProfilePage({super.key, required this.profile});
  final DiscoveryProfile profile;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Profile detail'), actions: [PopupMenuButton<String>(onSelected: (value) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value == 'Block' ? 'Profile blocked in this demo.' : 'Report flow will collect details before sending.'))), itemBuilder: (_) => const [PopupMenuItem(value: 'Report', child: Text('Report')), PopupMenuItem(value: 'Block', child: Text('Block'))])]),
        body: ListView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 26), children: [
          Container(height: 260, decoration: BoxDecoration(borderRadius: BorderRadius.circular(26), gradient: const LinearGradient(colors: [Color(0xFF312E81), YouMateColors.primary, YouMateColors.orange], begin: Alignment.topLeft, end: Alignment.bottomRight)), child: Center(child: Text(profile.initial, style: const TextStyle(color: Colors.white70, fontSize: 150, fontWeight: FontWeight.w900)))),
          const SizedBox(height: 16),
          Row(children: [Expanded(child: Text('${profile.name}, ${profile.age}', style: Theme.of(context).textTheme.headlineMedium)), const Icon(Icons.verified_rounded, color: YouMateColors.green)]),
          const SizedBox(height: 5),
          Text('Designer · ${profile.distance} · Photo verified', style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
          const SizedBox(height: 18),
          const Text('About', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 7),
          Text(profile.bio, style: const TextStyle(height: 1.45)),
          const SizedBox(height: 18),
          const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
          const SizedBox(height: 8),
          Wrap(spacing: 7, runSpacing: 7, children: profile.interests.map((interest) => Chip(label: Text(interest), backgroundColor: YouMateColors.blush, side: BorderSide.none, labelStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))).toList()),
          const SizedBox(height: 18),
          const Text('MY IDEAL SUNDAY', style: TextStyle(color: YouMateColors.primary, fontWeight: FontWeight.w800, fontSize: 11, letterSpacing: .7)),
          const SizedBox(height: 6),
          const Text('A slow brunch, then a bookshop crawl.', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)), child: Row(children: [const Icon(Icons.local_cafe_rounded, color: YouMateColors.primary, size: 24), const SizedBox(width: 10), Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Suggested first date', style: TextStyle(fontSize: 11, color: YouMateColors.muted)), Text(profile.firstDateIdea, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13))]))])),
          const SizedBox(height: 18),
          YouMateButton(label: 'Like ${profile.name}', icon: Icons.favorite_rounded, onPressed: () { Navigator.pop(context); ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Like sent to ${profile.name}. A match needs mutual interest.'))); }),
        ]),
      );
}
