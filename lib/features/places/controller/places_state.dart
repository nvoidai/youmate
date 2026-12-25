import 'package:equatable/equatable.dart';
import '../../../core/location/location_service.dart';
import '../model/place.dart';

enum PlacesStatus { initial, loading, loaded, failure }

class PlacesState extends Equatable {
  const PlacesState({
    this.status = PlacesStatus.initial,
    this.places = const [],
    this.category = PlaceCategory.all,
    this.query = '',
    this.radiusMeters = 5000,
    this.openNowOnly = false,
    this.mapMode = false,
    this.location,
    this.savedPlaces = const [],
    this.savedPlacesLoading = false,
    this.errorMessage,
  });

  final PlacesStatus status;
  final List<Place> places;
  final PlaceCategory category;
  final String query;
  final double radiusMeters;
  final bool openNowOnly;
  final bool mapMode;
  final GeoPoint? location;
  final List<Map<String, dynamic>> savedPlaces;
  final bool savedPlacesLoading;
  final String? errorMessage;

  List<Place> get visiblePlaces =>
      openNowOnly ? places.where((place) => place.openNow == true).toList() : places;

  PlacesState copyWith({
    PlacesStatus? status,
    List<Place>? places,
    PlaceCategory? category,
    String? query,
    double? radiusMeters,
    bool? openNowOnly,
    bool? mapMode,
    GeoPoint? location,
    List<Map<String, dynamic>>? savedPlaces,
    bool? savedPlacesLoading,
    String? errorMessage,
    bool clearError = false,
  }) => PlacesState(
    status: status ?? this.status,
    places: places ?? this.places,
    category: category ?? this.category,
    query: query ?? this.query,
    radiusMeters: radiusMeters ?? this.radiusMeters,
    openNowOnly: openNowOnly ?? this.openNowOnly,
    mapMode: mapMode ?? this.mapMode,
    location: location ?? this.location,
    savedPlaces: savedPlaces ?? this.savedPlaces,
    savedPlacesLoading: savedPlacesLoading ?? this.savedPlacesLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    status, places, category, query, radiusMeters, openNowOnly, mapMode,
    location?.latitude, location?.longitude, savedPlaces, savedPlacesLoading, errorMessage,
  ];
}
