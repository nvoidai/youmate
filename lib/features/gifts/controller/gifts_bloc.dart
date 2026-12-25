import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import '../model/gift_model.dart';
import 'gifts_event.dart';
import 'gifts_state.dart';

class GiftsBloc extends Bloc<GiftsEvent, GiftsState> {
  GiftsBloc({required YouMateApi api}) : _api = api, super(const GiftsState()) {
    on<GiftsLoadRequested>(_load);
    on<GiftCategorySelected>((event, emit) => emit(state.copyWith(category: event.category)));
  }

  final YouMateApi _api;

  Future<void> _load(GiftsLoadRequested event, Emitter<GiftsState> emit) async {
    emit(state.copyWith(isLoading: true, clearError: true));
    try {
      final rows = await _api.gifts();
      emit(state.copyWith(
        gifts: rows.map(GiftModel.fromJson).toList(growable: false),
        isLoading: false,
        clearError: true,
      ));
    } catch (error) {
      emit(state.copyWith(isLoading: false, errorMessage: error.toString()));
    }
  }

  Future<String?> trackGiftClick(int giftId) async {
    try {
      final result = await _api.clickGift(giftId);
      return result['affiliateUrl']?.toString();
    } catch (error) {
      emit(state.copyWith(errorMessage: error.toString()));
      return null;
    }
  }
}
