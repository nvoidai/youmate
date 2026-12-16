import 'package:flutter_bloc/flutter_bloc.dart';
import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc() : super(const DiscoverState()) {
    on<DiscoverPassPressed>((event, emit) {
      if (state.profiles.isEmpty) return;
      emit(state.copyWith(index: (state.index + 1) % state.profiles.length));
    });
    on<DiscoverLikePressed>((event, emit) {
      final profile = state.current;
      if (profile == null) return;
      emit(state.copyWith(
        index: (state.index + 1) % state.profiles.length,
        liked: [...state.liked, profile.name],
      ));
    });
  }
}
