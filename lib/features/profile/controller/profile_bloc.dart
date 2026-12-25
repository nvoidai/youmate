import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'profile_event.dart';
import 'profile_state.dart';
import '../model/profile_model.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required YouMateApi api}) : _api = api, super(const ProfileState()) {
    on<ProfileLoadRequested>(_load);
    on<ProfileSaveRequested>(_saveProfile);
    on<ProfilePreferencesSaveRequested>(_savePreferences);
    on<ProfilePhotoAdded>(_addPhoto);
    on<ProfilePhotoDeleted>(_deletePhoto);
    on<ProfileFieldChanged>((event, emit) {
      final current = state.profile;
      final next = switch (event.field) {
        'name' => current.copyWith(name: event.value),
        'dateOfBirth' => current.copyWith(dateOfBirth: DateTime.tryParse(event.value)),
        'jobTitle' => current.copyWith(jobTitle: event.value),
        'about' => current.copyWith(about: event.value),
        'city' => current.copyWith(city: event.value),
        'gender' => current.copyWith(gender: event.value),
        'relationshipGoal' => current.copyWith(relationshipGoal: event.value),
        _ => current,
      };
      emit(state.copyWith(profile: next, clearSaveSucceeded: true, clearError: true));
    });
    on<ProfileInterestToggled>((event, emit) {
      final interests = List<String>.from(state.profile.interests);
      if (!interests.remove(event.interest)) interests.add(event.interest);
      emit(state.copyWith(profile: state.profile.copyWith(interests: interests)));
    });
    on<ProfileDistanceChanged>((event, emit) =>
        emit(state.copyWith(preferences: state.preferences.copyWith(distanceKm: event.value))));
    on<ProfileAgeRangeChanged>((event, emit) => emit(state.copyWith(
      preferences: state.preferences.copyWith(minimumAge: event.minimum, maximumAge: event.maximum),
    )));
    on<ProfileShowMeChanged>((event, emit) =>
        emit(state.copyWith(preferences: state.preferences.copyWith(showMe: event.value))));
    on<ProfileDistanceRangeToggled>((event, emit) =>
        emit(state.copyWith(preferences: state.preferences.copyWith(showDistanceAsRange: event.value))));
    on<ProfileDiscoveryPausedChanged>((event, emit) =>
        emit(state.copyWith(profile: state.profile.copyWith(isDiscoverable: !event.value),
          preferences: state.preferences.copyWith(discoveryPaused: event.value))));
    on<ProfileLocationSharingChanged>((event, emit) =>
        emit(state.copyWith(preferences: state.preferences.copyWith(shareLocation: event.value))));
  }

  final YouMateApi _api;

  Future<void> _load(ProfileLoadRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final values = await Future.wait([_api.getMyProfile(), _api.getPreferences()]);
      final data = values[0] as Map<String, dynamic>;
      final prefs = values[1] as Map<String, dynamic>;
      final genderPrefs = _stringList(prefs['genderPreferences']);
      final showMe = genderPrefs.isEmpty
          ? 'Everyone'
          : genderPrefs.first.toLowerCase() == 'female'
              ? 'Women'
              : genderPrefs.first.toLowerCase() == 'male'
                  ? 'Men'
                  : genderPrefs.first;
      emit(state.copyWith(
        profile: ProfileModel(
          name: (data['name'] ?? '').toString(),
          dateOfBirth: DateTime.tryParse((data['dob'] ?? '').toString()),
          jobTitle: (data['occupation'] ?? '').toString(),
          about: (data['about_me'] ?? '').toString(),
          interests: _stringList(data['interests']),
          photos: data['photos'] is List
              ? (data['photos'] as List)
                  .whereType<Map>()
                  .map((photo) => photo.map((key, value) => MapEntry(key.toString(), value)))
                  .toList(growable: false)
              : const [],
          city: (data['city'] ?? '').toString(),
          gender: (data['gender'] ?? '').toString(),
          relationshipGoal: (data['relationship_goal'] ?? '').toString(),
          isDiscoverable: data['is_discoverable'] != false,
        ),
        preferences: ProfilePreferencesModel(
          distanceKm: _number(prefs['distanceKm'], 50),
          minimumAge: _number(prefs['minAge'], 18),
          maximumAge: _number(prefs['maxAge'], 99),
          showMe: showMe,
          discoveryPaused: data['is_discoverable'] == false,
        ),
        isLoading: false,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _addPhoto(ProfilePhotoAdded event, Emitter<ProfileState> emit) async {
    final uri = Uri.tryParse(event.photoUrl.trim());
    if (uri == null || !uri.hasScheme || (uri.scheme != 'https' && uri.scheme != 'http')) {
      emit(state.copyWith(errorMessage: 'Enter a valid http or https image URL.'));
      return;
    }
    emit(state.copyWith(isSaving: true, clearError: true, clearSaveSucceeded: true));
    try {
      await _api.addProfilePhoto(photoUrl: uri.toString());
      await _load(const ProfileLoadRequested(), emit);
      emit(state.copyWith(isSaving: false, saveSucceeded: state.errorMessage == null));
    } catch (error) {
      emit(state.copyWith(isSaving: false, errorMessage: _message(error)));
    }
  }

  Future<void> _deletePhoto(ProfilePhotoDeleted event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearSaveSucceeded: true));
    try {
      await _api.deleteProfilePhoto(event.photoId);
      await _load(const ProfileLoadRequested(), emit);
      emit(state.copyWith(isSaving: false, saveSucceeded: state.errorMessage == null));
    } catch (error) {
      emit(state.copyWith(isSaving: false, errorMessage: _message(error)));
    }
  }

  Future<void> _saveProfile(ProfileSaveRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearSaveSucceeded: true));
    try {
      final profile = state.profile;
      final request = <String, dynamic>{
        'interests': profile.interests,
        'isDiscoverable': profile.isDiscoverable,
      };
      if (profile.name.trim().isNotEmpty) request['name'] = profile.name.trim();
      if (profile.dateOfBirth != null) {
        request['dateOfBirth'] = profile.dateOfBirth!.toIso8601String().split('T').first;
      }
      if (profile.jobTitle.trim().isNotEmpty) {
        request['occupation'] = profile.jobTitle.trim();
        request['headline'] = profile.jobTitle.trim();
      }
      if (profile.about.trim().isNotEmpty) request['aboutMe'] = profile.about.trim();
      if (profile.city.trim().isNotEmpty) request['city'] = profile.city.trim();
      if (profile.gender.trim().isNotEmpty) request['gender'] = profile.gender.trim();
      if (profile.relationshipGoal.trim().isNotEmpty) {
        request['relationshipGoal'] = profile.relationshipGoal.trim();
      }
      await _api.updateMyProfile(request);
      emit(state.copyWith(isSaving: false, saveSucceeded: true, clearError: true));
    } catch (error) {
      emit(state.copyWith(isSaving: false, errorMessage: _message(error)));
    }
  }

  Future<void> _savePreferences(ProfilePreferencesSaveRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(isSaving: true, clearError: true, clearSaveSucceeded: true));
    try {
      final prefs = state.preferences;
      await _api.updatePreferences({
        'minAge': prefs.minimumAge.round(),
        'maxAge': prefs.maximumAge.round(),
        'distanceKm': prefs.distanceKm.round(),
        'genderPreferences': switch (prefs.showMe) {
          'Women' => ['Female'],
          'Men' => ['Male'],
          _ => <String>[],
        },
      });
      await _api.updateMyProfile({'isDiscoverable': !prefs.discoveryPaused});
      emit(state.copyWith(isSaving: false, saveSucceeded: true, clearError: true));
    } catch (error) {
      emit(state.copyWith(isSaving: false, errorMessage: _message(error)));
    }
  }

  List<String> _stringList(dynamic value) => value is List
      ? value.map((item) => item.toString()).toList(growable: false)
      : <String>[];

  double _number(dynamic value, double fallback) =>
      value is num ? value.toDouble() : fallback;

  String _message(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'Could not connect to your profile. Check your connection and try again.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}
