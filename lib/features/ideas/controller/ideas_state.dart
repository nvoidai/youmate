import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../model/date_idea_model.dart';

enum IdeasStatus { initial, loading, loaded, failure }

class IdeasState extends Equatable {
  const IdeasState({
    this.category = 'All',
    this.ideas = const [],
    this.selectedActivity = 'Choose an activity',
    this.selectedDate,
    this.selectedTime = const TimeOfDay(hour: 17, minute: 0),
    this.planCreated = false,
    this.status = IdeasStatus.initial,
    this.errorMessage,
  });

  final String category;
  final List<DateIdeaModel> ideas;
  final String selectedActivity;
  final DateTime? selectedDate;
  final TimeOfDay selectedTime;
  final bool planCreated;
  final IdeasStatus status;
  final String? errorMessage;

  List<DateIdeaModel> get visibleIdeas => category == 'All'
      ? ideas
      : ideas.where((idea) => idea.category.toLowerCase() == category.toLowerCase()).toList();

  IdeasState copyWith({
    String? category,
    List<DateIdeaModel>? ideas,
    String? selectedActivity,
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    bool? planCreated,
    IdeasStatus? status,
    String? errorMessage,
    bool clearError = false,
  }) => IdeasState(
        category: category ?? this.category,
        ideas: ideas ?? this.ideas,
        selectedActivity: selectedActivity ?? this.selectedActivity,
        selectedDate: selectedDate ?? this.selectedDate,
        selectedTime: selectedTime ?? this.selectedTime,
        planCreated: planCreated ?? this.planCreated,
        status: status ?? this.status,
        errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
      );

  @override
  List<Object?> get props => [
        category, ideas, selectedActivity, selectedDate, selectedTime,
        planCreated, status, errorMessage,
      ];
}
