import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/youmate_api.dart';
import '../model/gift_model.dart';
import 'gifts_event.dart';
import 'gifts_state.dart';

class GiftsBloc extends Bloc<GiftsEvent, GiftsState> {
  GiftsBloc({required YouMateApi api})
      : _api = api,
        super(const GiftsState()) {
    on<GiftsLoadRequested>((event, emit) => _load(state.category, emit));
    on<GiftCategorySelected>((event, emit) {
      emit(state.copyWith(category: event.category));
      return _load(event.category, emit);
    });
  }

  final YouMateApi _api;

  Future<void> _load(String category, Emitter<GiftsState> emit) async {
    emit(state.copyWith(status: GiftsStatus.loading, clearError: true));
    try {
      final data = await _api.get(
        '/youmate/v1/gifts',
        queryParameters: {
          'limit': 50,
          'offset': 0,
          if (category != 'All') 'category': category,
        },
      );
      final items = data is Map ? data['items'] : null;
      final gifts = items is List
          ? items
              .whereType<Map>()
              .map((item) => GiftModel.fromJson(Map<String, dynamic>.from(item)))
              .where((gift) => gift.id.isNotEmpty)
              .toList(growable: false)
          : <GiftModel>[];
      emit(state.copyWith(gifts: gifts, status: GiftsStatus.loaded, clearError: true));
    } catch (error) {
      emit(state.copyWith(
        status: GiftsStatus.failure,
        errorMessage: YouMateApi.errorMessage(error),
      ));
    }
  }
}
