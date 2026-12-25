import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/avatar_badge.dart';
import 'package:youmate/features/auth/controller/auth_bloc.dart';
import 'package:youmate/features/auth/controller/auth_event.dart';
import 'package:youmate/features/profile/controller/profile_bloc.dart';
import 'package:youmate/features/profile/controller/profile_event.dart';
import 'package:youmate/features/profile/controller/profile_state.dart';
import 'package:youmate/features/places/view/saved_places_page.dart';
import 'package:youmate/features/inbox/view/blocked_people_page.dart';
import 'package:youmate/features/inbox/controller/inbox_bloc.dart';
import 'package:youmate/features/inbox/controller/inbox_event.dart';
import 'package:youmate/features/inbox/model/inbox_models.dart';
import 'package:youmate/features/inbox/view/inbox_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocListener<ProfileBloc, ProfileState>(
    listenWhen: (previous, current) =>
        previous.saveSucceeded != current.saveSucceeded ||
        previous.errorMessage != current.errorMessage,
    listener: (context, state) {
      if (state.saveSucceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile changes saved.')),
        );
      } else if (state.errorMessage != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(state.errorMessage!)),
        );
      }
    },
    child: Scaffold(
    appBar: AppBar(title: const Text('My profile')),
    body: BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
          children: [
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                AvatarBadge(
                  initial: profile.name.isEmpty ? 'Y' : profile.name.substring(0, 1).toUpperCase(),
                  size: 68,
                ),
                const SizedBox(width: 14),
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(profile.name.isEmpty ? 'Your profile' : profile.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text(profile.jobTitle.isEmpty ? 'Add your occupation' : profile.jobTitle, style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
                    const SizedBox(height: 7),
                    const Text('Profile 80% complete', style: TextStyle(color: YouMateColors.green, fontWeight: FontWeight.w700, fontSize: 11)),
                  ],
                )),
                IconButton(
                  onPressed: () => _open(context, const EditProfilePage()),
                  icon: const Icon(Icons.edit_outlined, color: YouMateColors.primary),
                ),
              ]),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(child: OutlinedButton(
                onPressed: () => _open(context, const ProfilePreviewPage()),
                child: const Text('Preview'),
              )),
              const SizedBox(width: 10),
              Expanded(child: ElevatedButton(
                onPressed: () => _open(context, const EditProfilePage()),
                child: const Text('Edit profile'),
              )),
            ]),
            const SizedBox(height: 16),
            _menuItem(context, Icons.bookmark_border_rounded, 'Saved places', 'Your date-friendly spots', () => _open(context, const SavedPlacesPage())),
            _menuItem(context, Icons.event_available_rounded, 'Date plans', 'Upcoming and previous plans', () {
              context.read<InboxBloc>().add(const InboxTabSelected(InboxTab.datePlans));
              _open(context, const InboxPage());
            }),
            _menuItem(context, Icons.tune_rounded, 'Discovery preferences', 'Distance, age and who you see', () => _open(context, const PreferencesPage())),
            _menuItem(context, Icons.shield_outlined, 'Safety centre', 'Privacy, blocking and reporting', () => _open(context, const SafetyCenterPage())),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: YouMateColors.navy, borderRadius: BorderRadius.circular(19)),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('YouMate Plus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                  SizedBox(height: 5),
                  Text('Optional membership · Undo a pass and unlock extra filters.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.35)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthBloc>().add(const AuthSignedOut()),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign out'),
            ),
            const SizedBox(height: 12),
            const Text(
              'Location is only used when you open Places. Members see distance ranges, never your exact location.',
              textAlign: TextAlign.center,
              style: TextStyle(color: YouMateColors.muted, fontSize: 11, height: 1.4),
            ),
          ],
        );
      },
    ),
    ),
  );

  Widget _menuItem(BuildContext context, IconData icon, String title, String subtitle, VoidCallback onTap) => ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
        tileColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        leading: Icon(icon, color: YouMateColors.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        subtitle: Text(subtitle, style: const TextStyle(color: YouMateColors.muted, fontSize: 11)),
        trailing: const Icon(Icons.chevron_right_rounded, color: YouMateColors.muted),
        onTap: onTap,
      )._withGap();

  void _open(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  void _notReady(BuildContext context, String feature) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$feature will be connected to your account API.')));
}

