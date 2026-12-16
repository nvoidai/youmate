import 'package:flutter_bloc/flutter_bloc.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(const ProfileState()) {
    on<ProfileFieldChanged>((event, emit) {
      final current = state.profile;
      final next = switch (event.field) {
        'name' => current.copyWith(name: event.value),
        'jobTitle' => current.copyWith(jobTitle: event.value),
        'about' => current.copyWith(about: event.value),
        _ => current,
      };
      emit(state.copyWith(profile: next));
    });
    on<ProfileInterestToggled>((event, emit) {
      final interests = List<String>.from(state.profile.interests);
      if (!interests.remove(event.interest)) interests.add(event.interest);
      emit(state.copyWith(profile: state.profile.copyWith(interests: interests)));
    });
    on<ProfileDistanceChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(distanceKm: event.value)));
    });
    on<ProfileAgeRangeChanged>((event, emit) {
      emit(state.copyWith(preferences: state.preferences.copyWith(
        minimumAge: event.minimum, maximumAge: event.maximum,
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
}
