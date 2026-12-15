import 'package:flutter_bloc/flutter_bloc.dart';

enum InboxTab { messages, datePlans }

class InboxCubit extends Cubit<InboxTab> {
  InboxCubit() : super(InboxTab.messages);
  void select(InboxTab tab) => emit(tab);
}
