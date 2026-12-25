import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/section_title.dart';
import 'package:youmate/app/controller/app_navigation_bloc.dart';
import 'package:youmate/app/controller/app_navigation_event.dart';
import 'package:youmate/features/discover/controller/discover_bloc.dart';
import 'package:youmate/features/discover/controller/discover_event.dart';
import 'package:youmate/features/discover/controller/discover_state.dart';
import 'package:youmate/features/profile/view/profile_page.dart';
import 'member_profile_page.dart';

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<DiscoverBloc, DiscoverState>(
    listenWhen: (previous, current) => previous.errorMessage != current.errorMessage,
    listener: (context, state) {
      if (state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      }
    },
    child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text('YouMate', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: YouMateColors.primary)),
                  const Spacer(),
                  _headerChip(Icons.nightlight_round, 'Tonight'),
                  const SizedBox(width: 4),
                  IconButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ProfilePage())), icon: const Icon(Icons.person_outline_rounded, color: YouMateColors.navy)),
                  IconButton.filledTonal(
                    onPressed: () => _showFilters(context),
                    style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: YouMateColors.navy),
                    icon: const Icon(Icons.tune_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(children: [
                const Icon(Icons.verified_rounded, color: YouMateColors.green, size: 16),
                const SizedBox(width: 6),
                Text('Real profiles. Better connections.', style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                Text('18+ only', style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 14),
              Expanded(
                child: BlocBuilder<DiscoverBloc, DiscoverState>(
                  builder: (context, state) {
                    final profile = state.current;
                    if (profile == null) {
                      if (state.isLoading) {
                        return const Center(child: CircularProgressIndicator(color: YouMateColors.primary));
                      }
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              state.errorMessage == null
                                  ? 'No profiles available right now.'
                                  : 'Could not load profiles.',
                              style: const TextStyle(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => context.read<DiscoverBloc>().add(const DiscoverLoadRequested()),
                              icon: const Icon(Icons.refresh_rounded),
                              label: const Text('Refresh'),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(30),
                            onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => MemberProfilePage(profile: profile))),
                            child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(30),
                              gradient: const LinearGradient(colors: [Color(0xFF312E81), YouMateColors.primary, YouMateColors.orange], begin: Alignment.topLeft, end: Alignment.bottomRight),
                              boxShadow: [BoxShadow(color: YouMateColors.navy.withValues(alpha: .18), blurRadius: 26, offset: const Offset(0, 12))],
                            ),
                            child: Stack(
                              children: [
                                if (profile.photoUrl != null && profile.photoUrl!.isNotEmpty)
                                  Positioned.fill(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(30),
                                      child: Image.network(
                                        profile.photoUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                                      ),
                                    ),
                                  ),
                                Positioned(top: 18, left: 16, child: _glassLabel(Icons.person, 'YouMate member')),
                                Positioned(top: 18, right: 16, child: _glassLabel(Icons.near_me, profile.distance)),
                                Positioned(top: 100, left: 0, right: 0, child: Center(child: Opacity(opacity: .18, child: Text(profile.initial, style: const TextStyle(color: Colors.white, fontSize: 180, fontWeight: FontWeight.w900))))),
                                Positioned(left: 0, right: 0, bottom: 0, child: Container(
                                  padding: const EdgeInsets.fromLTRB(20, 46, 20, 20),
                                  decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE6201025)]), borderRadius: BorderRadius.vertical(bottom: Radius.circular(30))),
                                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text('${profile.name}, ${profile.age}', style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 9),
                                    Text(profile.bio, style: const TextStyle(color: Colors.white, height: 1.35)),
                                    const SizedBox(height: 12),
                                    Wrap(spacing: 7, runSpacing: 7, children: profile.interests.map((e) => _glassLabel(null, e)).toList()),
                                    const SizedBox(height: 14),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(color: Colors.white.withValues(alpha: .15), borderRadius: BorderRadius.circular(14)),
                                      child: Row(children: [const Icon(Icons.local_cafe_rounded, color: Colors.white, size: 18), const SizedBox(width: 8), Expanded(child: Text('First date idea: ${profile.firstDateIdea}', style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600))) ]),
                                    ),
                                  ]),
                                )),
                              ],
                            ),
                          ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                          _actionCircle(context, Icons.close_rounded, 'Pass', () => context.read<DiscoverBloc>().add(const DiscoverPassPressed())),
                          const SizedBox(width: 22),
                          _actionCircle(context, Icons.favorite_rounded, 'Like', () => _like(context), primary: true),
                          const SizedBox(width: 22),
                          _actionCircle(context, Icons.auto_awesome_rounded, 'Plan date', () => context.read<AppNavigationBloc>().add(const AppNavigationSelected(2))),
                        ]),
                        const SizedBox(height: 8),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
  );

  Widget _headerChip(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(99), border: Border.all(color: YouMateColors.border)),
        child: Row(children: [Icon(icon, size: 15, color: YouMateColors.navy), const SizedBox(width: 5), Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))]),
      );

  Widget _glassLabel(IconData? icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(color: Colors.white.withValues(alpha: .2), borderRadius: BorderRadius.circular(99)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [if (icon != null) ...[Icon(icon, color: Colors.white, size: 14), const SizedBox(width: 5)], Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))]),
      );

  Widget _actionCircle(BuildContext context, IconData icon, String label, VoidCallback onTap, {bool primary = false}) => Column(children: [
        Material(
          color: primary ? YouMateColors.primary : Colors.white,
          shape: const CircleBorder(),
          elevation: 3,
          child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: SizedBox(width: primary ? 68 : 56, height: primary ? 68 : 56, child: Icon(icon, color: primary ? Colors.white : YouMateColors.navy, size: primary ? 29 : 23))),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(color: YouMateColors.muted, fontSize: 11, fontWeight: FontWeight.w600)),
      ]);

  void _like(BuildContext context) {
    final bloc = context.read<DiscoverBloc>();
    final name = bloc.state.current?.name ?? 'your match';
    bloc.add(const DiscoverLikePressed());
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('You liked $name. A chat opens after a mutual match.')));
  }

  void _showFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: YouMateColors.background,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 8, 22, 30),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SectionTitle('Discovery filters'),
          const SizedBox(height: 8),
          const Text('Age range · 24–32'),
          const SizedBox(height: 14),
          const Text('Maximum distance · 15 km'),
          const SizedBox(height: 14),
          const Text('Your exact location is never shown to other members.'),
          const SizedBox(height: 18),
          SizedBox(width: double.infinity, child: ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Done'))),
        ]),
      ),
    );
  }
}
