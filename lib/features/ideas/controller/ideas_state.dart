import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../model/date_idea_model.dart';

class IdeasState extends Equatable {
  const IdeasState({
    this.category = 'All', this.ideas = DateIdeaModel.samples,
    this.selectedActivity = 'Choose an activity', this.selectedDate,
    this.selectedTime = const TimeOfDay(hour: 17, minute: 0),
    this.planCreated = false,
  });
  final String category;
  final List<DateIdeaModel> ideas;
  final String selectedActivity;
  final DateTime? selectedDate;
  final TimeOfDay selectedTime;
  final bool planCreated;
  List<DateIdeaModel> get visibleIdeas => category == 'All'
      ? ideas : ideas.where((idea) => idea.category == category).toList();

  IdeasState copyWith({
    String? category, List<DateIdeaModel>? ideas, String? selectedActivity,
    DateTime? selectedDate, TimeOfDay? selectedTime, bool? planCreated,
  }) => IdeasState(
    category: category ?? this.category,
    ideas: ideas ?? this.ideas,
    selectedActivity: selectedActivity ?? this.selectedActivity,
    selectedDate: selectedDate ?? this.selectedDate,
    selectedTime: selectedTime ?? this.selectedTime,
    planCreated: planCreated ?? this.planCreated,
  );

  @override
  List<Object?> get props => [category, ideas, selectedActivity, selectedDate, selectedTime, planCreated];
}
