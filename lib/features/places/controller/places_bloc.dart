import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/location/location_service.dart';
import '../../../core/network/youmate_api.dart';
import '../model/place.dart';
import '../model/place_repository.dart';
import 'places_event.dart';
import 'places_state.dart';

class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  PlacesBloc({
    required YouMateApi api,
    required PlaceRepository repository,
    required LocationService locationService,
  })  : _api = api,
        _repository = repository,
        _locationService = locationService,
        super(const PlacesState()) {
    on<PlacesLoadRequested>((event, emit) => _load(emit, category: state.category, query: state.query));
    on<PlacesCategorySelected>((event, emit) => _load(emit, category: event.category, query: ''));
    on<PlacesSearchSubmitted>((event, emit) => _load(emit, category: state.category, query: event.query));
    on<PlacesOpenNowToggled>((event, emit) => emit(state.copyWith(openNowOnly: event.value)));
    on<PlacesMapModeToggled>((event, emit) => emit(state.copyWith(mapMode: !state.mapMode)));
    on<PlacesRadiusChanged>((event, emit) => _load(
      emit, category: state.category, query: state.query, radiusMeters: event.radiusMeters,
    ));
    on<PlacesSavedItemsRequested>(_loadSavedPlaces);
  }

  final YouMateApi _api;
  final PlaceRepository _repository;
  final LocationService _locationService;

  Future<void> savePlace(Place place) async {
    await _api.savePlace(
      googlePlaceId: place.id,
      placeName: place.name,
      address: place.address,
      latitude: place.latitude,
      longitude: place.longitude,
      mapsUrl: place.googleMapsUri,
    );
    add(const PlacesSavedItemsRequested());
  }

  Future<void> _loadSavedPlaces(
    PlacesSavedItemsRequested event,
    Emitter<PlacesState> emit,
  ) async {
    emit(state.copyWith(savedPlacesLoading: true, clearError: true));
    try {
      final results = await _api.savedPlaces();
      emit(state.copyWith(
        savedPlaces: results,
        savedPlacesLoading: false,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(savedPlacesLoading: false, errorMessage: _friendlyError(error)));
    }
  }

  Future<void> removeSavedPlace(String googlePlaceId) async {
    await _api.removeSavedPlace(googlePlaceId);
    add(const PlacesSavedItemsRequested());
  }

  Future<void> _load(
    Emitter<PlacesState> emit, {
    required PlaceCategory category,
    required String query,
    double? radiusMeters,
  }) async {
    final radius = radiusMeters ?? state.radiusMeters;
    emit(state.copyWith(
      status: PlacesStatus.loading,
      category: category,
      query: query,
      radiusMeters: radius,
      clearError: true,
    ));
    try {
      final point = await _locationService.getCurrentLocation();
      final results = query.trim().isNotEmpty
          ? await _repository.search(query: query.trim(), center: point, radiusMeters: radius)
          : await _repository.nearby(center: point, category: category, radiusMeters: radius);
      emit(state.copyWith(
        status: PlacesStatus.loaded,
        places: results,
        location: point,
        category: category,
        query: query,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(status: PlacesStatus.failure, errorMessage: _friendlyError(error)));
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString();
    if (message.contains('SocketException') || message.contains('Failed host lookup')) {
      return 'Could not connect. Check your internet connection and try again.';
    }
    return message.replaceFirst('Exception: ', '');
  }
}
