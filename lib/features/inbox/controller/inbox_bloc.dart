import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/inbox_models.dart';
import 'inbox_event.dart';
import 'inbox_state.dart';

class InboxBloc extends Bloc<InboxEvent, InboxState> {
  InboxBloc() : super(const InboxState()) {
    on<InboxTabSelected>((event, emit) => emit(state.copyWith(tab: event.tab)));
    on<InboxSearchChanged>((event, emit) => emit(state.copyWith(searchQuery: event.query)));
    on<ChatMessageSent>((event, emit) {
      final text = event.text.trim();
      if (text.isEmpty) return;
      emit(state.copyWith(messages: [...state.messages, ChatMessage(text: text, isMine: true)]));
    });
  }
}
