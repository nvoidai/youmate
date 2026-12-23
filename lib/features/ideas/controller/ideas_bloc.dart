import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/youmate_api.dart';
import '../model/date_idea_model.dart';
import 'ideas_event.dart';
import 'ideas_state.dart';

class IdeasBloc extends Bloc<IdeasEvent, IdeasState> {
  IdeasBloc({required YouMateApi api})
      : _api = api,
        super(const IdeasState()) {
    on<IdeasLoadRequested>((event, emit) => _load(state.category, emit));
    on<IdeaCategorySelected>((event, emit) {
      emit(state.copyWith(category: event.category));
      return _load(event.category, emit);
    });
    on<DatePlanActivitySelected>((event, emit) => emit(
          state.copyWith(
            selectedActivity: event.activity,
            planCreated: false,
            clearError: true,
          ),
        ));
    on<DatePlanDateChanged>((event, emit) => emit(
          state.copyWith(selectedDate: event.date, planCreated: false),
        ));
    on<DatePlanTimeChanged>((event, emit) => emit(
          state.copyWith(selectedTime: event.time, planCreated: false),
        ));
    on<DatePlanCreated>(_createPlan);
  }

  final YouMateApi _api;

  Future<void> _load(String category, Emitter<IdeasState> emit) async {
    emit(state.copyWith(status: IdeasStatus.loading, clearError: true));
    try {
      final data = await _api.get(
        '/youmate/v1/ideas',
        queryParameters: {
          'limit': 50,
          'offset': 0,
          if (category != 'All') 'category': category,
        },
      );
      final items = data is Map ? data['items'] : null;
      final ideas = items is List
          ? items
              .whereType<Map>()
              .map((item) => DateIdeaModel.fromJson(Map<String, dynamic>.from(item)))
              .where((idea) => idea.id.isNotEmpty)
              .toList(growable: false)
          : <DateIdeaModel>[];
      emit(state.copyWith(ideas: ideas, status: IdeasStatus.loaded, clearError: true));
    } catch (error) {
      emit(state.copyWith(
        status: IdeasStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _createPlan(
    DatePlanCreated event,
    Emitter<IdeasState> emit,
  ) async {
    final date = state.selectedDate;
    if (date == null || state.selectedActivity == 'Choose an activity') {
      emit(state.copyWith(errorMessage: 'Choose an activity and date first.'));
      return;
    }
    final local = DateTime(
      date.year,
      date.month,
      date.day,
      state.selectedTime.hour,
      state.selectedTime.minute,
    );
    emit(state.copyWith(status: IdeasStatus.loading, planCreated: false, clearError: true));
    try {
      await _api.post('/youmate/v1/date-plans', data: {
        'activity_title': state.selectedActivity,
        'starts_at': local.toUtc().toIso8601String(),
        'timezone': DateTime.now().timeZoneName == 'IST'
            ? 'Asia/Kolkata'
            : 'Asia/Kolkata',
      });
      emit(state.copyWith(
        status: IdeasStatus.loaded,
        planCreated: true,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: IdeasStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }
}
