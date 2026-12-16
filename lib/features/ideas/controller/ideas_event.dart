import 'package:equatable/equatable.dart';

sealed class IdeasEvent extends Equatable {
  const IdeasEvent();
  @override
  List<Object?> get props => [];
}

class IdeaCategorySelected extends IdeasEvent {
  const IdeaCategorySelected(this.category);
  final String category;
  @override
  List<Object?> get props => [category];
}

class DatePlanActivitySelected extends IdeasEvent {
  const DatePlanActivitySelected(this.activity);
  final String activity;
  @override
  List<Object?> get props => [activity];
}

class DatePlanDateChanged extends IdeasEvent {
  const DatePlanDateChanged(this.date);
  final DateTime date;
  @override
  List<Object?> get props => [date];
}

class DatePlanCreated extends IdeasEvent {
  const DatePlanCreated();
}
