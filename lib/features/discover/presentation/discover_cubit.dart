import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class DiscoveryProfile extends Equatable {
  const DiscoveryProfile({required this.name, required this.age, required this.initial, required this.bio, required this.interests, required this.distance, required this.firstDateIdea});
  final String name;
  final int age;
  final String initial;
  final String bio;
  final List<String> interests;
  final String distance;
  final String firstDateIdea;
  @override
  List<Object?> get props => [name, age, initial, bio, interests, distance, firstDateIdea];
}

class DiscoverState extends Equatable {
  const DiscoverState({this.profiles = const [], this.index = 0, this.liked = const []});
  final List<DiscoveryProfile> profiles;
  final int index;
  final List<String> liked;
  DiscoveryProfile? get current => profiles.isEmpty ? null : profiles[index % profiles.length];

  DiscoverState copyWith({
    List<DiscoveryProfile>? profiles,
    int? index,
    List<String>? liked,
  }) => DiscoverState(
        profiles: profiles ?? this.profiles,
        index: index ?? this.index,
        liked: liked ?? this.liked,
      );

  @override
  List<Object?> get props => [profiles, index, liked];
}

class DiscoverCubit extends Cubit<DiscoverState> {
  DiscoverCubit() : super(const DiscoverState(profiles: [
    DiscoveryProfile(name: 'Aanya', age: 26, initial: 'A', bio: 'Coffee person, open-mic regular, always up for a new café.', interests: ['Coffee', 'Books', 'Open mics'], distance: 'Within 5 km', firstDateIdea: 'Brew Lane Café · 1.2 km from you both'),
    DiscoveryProfile(name: 'Riya', age: 25, initial: 'R', bio: 'Weekend explorer, loves food walks and live music.', interests: ['Food walks', 'Music', 'Travel'], distance: 'Within 3 km', firstDateIdea: 'Page & Pour · 2.0 km from you both'),
    DiscoveryProfile(name: 'Meera', age: 27, initial: 'M', bio: 'A good book, a long walk and an excellent cup of chai.', interests: ['Books', 'Outdoors', 'Chai'], distance: 'Within 7 km', firstDateIdea: 'Green Cup · 1.8 km from you both'),
  ]));

  void pass() => emit(state.copyWith(index: (state.index + 1) % state.profiles.length));
  void like() {
    final profile = state.current;
    if (profile == null) return;
    emit(state.copyWith(index: (state.index + 1) % state.profiles.length, liked: [...state.liked, profile.name]));
  }
}
