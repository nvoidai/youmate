import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/location/location_service.dart';
import '../../domain/entities/place.dart';
import '../../domain/repositories/place_repository.dart';

part 'places_event.dart';
part 'places_state.dart';

class PlacesBloc extends Bloc<PlacesEvent, PlacesState> {
  PlacesBloc({required PlaceRepository repository, required LocationService locationService})
      : _repository = repository,
        _locationService = locationService,
        super(const PlacesState()) {
    on<PlacesLoadRequested>((event, emit) => _load(emit, category: state.category, query: state.query));
    on<PlacesCategorySelected>((event, emit) => _load(emit, category: event.category, query: ''));
    on<PlacesSearchSubmitted>((event, emit) => _load(emit, category: state.category, query: event.query));
    on<PlacesOpenNowToggled>((event, emit) {
      emit(state.copyWith(openNowOnly: event.value));
    });
    on<PlacesMapModeToggled>((event, emit) => emit(state.copyWith(mapMode: !state.mapMode)));
    on<PlacesRadiusChanged>((event, emit) => _load(emit, category: state.category, query: state.query, radiusMeters: event.radiusMeters));
  }

  final PlaceRepository _repository;
  final LocationService _locationService;

  Future<void> _load(
    Emitter<PlacesState> emit, {
    required PlaceCategory category,
    required String query,
    double? radiusMeters,
  }) async {
    emit(state.copyWith(status: PlacesStatus.loading, category: category, query: query, radiusMeters: radiusMeters ?? state.radiusMeters, clearError: true));
    try {
      final point = await _locationService.getCurrentLocation();
      final results = query.trim().isNotEmpty
          ? await _repository.search(query: query.trim(), center: point, radiusMeters: radiusMeters ?? state.radiusMeters)
          : await _repository.nearby(center: point, category: category, radiusMeters: radiusMeters ?? state.radiusMeters);
      emit(state.copyWith(status: PlacesStatus.loaded, places: results, location: point, category: category, query: query, clearError: true));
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
