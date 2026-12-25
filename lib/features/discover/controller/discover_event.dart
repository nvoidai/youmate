import 'package:equatable/equatable.dart';

sealed class DiscoverEvent extends Equatable {
  const DiscoverEvent();
  @override
  List<Object?> get props => [];
}

class DiscoverLoadRequested extends DiscoverEvent {
  const DiscoverLoadRequested();
}

class DiscoverPassPressed extends DiscoverEvent {
  const DiscoverPassPressed();
}

class DiscoverLikePressed extends DiscoverEvent {
  const DiscoverLikePressed();
}
