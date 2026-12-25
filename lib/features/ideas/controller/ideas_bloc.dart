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
      final matches = await _api.matches();
      var plans = <Map<String, dynamic>>[];
      var offers = <Map<String, dynamic>>[];
      var savedPlaces = <Map<String, dynamic>>[];

      // Offers and saved venues are supplementary. A catalogue failure must
      // not prevent the match/date planner from loading.
      try {
        plans = await _api.datePlans();
      } catch (_) {}
      try {
        offers = await _api.offers();
      } catch (_) {}
      try {
        savedPlaces = await _api.savedPlaces();
      } catch (_) {}
      final selectedGooglePlaceId = savedPlaces.any(
        (place) => place['google_place_id']?.toString() == state.selectedGooglePlaceId,
      )
          ? state.selectedGooglePlaceId
          : savedPlaces.isEmpty
              ? null
              : savedPlaces.first['google_place_id']?.toString();
      final selectedMatchId = matches.any(
        (match) => (match['match_id'] as num?)?.toInt() == state.selectedMatchId,
      )
          ? state.selectedMatchId
          : matches.isEmpty
              ? null
              : (matches.first['match_id'] as num).toInt();
      emit(state.copyWith(
        matches: matches,
        datePlans: plans,
        offers: offers,
        savedPlaces: savedPlaces,
        selectedGooglePlaceId: selectedGooglePlaceId,
        clearSelectedPlace: selectedGooglePlaceId == null,
        selectedMatchId: selectedMatchId,
        clearSelectedMatch: selectedMatchId == null,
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
      Map<String, dynamic>? selectedPlace;
      for (final place in state.savedPlaces) {
        if (place['google_place_id']?.toString() == state.selectedGooglePlaceId) {
          selectedPlace = place;
          break;
        }
      }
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
