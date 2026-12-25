import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import '../model/discovery_profile.dart';
import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({required YouMateApi api}) : _api = api, super(const DiscoverState()) {
    on<DiscoverLoadRequested>((event, emit) => _load(emit, reset: true));
    on<DiscoverPassPressed>((event, emit) => _swipe(emit, 'PASS'));
    on<DiscoverLikePressed>((event, emit) => _swipe(emit, 'LIKE'));
  }

  final YouMateApi _api;

  Future<void> _load(Emitter<DiscoverState> emit, {required bool reset}) async {
    if (state.isLoading) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final page = reset ? 0 : state.page + 1;
      final raw = await _api.discover(page: page, size: 20);
      final profiles = raw.map(DiscoveryProfile.fromJson).toList(growable: false);
      emit(state.copyWith(
        profiles: reset ? profiles : [...state.profiles, ...profiles],
        index: reset ? 0 : state.index,
        page: page,
        hasMore: profiles.length == 20,
        isLoading: false,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  Future<void> _swipe(Emitter<DiscoverState> emit, String action) async {
    final profile = state.current;
    if (profile == null || state.isLoading) return;
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      await _api.swipe(targetUserId: profile.userId, action: action);
      final remaining = List<DiscoveryProfile>.from(state.profiles)
        ..removeWhere((item) => item.userId == profile.userId);
      emit(state.copyWith(
        profiles: remaining,
        index: 0,
        liked: action == 'LIKE' ? [...state.liked, profile.name] : state.liked,
        isLoading: false,
        clearError: true,
      ));
      if (remaining.length < 3 && state.hasMore) {
        await _load(emit, reset: false);
      }
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: _message(error)));
    }
  }

  String _message(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'Could not connect to discovery. Check your connection and try again.';
    }
    return text.replaceFirst('Exception: ', '');
  }
}
