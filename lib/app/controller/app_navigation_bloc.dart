import 'package:flutter_bloc/flutter_bloc.dart';
import 'app_navigation_event.dart';
import 'app_navigation_state.dart';

class AppNavigationBloc extends Bloc<AppNavigationEvent, AppNavigationState> {
  AppNavigationBloc() : super(const AppNavigationState()) {
    on<AppNavigationSelected>((event, emit) {
      emit(state.copyWith(index: event.index.clamp(0, 4).toInt()));
    });
  }
}
