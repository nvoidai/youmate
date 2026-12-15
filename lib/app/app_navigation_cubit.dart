import 'package:flutter_bloc/flutter_bloc.dart';

class AppNavigationCubit extends Cubit<int> {
  AppNavigationCubit() : super(0);
  void select(int index) => emit(index.clamp(0, 4).toInt());
}