extension on Widget {
  Widget _withGap() => Padding(padding: const EdgeInsets.only(bottom: 8), child: this);
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});
  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _name = TextEditingController();
  final _about = TextEditingController();
  final _job = TextEditingController();
  DateTime? _dateOfBirth;
  String? _gender;
  String? _relationshipGoal;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile;
    _name.text = profile.name;
    _about.text = profile.about;
    _job.text = profile.jobTitle;
    _dateOfBirth = profile.dateOfBirth;
    _gender = profile.gender.isEmpty ? null : profile.gender;
    _relationshipGoal = profile.relationshipGoal.isEmpty ? null : profile.relationshipGoal;
  }

  @override
  void dispose() { _name.dispose(); _about.dispose(); _job.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Edit profile')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Profile photos', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 4),
    const Text(
      'Add a publicly accessible image URL. File uploads are not provided by the current profile API.',
      style: TextStyle(color: YouMateColors.muted, fontSize: 11),
    ),
    const SizedBox(height: 10),
    BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (previous, current) => previous.profile.photos != current.profile.photos,
      builder: (context, state) => SizedBox(
        height: 100,
        child: ListView(
          scrollDirection: Axis.horizontal,
          children: [
            ...state.profile.photos.map((photo) {
              final photoId = (photo['id'] as num?)?.toInt();
              final photoUrl = (photo['photo_url'] ?? '').toString();
              return Container(
                width: 82,
                height: 92,
                margin: const EdgeInsets.only(right: 8),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: YouMateColors.border),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      photoUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(Icons.broken_image_outlined),
                    ),
                    if (photoId != null)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: IconButton(
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(
                            backgroundColor: Colors.black54,
                            foregroundColor: Colors.white,
                          ),
                          tooltip: 'Delete photo',
                          onPressed: () => context.read<ProfileBloc>().add(ProfilePhotoDeleted(photoId)),
                          icon: const Icon(Icons.close_rounded, size: 16),
                        ),
                      ),
                    if (photo['is_primary'] == true)
                      const Positioned(
                        left: 4,
                        bottom: 4,
                        child: Icon(Icons.star_rounded, color: Colors.amber, size: 18),
                      ),
                  ],
                ),
              );
            }),
            InkWell(
              onTap: () => _addPhoto(context),
              borderRadius: BorderRadius.circular(14),
              child: Container(
                width: 82,
                height: 92,
                decoration: BoxDecoration(
                  color: YouMateColors.blush,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: YouMateColors.border),
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, color: YouMateColors.primary),
                    SizedBox(height: 4),
                    Text('Add URL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 20),
    _field('Name', _name),
    const SizedBox(height: 8),
    _dateOfBirthPicker(context),
    const SizedBox(height: 14),
    DropdownButtonFormField<String>(
      value: _gender,
      decoration: const InputDecoration(labelText: 'Gender'),
      items: const [
        DropdownMenuItem(value: 'Male', child: Text('Male')),
        DropdownMenuItem(value: 'Female', child: Text('Female')),
        DropdownMenuItem(value: 'Other', child: Text('Other')),
      ],
      onChanged: (value) => setState(() => _gender = value),
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<String>(
      value: _relationshipGoal,
      decoration: const InputDecoration(labelText: 'Relationship goal'),
      items: const [
        DropdownMenuItem(value: 'Long-term relationship', child: Text('Long-term relationship')),
        DropdownMenuItem(value: 'Dating', child: Text('Dating')),
        DropdownMenuItem(value: 'Friendship', child: Text('Friendship')),
      ],
      onChanged: (value) => setState(() => _relationshipGoal = value),
    ),
    const SizedBox(height: 12),
    _field('Job title', _job),
    _field('About me', _about, maxLines: 4),
    const SizedBox(height: 7),
    const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 9),
    BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (previous, current) => previous.profile.interests != current.profile.interests,
      builder: (context, state) {
        const suggestions = [
          'Travel', 'Music', 'Coffee', 'Books', 'Movies', 'Food',
          'Fitness', 'Art', 'Photography', 'Nature', 'Cooking',
          'Dancing', 'Technology', 'Sports', 'Pets',
        ];
        final interests = {...suggestions, ...state.profile.interests}.toList()..sort();
        return Wrap(
          spacing: 7,
          runSpacing: 7,
          children: interests.map((interest) => FilterChip(
            label: Text(interest),
            selected: state.profile.interests.contains(interest),
            onSelected: (_) => context.read<ProfileBloc>().add(ProfileInterestToggled(interest)),
            selectedColor: YouMateColors.blush,
            side: BorderSide(
              color: state.profile.interests.contains(interest)
                  ? YouMateColors.primary
                  : YouMateColors.border,
            ),
            labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
          )).toList(),
        );
      },
    ),
    const SizedBox(height: 20),
    const Text('Looking for', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    Wrap(spacing: 8, children: const [Chip(label: Text('Something serious')), Chip(label: Text('Dating')), Chip(label: Text('Friends'))]),
    const SizedBox(height: 22),
    ElevatedButton(onPressed: () {
      if (_dateOfBirth == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add your date of birth to confirm you are 18 or older.')),
        );
        return;
      }
      final bloc = context.read<ProfileBloc>();
      bloc.add(ProfileFieldChanged(field: 'name', value: _name.text));
      bloc.add(ProfileFieldChanged(field: 'jobTitle', value: _job.text));
      bloc.add(ProfileFieldChanged(field: 'about', value: _about.text));
      if (_gender != null) bloc.add(ProfileFieldChanged(field: 'gender', value: _gender!));
      if (_relationshipGoal != null) {
        bloc.add(ProfileFieldChanged(field: 'relationshipGoal', value: _relationshipGoal!));
      }
      if (_dateOfBirth != null) {
        bloc.add(ProfileFieldChanged(
          field: 'dateOfBirth',
          value: _dateOfBirth!.toIso8601String().split('T').first,
        ));
      }
      bloc.add(const ProfileSaveRequested());
      Navigator.pop(context);
    }, child: const Text('Save changes')),
  ]));

  Future<void> _addPhoto(BuildContext context) async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add profile photo'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Image URL',
            hintText: 'https://example.com/photo.jpg',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Add photo'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || url == null || url.isEmpty) return;
    context.read<ProfileBloc>().add(ProfilePhotoAdded(url));
  }

  Widget _dateOfBirthPicker(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Date of birth (18+ only)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      const SizedBox(height: 7),
      InkWell(
        onTap: () async {
          final today = DateTime.now();
          final latestAllowed = DateTime(today.year - 18, today.month, today.day);
          final picked = await showDatePicker(
            context: context,
            initialDate: _dateOfBirth ?? DateTime(today.year - 25, today.month, today.day),
            firstDate: DateTime(today.year - 100),
            lastDate: latestAllowed,
          );
          if (picked != null) setState(() => _dateOfBirth = picked);
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: YouMateColors.border),
          ),
          child: Row(
            children: [
              const Icon(Icons.cake_outlined, color: YouMateColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _dateOfBirth == null
                      ? 'Select your date of birth'
                      : '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}',
                  style: TextStyle(
                    color: _dateOfBirth == null ? YouMateColors.muted : YouMateColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Icon(Icons.calendar_month_rounded, color: YouMateColors.muted),
            ],
          ),
        ),
      ),
    ],
  );

  Widget _field(String label, TextEditingController controller, {int maxLines = 1}) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), const SizedBox(height: 7), TextField(controller: controller, maxLines: maxLines)]));
}

