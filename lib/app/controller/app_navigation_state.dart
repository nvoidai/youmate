import 'package:equatable/equatable.dart';

class AppNavigationState extends Equatable {
  const AppNavigationState({this.index = 0});
  final int index;
  AppNavigationState copyWith({int? index}) =>
      AppNavigationState(index: index ?? this.index);
  @override
  List<Object?> get props => [index];
}
