import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

sealed class IdeasEvent extends Equatable {
  const IdeasEvent();
  @override
  List<Object?> get props => [];
}

class IdeasLoadRequested extends IdeasEvent {
  const IdeasLoadRequested();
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

class DatePlanTimeChanged extends IdeasEvent {
  const DatePlanTimeChanged(this.time);
  final TimeOfDay time;
  @override
  List<Object?> get props => [time];
}

class DatePlanPlaceSelected extends IdeasEvent {
  const DatePlanPlaceSelected(this.googlePlaceId);
  final String? googlePlaceId;
  @override
  List<Object?> get props => [googlePlaceId];
}

class DatePlanMatchSelected extends IdeasEvent {
  const DatePlanMatchSelected(this.matchId);
  final int? matchId;
  @override
  List<Object?> get props => [matchId];
}

class DatePlanCreated extends IdeasEvent {
  const DatePlanCreated();
}