class PreferencesPage extends StatelessWidget {
  const PreferencesPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discovery preferences')),
    body: BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final preferences = state.preferences;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _prefCard(
              'Maximum distance',
              '${preferences.distanceKm.round()} km',
              Slider(
                value: preferences.distanceKm,
                min: 1,
                max: 100,
                divisions: 99,
                activeColor: YouMateColors.primary,
                onChanged: (value) => context.read<ProfileBloc>().add(ProfileDistanceChanged(value)),
              ),
            ),
            _prefCard(
              'Age range',
              '${preferences.minimumAge.round()} – ${preferences.maximumAge.round()}',
              RangeSlider(
                values: RangeValues(preferences.minimumAge, preferences.maximumAge),
                min: 18,
                max: 100,
                divisions: 82,
                activeColor: YouMateColors.primary,
                onChanged: (value) => context.read<ProfileBloc>().add(ProfileAgeRangeChanged(minimum: value.start, maximum: value.end)),
              ),
            ),
            const SizedBox(height: 8),
            const Text('Show me', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 7,
              children: ['Women', 'Men', 'Everyone'].map((value) => ChoiceChip(
                label: Text(value),
                selected: preferences.showMe == value,
                onSelected: (_) => context.read<ProfileBloc>().add(ProfileShowMeChanged(value)),
                selectedColor: YouMateColors.blush,
                side: BorderSide(color: preferences.showMe == value ? YouMateColors.primary : YouMateColors.border),
              )).toList(),
            ),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, color: YouMateColors.primary),
                  SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      'Your exact GPS coordinates are not shown to other members. Discovery uses distance-based matching.',
                      style: TextStyle(fontSize: 12, height: 1.4, color: YouMateColors.muted),
                    ),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: preferences.discoveryPaused,
              activeColor: YouMateColors.primary,
              onChanged: (value) => context.read<ProfileBloc>().add(ProfileDiscoveryPausedChanged(value)),
              title: const Text('Pause discovery', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              subtitle: const Text('Hide your profile for now', style: TextStyle(fontSize: 11, color: YouMateColors.muted)),
            ),
            const SizedBox(height: 18),
            ElevatedButton(
              onPressed: state.isSaving
                  ? null
                  : () {
                      context.read<ProfileBloc>().add(const ProfilePreferencesSaveRequested());
                      Navigator.pop(context);
                    },
              child: state.isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Save'),
            ),
          ],
        );
      },
    ),
  );

  Widget _prefCard(String label, String value, Widget child) => Container(
    margin: const EdgeInsets.only(bottom: 13),
    padding: const EdgeInsets.fromLTRB(15, 13, 15, 5),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(17)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
          Text(value, style: const TextStyle(color: YouMateColors.primary, fontWeight: FontWeight.w800)),
        ]),
        child,
      ],
    ),
  );
}

