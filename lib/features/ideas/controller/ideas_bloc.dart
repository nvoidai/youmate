import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import 'ideas_event.dart';
import 'ideas_state.dart';

class IdeasBloc extends Bloc<IdeasEvent, IdeasState> {
  IdeasBloc({required YouMateApi api}) : _api = api, super(const IdeasState()) {
    on<IdeasLoadRequested>(_load);
    on<IdeaCategorySelected>((event, emit) => emit(state.copyWith(category: event.category)));
    on<DatePlanActivitySelected>((event, emit) =>
        emit(state.copyWith(selectedActivity: event.activity, planCreated: false, clearError: true)));
    on<DatePlanDateChanged>((event, emit) =>
        emit(state.copyWith(selectedDate: event.date, planCreated: false, clearError: true)));
    on<DatePlanTimeChanged>((event, emit) =>
        emit(state.copyWith(selectedTime: event.time, planCreated: false, clearError: true)));
    on<DatePlanPlaceSelected>((event, emit) => emit(state.copyWith(
      selectedGooglePlaceId: event.googlePlaceId,
      clearSelectedPlace: event.googlePlaceId == null,
      planCreated: false,
      clearError: true,
    )));
    on<DatePlanMatchSelected>((event, emit) => emit(state.copyWith(
      selectedMatchId: event.matchId,
      clearSelectedMatch: event.matchId == null,
      planCreated: false,
      clearError: true,
    )));
    on<DatePlanCreated>(_createDatePlan);
  }

  final YouMateApi _api;

  Future<void> _load(IdeasLoadRequested event, Emitter<IdeasState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final values = await Future.wait([
        _api.matches(),
        _api.datePlans(),
        _api.offers(),
        _api.savedPlaces(),
      ]);
      final matches = values[0] as List<Map<String, dynamic>>;
      final plans = values[1] as List<Map<String, dynamic>>;
      final offers = values[2] as List<Map<String, dynamic>>;
      final savedPlaces = values[3] as List<Map<String, dynamic>>;
      emit(state.copyWith(
        matches: matches,
        datePlans: plans,
        offers: offers,
        savedPlaces: savedPlaces,
        selectedGooglePlaceId: state.selectedGooglePlaceId ??
            (savedPlaces.isEmpty ? null : savedPlaces.first['google_place_id']?.toString()),
        selectedMatchId: state.selectedMatchId ??
            (matches.isEmpty ? null : (matches.first['match_id'] as num).toInt()),
        isLoading: false,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _createDatePlan(DatePlanCreated event, Emitter<IdeasState> emit) async {
    final matchId = state.selectedMatchId;
    if (matchId == null) {
      emit(state.copyWith(errorMessage: 'You need an active mutual match before sending a date plan.'));
      return;
    }
    final date = state.selectedDate ?? DateTime.now().add(const Duration(days: 2));
    final scheduledAt = DateTime(
      date.year, date.month, date.day,
      state.selectedTime.hour, state.selectedTime.minute,
    );
    if (!scheduledAt.isAfter(DateTime.now())) {
      emit(state.copyWith(errorMessage: 'Choose a future date and time.'));
      return;
    }
    emit(state.copyWith(isSaving: true, planCreated: false, clearError: true));
    try {
      final selectedPlace = state.savedPlaces.cast<Map<String, dynamic>?>().firstWhere(
        (place) => place?['google_place_id']?.toString() == state.selectedGooglePlaceId,
        orElse: () => null,
      );
      await _api.createDatePlan(
        matchId: matchId,
        title: state.selectedActivity == 'Choose an activity'
            ? 'Date plan'
            : state.selectedActivity,
        scheduledAt: scheduledAt,
        googlePlaceId: selectedPlace?['google_place_id']?.toString(),
        placeName: selectedPlace?['place_name']?.toString(),
        address: selectedPlace?['address']?.toString(),
      );
      final plans = await _api.datePlans();
      emit(state.copyWith(
        datePlans: plans,
        isSaving: false,
        planCreated: true,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(isSaving: false, errorMessage: _message(error)));
    }
  }

  String _message(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'Could not connect to date planning. Check your connection and try again.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}
