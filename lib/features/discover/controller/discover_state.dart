import 'package:equatable/equatable.dart';
import '../model/discovery_profile.dart';

enum DiscoverStatus { initial, loading, loaded, failure }

class DiscoverState extends Equatable {
  const DiscoverState({
    this.profiles = const [],
    this.index = 0,
    this.liked = const [],
    this.status = DiscoverStatus.initial,
    this.errorMessage,
    this.matched = false,
  });

  final List<DiscoveryProfile> profiles;
  final int index;
  final List<String> liked;
  final DiscoverStatus status;
  final String? errorMessage;
  final bool matched;

  DiscoveryProfile? get current =>
      profiles.isEmpty || index >= profiles.length ? null : profiles[index];

  DiscoverState copyWith({
    List<DiscoveryProfile>? profiles,
    int? index,
    List<String>? liked,
    DiscoverStatus? status,
    String? errorMessage,
    bool clearError = false,
    bool? matched,
  }) => DiscoverState(
        profiles: profiles ?? this.profiles,
        index: index ?? this.index,
        liked: liked ?? this.liked,
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
        matched: matched ?? this.matched,
      );

  @override
  List<Object?> get props => [profiles, index, liked, status, errorMessage, matched];
}