class SafetyCenterPage extends StatelessWidget {
  const SafetyCenterPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Safety centre')),
    body: BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFFFF3D6), borderRadius: BorderRadius.circular(18)),
            child: const Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(Icons.shield_rounded, color: Color(0xFF5A4300)),
              SizedBox(width: 10),
              Expanded(child: Text('Meet in public places, arrange your own transport and tell someone you trust about your plan.', style: TextStyle(color: Color(0xFF5A4300), fontSize: 12, height: 1.4, fontWeight: FontWeight.w600))),
            ]),
          ),
          const SizedBox(height: 14),
          _safetyItem(context, Icons.block_rounded, 'Blocked people', 'Manage people you have blocked'),
          const SizedBox(height: 8),
          const Text(
            'Report or block a member from their profile or chat. Location permission is only used to search for nearby places.',
            style: TextStyle(color: YouMateColors.muted, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    ),
  );

  Widget _safetyItem(BuildContext context,IconData icon, String title, String subtitle) => Container(
    margin: const EdgeInsets.only(top: 9),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: YouMateColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: YouMateColors.muted)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        if (title == 'Blocked people') {
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BlockedPeoplePage()));
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$title is not available in this account screen yet.')),
          );
        }
      },
    ),
  );
}

class ProfilePreviewPage extends StatelessWidget {
  const ProfilePreviewPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Profile preview')),
    body: BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        final profile = state.profile;
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            AvatarBadge(
              initial: profile.name.isEmpty ? 'Y' : profile.name.substring(0, 1).toUpperCase(),
              size: 112,
            ),
            const SizedBox(height: 14),
            Text(profile.name.isEmpty ? 'Your profile' : profile.name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text(profile.jobTitle, textAlign: TextAlign.center, style: const TextStyle(color: YouMateColors.muted)),
            const SizedBox(height: 18),
            const Text('About', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(profile.about),
            const SizedBox(height: 18),
            const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800)),
            Wrap(
              spacing: 7,
              children: profile.interests.map((interest) => Chip(label: Text(interest))).toList(),
            ),
          ],
        );
      },
    ),
  );
}
