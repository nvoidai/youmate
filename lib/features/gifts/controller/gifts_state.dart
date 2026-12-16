import 'package:equatable/equatable.dart';
import '../model/gift_model.dart';

class GiftsState extends Equatable {
  const GiftsState({this.category = 'All', this.gifts = GiftModel.samples});
  final String category;
  final List<GiftModel> gifts;
  List<GiftModel> get visibleGifts => category == 'All'
      ? gifts : gifts.where((gift) => gift.category == category).toList();
  GiftsState copyWith({String? category, List<GiftModel>? gifts}) =>
      GiftsState(category: category ?? this.category, gifts: gifts ?? this.gifts);
  @override
  List<Object?> get props => [category, gifts];
}
