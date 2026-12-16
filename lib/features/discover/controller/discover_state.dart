import 'package:equatable/equatable.dart';
import '../model/discovery_profile.dart';

class DiscoverState extends Equatable {
  const DiscoverState({
    this.profiles = DiscoveryProfile.samples, this.index = 0, this.liked = const [],
  });
  final List<DiscoveryProfile> profiles;
  final int index;
  final List<String> liked;
  DiscoveryProfile? get current => profiles.isEmpty ? null : profiles[index % profiles.length];

  DiscoverState copyWith({
    List<DiscoveryProfile>? profiles, int? index, List<String>? liked,
  }) => DiscoverState(
    profiles: profiles ?? this.profiles, index: index ?? this.index,
    liked: liked ?? this.liked,
  );

  @override
  List<Object?> get props => [profiles, index, liked];
}
