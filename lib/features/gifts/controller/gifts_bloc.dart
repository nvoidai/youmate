import 'package:flutter_bloc/flutter_bloc.dart';
import 'gifts_event.dart';
import 'gifts_state.dart';

class GiftsBloc extends Bloc<GiftsEvent, GiftsState> {
  GiftsBloc() : super(const GiftsState()) {
    on<GiftCategorySelected>((event, emit) {
      emit(state.copyWith(category: event.category));
    });
  }
}
