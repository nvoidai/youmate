import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import '../model/date_idea_model.dart';

class IdeasState extends Equatable {
  const IdeasState({
    this.category = 'All',
    this.ideas = DateIdeaModel.samples,
    this.selectedActivity = 'Choose an activity',
    this.selectedDate,
    this.selectedTime = const TimeOfDay(hour: 17, minute: 0),
    this.selectedMatchId,
    this.matches = const [],
    this.datePlans = const [],
    this.offers = const [],
    this.savedPlaces = const [],
    this.selectedGooglePlaceId,
    this.isLoading = false,
    this.isSaving = false,
    this.planCreated = false,
    this.errorMessage,
  });

  final String category;
  final List<DateIdeaModel> ideas;
  final String selectedActivity;
  final DateTime? selectedDate;
  final TimeOfDay selectedTime;
  final int? selectedMatchId;
  final List<Map<String, dynamic>> matches;
  final List<Map<String, dynamic>> datePlans;
  final List<Map<String, dynamic>> offers;
  final List<Map<String, dynamic>> savedPlaces;
  final String? selectedGooglePlaceId;
  final bool isLoading;
  final bool isSaving;
  final bool planCreated;
  final String? errorMessage;

  List<DateIdeaModel> get visibleIdeas => category == 'All'
      ? ideas
      : ideas.where((idea) => idea.category == category).toList();

  IdeasState copyWith({
    String? category,
    List<DateIdeaModel>? ideas,
    String? selectedActivity,
    DateTime? selectedDate,
    TimeOfDay? selectedTime,
    int? selectedMatchId,
    bool clearSelectedMatch = false,
    List<Map<String, dynamic>>? matches,
    List<Map<String, dynamic>>? datePlans,
    List<Map<String, dynamic>>? offers,
    List<Map<String, dynamic>>? savedPlaces,
    String? selectedGooglePlaceId,
    bool clearSelectedPlace = false,
    bool? isLoading,
    bool? isSaving,
    bool? planCreated,
    String? errorMessage,
    bool clearError = false,
  }) => IdeasState(
    category: category ?? this.category,
    ideas: ideas ?? this.ideas,
    selectedActivity: selectedActivity ?? this.selectedActivity,
    selectedDate: selectedDate ?? this.selectedDate,
    selectedTime: selectedTime ?? this.selectedTime,
    selectedMatchId: clearSelectedMatch ? null : selectedMatchId ?? this.selectedMatchId,
    matches: matches ?? this.matches,
    datePlans: datePlans ?? this.datePlans,
    offers: offers ?? this.offers,
    savedPlaces: savedPlaces ?? this.savedPlaces,
    selectedGooglePlaceId: clearSelectedPlace ? null : selectedGooglePlaceId ?? this.selectedGooglePlaceId,
    isLoading: isLoading ?? this.isLoading,
    isSaving: isSaving ?? this.isSaving,
    planCreated: planCreated ?? this.planCreated,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    category, ideas, selectedActivity, selectedDate, selectedTime, selectedMatchId,
    matches, datePlans, offers, savedPlaces, selectedGooglePlaceId, isLoading, isSaving, planCreated, errorMessage,
  ];
}
