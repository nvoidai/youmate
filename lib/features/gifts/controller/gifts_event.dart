import 'package:equatable/equatable.dart';

sealed class GiftsEvent extends Equatable {
  const GiftsEvent();
  @override
  List<Object?> get props => [];
}

class GiftsLoadRequested extends GiftsEvent {
  const GiftsLoadRequested();
}

class GiftCategorySelected extends GiftsEvent {
  const GiftCategorySelected(this.category);
  final String category;
  @override
  List<Object?> get props => [category];
}
