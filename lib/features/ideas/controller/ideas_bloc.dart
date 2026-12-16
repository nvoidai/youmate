import 'package:flutter_bloc/flutter_bloc.dart';
import 'ideas_event.dart';
import 'ideas_state.dart';

class IdeasBloc extends Bloc<IdeasEvent, IdeasState> {
  IdeasBloc() : super(const IdeasState()) {
    on<IdeaCategorySelected>((event, emit) => emit(state.copyWith(category: event.category)));
    on<DatePlanActivitySelected>((event, emit) => emit(state.copyWith(selectedActivity: event.activity, planCreated: false)));
    on<DatePlanDateChanged>((event, emit) => emit(state.copyWith(selectedDate: event.date, planCreated: false)));
    on<DatePlanTimeChanged>((event, emit) => emit(state.copyWith(selectedTime: event.time, planCreated: false)));
    on<DatePlanCreated>((event, emit) => emit(state.copyWith(planCreated: true)));
  }
}
