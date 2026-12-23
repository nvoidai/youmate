import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/youmate_api.dart';
import '../model/discovery_profile.dart';
import 'discover_event.dart';
import 'discover_state.dart';

class DiscoverBloc extends Bloc<DiscoverEvent, DiscoverState> {
  DiscoverBloc({required YouMateApi api})
      : _api = api,
        super(const DiscoverState()) {
    on<DiscoverLoadRequested>(_load);
    on<DiscoverPassPressed>((event, emit) => _swipe('PASS', emit));
    on<DiscoverLikePressed>((event, emit) => _swipe('LIKE', emit));
  }

  final YouMateApi _api;

  Future<void> _load(
    DiscoverLoadRequested event,
    Emitter<DiscoverState> emit,
  ) async {
    emit(state.copyWith(status: DiscoverStatus.loading, clearError: true));
    try {
      final data = await _api.get(
        '/youmate/v1/discovery/people',
        queryParameters: {'limit': 20},
      );
      final items = data is Map ? data['items'] : null;
      final profiles = items is List
          ? items
              .whereType<Map>()
              .map((item) => DiscoveryProfile.fromJson(
                    Map<String, dynamic>.from(item),
                  ))
              .where((profile) => profile.id.isNotEmpty)
              .toList(growable: false)
          : <DiscoveryProfile>[];
      emit(state.copyWith(
        profiles: profiles,
        index: 0,
        status: DiscoverStatus.loaded,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: DiscoverStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }

  Future<void> _swipe(
    String action,
    Emitter<DiscoverState> emit,
  ) async {
    final profile = state.current;
    if (profile == null) return;
    try {
      final result = await _api.post('/youmate/v1/discovery/swipes', data: {
        'target_user_id': profile.id,
        'action': action,
      });
      final nextLiked = action == 'LIKE'
          ? [...state.liked, profile.id]
          : state.liked;
      emit(state.copyWith(
        liked: nextLiked,
        index: state.index + 1,
        matched: result is Map && result['matched'] == true,
        clearError: true,
      ));
      if (state.current == null) add(const DiscoverLoadRequested());
    } catch (error) {
      emit(state.copyWith(
        status: DiscoverStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }
}
