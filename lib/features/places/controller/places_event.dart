import 'package:equatable/equatable.dart';
import '../model/place.dart';

sealed class PlacesEvent extends Equatable {
  const PlacesEvent();
  @override
  List<Object?> get props => [];
}

class PlacesLoadRequested extends PlacesEvent {
  const PlacesLoadRequested();
}

class PlacesSavedItemsRequested extends PlacesEvent {
  const PlacesSavedItemsRequested();
}

class PlacesCategorySelected extends PlacesEvent {
  const PlacesCategorySelected(this.category);
  final PlaceCategory category;
  @override
  List<Object?> get props => [category];
}

class PlacesSearchSubmitted extends PlacesEvent {
  const PlacesSearchSubmitted(this.query);
  final String query;
  @override
  List<Object?> get props => [query];
}

class PlacesOpenNowToggled extends PlacesEvent {
  const PlacesOpenNowToggled(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class PlacesMapModeToggled extends PlacesEvent {
  const PlacesMapModeToggled();
}

class PlacesRadiusChanged extends PlacesEvent {
  const PlacesRadiusChanged(this.radiusMeters);
  final double radiusMeters;
  @override
  List<Object?> get props => [radiusMeters];
}
