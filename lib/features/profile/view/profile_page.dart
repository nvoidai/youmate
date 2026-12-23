import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/core/widgets/avatar_badge.dart';
import 'package:youmate/features/auth/view/auth_pages.dart';
import 'package:youmate/features/profile/controller/profile_bloc.dart';
import 'package:youmate/features/profile/controller/profile_event.dart';
import 'package:youmate/features/profile/controller/profile_state.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'account_data_pages.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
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
                    Text('${profile.name}, 27', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                    const SizedBox(height: 4),
                    Text('${profile.jobTitle} · Verified', style: const TextStyle(color: YouMateColors.muted, fontSize: 12)),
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
            _menuItem(context, Icons.bookmark_border_rounded, 'Saved places', 'Your date-friendly spots', () => _open(context, const SavedItemsPage(gifts: false))),
            _menuItem(context, Icons.card_giftcard_rounded, 'Saved gifts', 'Gifts you bookmarked', () => _open(context, const SavedItemsPage(gifts: true))),
            _menuItem(context, Icons.event_available_rounded, 'Date plans', 'Upcoming and previous plans', () => _open(context, const SavedDatePlansPage())),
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
              onPressed: () {
                ApiSession.clear();
                _open(context, const WelcomePage());
              },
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
  final _picker = ImagePicker();
  List<Map<String, dynamic>> _photos = [];
  bool _photosLoading = true;
  bool _photoUploading = false;

  @override
  void initState() {
    super.initState();
    final profile = context.read<ProfileBloc>().state.profile;
    _name.text = profile.name;
    _about.text = profile.about;
    _job.text = profile.jobTitle;
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadPhotos());
  }

  Future<void> _loadPhotos() async {
    try {
      final data = await context.read<YouMateApi>().get('/youmate/v1/me/photos');
      final items = data is Map ? data['items'] : null;
      if (!mounted) return;
      setState(() {
        _photos = items is List
            ? items.whereType<Map>().map((item) => Map<String, dynamic>.from(item)).toList()
            : [];
        _photosLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _photosLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  Future<void> _pickAndUploadPhoto() async {
    if (_photoUploading) return;
    try {
      final file = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 88,
        maxWidth: 2000,
        maxHeight: 2000,
      );
      if (file == null || !mounted) return;
      setState(() => _photoUploading = true);
      final bytes = await file.readAsBytes();
      if (bytes.isEmpty || bytes.length > 10 * 1024 * 1024) {
        throw Exception('Choose a JPEG or PNG photo up to 10 MB.');
      }
      final isPng = file.name.toLowerCase().endsWith('.png');
      final contentType = isPng ? 'image/png' : 'image/jpeg';
      final api = context.read<YouMateApi>();
      final upload = await api.post('/youmate/v1/me/photos/upload-url', data: {
        'content_type': contentType,
        'byte_size': bytes.length,
      });
      if (upload is! Map || upload['upload_url'] == null || upload['photo_id'] == null) {
        throw Exception('The server did not return a valid photo upload URL.');
      }
      final requiredHeaders = upload['required_headers'] is Map
          ? Map<String, dynamic>.from(upload['required_headers'] as Map)
          : <String, dynamic>{'Content-Type': contentType};
      await Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 20),
        sendTimeout: const Duration(seconds: 60),
        receiveTimeout: const Duration(seconds: 20),
      )).put<dynamic>(
        upload['upload_url'].toString(),
        data: bytes,
        options: Options(
          headers: requiredHeaders,
          contentType: contentType,
          responseType: ResponseType.plain,
        ),
      );
      await api.post('/youmate/v1/me/photos/${upload['photo_id']}/complete');
      await _loadPhotos();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Photo uploaded and sent for review.')),
      );
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    } finally {
      if (mounted) setState(() => _photoUploading = false);
    }
  }

  Future<void> _deletePhoto(String photoId) async {
    try {
      await context.read<YouMateApi>().delete('/youmate/v1/me/photos/$photoId');
      await _loadPhotos();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }

  @override
  void dispose() { _name.dispose(); _about.dispose(); _job.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Edit profile')), body: ListView(padding: const EdgeInsets.all(20), children: [
    const Text('Main photo', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 10),
    SizedBox(
      height: 92,
      child: _photosLoading
          ? const Center(child: CircularProgressIndicator(color: YouMateColors.primary))
          : Row(
              children: List.generate(4, (index) {
                final photo = index < _photos.length ? _photos[index] : null;
                final photoUrl = photo?['public_url']?.toString();
                final photoId = photo?['photo_id']?.toString();
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: photo == null ? _pickAndUploadPhoto : null,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        height: 92,
                        decoration: BoxDecoration(
                          color: index == 0 ? YouMateColors.blush : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: YouMateColors.border),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: photoUrl == null
                            ? Icon(
                                _photoUploading ? Icons.hourglass_top_rounded : Icons.add_a_photo_outlined,
                                color: YouMateColors.primary,
                              )
                            : Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(photoUrl, fit: BoxFit.cover),
                                  Positioned(
                                    right: 0,
                                    top: 0,
                                    child: IconButton.filledTonal(
                                      visualDensity: VisualDensity.compact,
                                      onPressed: photoId == null ? null : () => _deletePhoto(photoId),
                                      icon: const Icon(Icons.close_rounded, size: 15),
                                    ),
                                  ),
                                  if (photo['moderation_status']?.toString() == 'pending')
                                    const Positioned(
                                      left: 4,
                                      right: 4,
                                      bottom: 4,
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.all(Radius.circular(6))),
                                        child: Padding(
                                          padding: EdgeInsets.symmetric(vertical: 3),
                                          child: Text('In review', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 9)),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                );
              }),
            ),
    ),
    const SizedBox(height: 20),
    _field('Name', _name), _field('Job title', _job), _field('About me', _about, maxLines: 4),
    const SizedBox(height: 7),
    const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 9),
    BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (previous, current) => previous.profile.interests != current.profile.interests,
      builder: (context, state) => Wrap(
        spacing: 7,
        runSpacing: 7,
        children: ['Coffee', 'Live music', 'Books', 'Outdoors', 'Food']
            .map((interest) => FilterChip(
                  label: Text(interest),
                  selected: state.profile.interests.contains(interest),
                  onSelected: (_) => context.read<ProfileBloc>().add(ProfileInterestToggled(interest)),
                  selectedColor: YouMateColors.blush,
                  side: BorderSide(
                    color: state.profile.interests.contains(interest)
                        ? YouMateColors.primary
                        : YouMateColors.border,
                  ),
                ))
            .toList(),
      ),
    ),
    BlocBuilder<ProfileBloc, ProfileState>(
      buildWhen: (previous, current) => previous.status != current.status ||
          previous.errorMessage != current.errorMessage ||
          previous.successMessage != current.successMessage,
      builder: (context, state) {
        final message = state.errorMessage ?? state.successMessage;
        if (message == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(message, style: TextStyle(
            color: state.errorMessage != null ? YouMateColors.primary : YouMateColors.green,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          )),
        );
      },
    ),
    const SizedBox(height: 20),
    const Text('Looking for', style: TextStyle(fontWeight: FontWeight.w800)),
    const SizedBox(height: 8),
    Wrap(spacing: 8, children: const [Chip(label: Text('Something serious')), Chip(label: Text('Dating')), Chip(label: Text('Friends'))]),
    const SizedBox(height: 22),
    ElevatedButton(onPressed: () {
      final bloc = context.read<ProfileBloc>();
      bloc.add(ProfileFieldChanged(field: 'name', value: _name.text));
      bloc.add(ProfileFieldChanged(field: 'jobTitle', value: _job.text));
      bloc.add(ProfileFieldChanged(field: 'about', value: _about.text));
      bloc.add(const ProfileProfileSaveRequested());
      bloc.add(const ProfileInterestsSaveRequested());
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saving profile...')));
    }, child: const Text('Save changes')),
  ]));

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
                max: 65,
                divisions: 47,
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: preferences.showDistanceAsRange,
              activeColor: YouMateColors.primary,
              onChanged: (value) => context.read<ProfileBloc>().add(ProfileDistanceRangeToggled(value)),
              title: const Text('Show my distance as a range', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
              subtitle: const Text('Never show your exact location', style: TextStyle(fontSize: 11, color: YouMateColors.muted)),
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
              onPressed: () => context.read<ProfileBloc>().add(const ProfilePreferencesSaveRequested()),
              child: const Text('Save'),
            ),
            BlocBuilder<ProfileBloc, ProfileState>(
              buildWhen: (previous, current) => previous.status != current.status ||
                  previous.errorMessage != current.errorMessage ||
                  previous.successMessage != current.successMessage,
              builder: (context, state) {
                final message = state.errorMessage ?? state.successMessage;
                return message == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(message, style: TextStyle(
                          color: state.errorMessage != null ? YouMateColors.primary : YouMateColors.green,
                          fontSize: 12,
                        )),
                      );
              },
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
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 13),
            tileColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            value: state.preferences.shareLocation,
            activeColor: YouMateColors.primary,
            onChanged: (value) => context.read<ProfileBloc>().add(ProfileLocationSharingChanged(value)),
            title: const Text('Use my location for discovery', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
            subtitle: const Text('Used to calculate approximate distance. Your exact coordinates are never shown to other members.', style: TextStyle(fontSize: 11, color: YouMateColors.muted)),
          ),
          const SizedBox(height: 9),
          _safetyItem(context, Icons.block_rounded, 'Blocked people', 'Manage people you have blocked', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BlockedPeoplePage()))),
          _safetyItem(context, Icons.report_gmailerrorred_rounded, 'Report a profile', 'Open a profile or chat to report a member', () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Open a member profile or conversation and choose Report.')))),
          _safetyItem(context, Icons.lock_outline_rounded, 'Privacy controls', 'Review account and location visibility', () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const PreferencesPage()))),
          _safetyItem(context, Icons.delete_outline_rounded, 'Delete account', 'Permanently request account deletion', () => _requestDeletion(context)),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => context.read<ProfileBloc>().add(const ProfilePreferencesSaveRequested()),
            child: const Text('Save safety preferences'),
          ),
        ],
      ),
    ),
  );

  Widget _safetyItem(BuildContext context,IconData icon, String title, String subtitle, VoidCallback onTap) => Container(
    margin: const EdgeInsets.only(top: 9),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: YouMateColors.primary),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 11, color: YouMateColors.muted)),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    ),
  );

  Future<void> _requestDeletion(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Request account deletion?'),
        content: const Text('Your account will enter a seven-day grace period. You must have verified your phone recently to continue.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('Continue')),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await context.read<YouMateApi>().post('/youmate/v1/me/deletion-requests', data: {
        'confirmation': 'DELETE',
        'reason': 'Member requested account deletion',
      });
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deletion requested. The seven-day grace period has started.')),
      );
    } catch (error) {
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(YouMateApi.errorMessage(error))),
      );
    }
  }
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
            Text('${profile.name}, 27', textAlign: TextAlign.center, style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            Text('${profile.jobTitle} · Verified', textAlign: TextAlign.center, style: const TextStyle(color: YouMateColors.muted)),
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
