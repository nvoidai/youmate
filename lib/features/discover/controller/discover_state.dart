import 'package:equatable/equatable.dart';
import '../model/discovery_profile.dart';

class DiscoverState extends Equatable {
  const DiscoverState({
    this.profiles = const [],
    this.index = 0,
    this.liked = const [],
    this.isLoading = false,
    this.errorMessage,
    this.page = 0,
    this.hasMore = true,
  });

  final List<DiscoveryProfile> profiles;
  final int index;
  final List<String> liked;
  final bool isLoading;
  final String? errorMessage;
  final int page;
  final bool hasMore;

  DiscoveryProfile? get current =>
      profiles.isEmpty || index >= profiles.length ? null : profiles[index];

  DiscoverState copyWith({
    List<DiscoveryProfile>? profiles,
    int? index,
    List<String>? liked,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
    int? page,
    bool? hasMore,
  }) => DiscoverState(
    profiles: profiles ?? this.profiles,
    index: index ?? this.index,
    liked: liked ?? this.liked,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
  );

  @override
  List<Object?> get props => [
    profiles, index, liked, isLoading, errorMessage, page, hasMore,
  ];
}
