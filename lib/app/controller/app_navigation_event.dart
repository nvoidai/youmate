import 'package:equatable/equatable.dart';

sealed class AppNavigationEvent extends Equatable {
  const AppNavigationEvent();
  @override
  List<Object?> get props => [];
}

class AppNavigationSelected extends AppNavigationEvent {
  const AppNavigationSelected(this.index);
  final int index;
  @override
  List<Object?> get props => [index];
}
