import 'package:equatable/equatable.dart';
import '../model/date_idea_model.dart';

class IdeasState extends Equatable {
  const IdeasState({
    this.category = 'All', this.ideas = DateIdeaModel.samples,
    this.selectedActivity = 'Choose an activity', this.selectedDate,
    this.planCreated = false,
  });
  final String category;
  final List<DateIdeaModel> ideas;
  final String selectedActivity;
  final DateTime? selectedDate;
  final bool planCreated;
  List<DateIdeaModel> get visibleIdeas => category == 'All'
      ? ideas : ideas.where((idea) => idea.category == category).toList();

  IdeasState copyWith({
    String? category, List<DateIdeaModel>? ideas, String? selectedActivity,
    DateTime? selectedDate, bool? planCreated,
  }) => IdeasState(
    category: category ?? this.category,
    ideas: ideas ?? this.ideas,
    selectedActivity: selectedActivity ?? this.selectedActivity,
    selectedDate: selectedDate ?? this.selectedDate,
    planCreated: planCreated ?? this.planCreated,
  );

  @override
  List<Object?> get props => [category, ideas, selectedActivity, selectedDate, planCreated];
}
