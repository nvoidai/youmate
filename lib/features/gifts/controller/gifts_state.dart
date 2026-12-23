import 'package:equatable/equatable.dart';
import '../model/gift_model.dart';

enum GiftsStatus { initial, loading, loaded, failure }

class GiftsState extends Equatable {
  const GiftsState({
    this.category = 'All',
    this.gifts = const [],
    this.status = GiftsStatus.initial,
    this.errorMessage,
  });

  final String category;
  final List<GiftModel> gifts;
  final GiftsStatus status;
  final String? errorMessage;

  List<GiftModel> get visibleGifts => gifts;

  GiftsState copyWith({
    String? category,
    List<GiftModel>? gifts,
    GiftsStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => GiftsState(
        category: category ?? this.category,
        gifts: gifts ?? this.gifts,
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [category, gifts, status, errorMessage];
}
