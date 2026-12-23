import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/youmate_api.dart';
import '../model/profile_model.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc({required YouMateApi api})
      : _api = api,
        super(const ProfileState()) {
    on<ProfileLoadRequested>(_load);
    on<ProfileFieldChanged>((event, emit) {
      final current = state.profile;
      final next = switch (event.field) {
        'name' => current.copyWith(name: event.value),
        'jobTitle' => current.copyWith(jobTitle: event.value),
        'about' => current.copyWith(about: event.value),
        _ => current,
      };
      emit(state.copyWith(profile: next, clearError: true, clearSuccess: true));
    });
    on<ProfileInterestToggled>((event, emit) {
      final interests = List<String>.from(state.profile.interests);
      if (!interests.remove(event.interest)) interests.add(event.interest);
      emit(state.copyWith(profile: state.profile.copyWith(interests: interests)));
    });
    on<ProfileProfileSaveRequested>(_saveProfile);
    on<ProfileInterestsSaveRequested>(_saveInterests);
    on<ProfilePreferencesSaveRequested>(_savePreferences);
    on<ProfileDistanceChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(distanceKm: event.value)));
    });
    on<ProfileAgeRangeChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(
        minimumAge: event.minimum,
        maximumAge: event.maximum,
      )));
    });
    on<ProfileShowMeChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(showMe: event.value)));
    });
    on<ProfileDistanceRangeToggled>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(showDistanceAsRange: event.value)));
    });
    on<ProfileDiscoveryPausedChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(discoveryPaused: event.value)));
    });
    on<ProfileLocationSharingChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(shareLocation: event.value)));
    });
  }

  final YouMateApi _api;

  Future<void> _load(ProfileLoadRequested event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(status: ProfileStatus.loading, clearError: true));
    try {
      final results = await Future.wait([
        _api.get('/youmate/v1/me'),
        _api.get('/youmate/v1/me/preferences'),
        _api.get('/youmate/v1/me/interests'),
      ]);
      final me = results[0] is Map
          ? Map<String, dynamic>.from(results[0])
          : <String, dynamic>{};
      final preferences = results[1] is Map
          ? Map<String, dynamic>.from(results[1])
          : <String, dynamic>{};
      final interestData = results[2] is Map ? results[2]['items'] : null;
      final interests = interestData is List
          ? interestData
              .whereType<Map>()
              .map((item) {
                final slug = (item['slug'] ?? '').toString();
                final name = (item['name'] ?? slug).toString();
                return slug == 'reading' ? 'Books' : name;
              })
              .where((value) => value.isNotEmpty)
              .toList()
          : <String>[];
      emit(state.copyWith(
        profile: ProfileModel.fromJson(me, interests),
        preferences: ProfilePreferencesModel.fromJson(preferences),
        status: ProfileStatus.loaded,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _saveProfile(
    ProfileProfileSaveRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(
      status: ProfileStatus.saving,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      await _api.patch('/youmate/v1/me/profile', data: {
        'display_name': state.profile.name,
        'occupation': state.profile.jobTitle,
        'bio': state.profile.about,
      });
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        successMessage: 'Profile saved.',
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  String _interestSlug(String label) {
    final normalized = label.trim().toLowerCase();
    return switch (normalized) {
      'books' => 'reading',
      'live music' => 'live-music',
      _ => normalized
          .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
          .replaceAll(RegExp(r'^-|-$'), ''),
    };
  }

  Future<void> _saveInterests(
    ProfileInterestsSaveRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(
      status: ProfileStatus.saving,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      final slugs = state.profile.interests.map(_interestSlug).toList();
      await _api.put('/youmate/v1/me/interests', data: slugs);
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        successMessage: 'Interests saved.',
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _savePreferences(
    ProfilePreferencesSaveRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(
      status: ProfileStatus.saving,
      clearError: true,
      clearSuccess: true,
    ));
    try {
      if (state.preferences.shareLocation) {
        final point = await LocationService().getCurrentLocation();
        await _api.post('/youmate/v1/me/location', data: {
          'latitude': point.latitude,
          'longitude': point.longitude,
          'consented': true,
        });
      } else {
        await _api.delete('/youmate/v1/me/location');
      }

      await _api.put(
        '/youmate/v1/me/preferences',
        data: state.preferences.toJson(),
      );
      emit(state.copyWith(
        status: ProfileStatus.loaded,
        successMessage: 'Preferences saved.',
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ProfileStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }
}
