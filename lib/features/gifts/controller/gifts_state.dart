import 'package:equatable/equatable.dart';
import '../model/gift_model.dart';

class GiftsState extends Equatable {
  const GiftsState({
    this.category = 'All',
    this.gifts = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  final String category;
  final List<GiftModel> gifts;
  final bool isLoading;
  final String? errorMessage;

  List<GiftModel> get visibleGifts => category == 'All'
      ? gifts
      : gifts.where((gift) => gift.category.toLowerCase() == category.toLowerCase()).toList();

  GiftsState copyWith({
    String? category,
    List<GiftModel>? gifts,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => GiftsState(
    category: category ?? this.category,
    gifts: gifts ?? this.gifts,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [category, gifts, isLoading, errorMessage];
}
