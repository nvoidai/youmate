import 'package:flutter_bloc/flutter_bloc.dart';
import '../model/auth_form_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(const AuthState()) {
    on<AuthFieldChanged>((event, emit) {
      final current = state.form;
      final next = switch (event.field) {
        AuthField.fullName => current.copyWith(fullName: event.value),
        AuthField.email => current.copyWith(email: event.value),
        AuthField.phone => current.copyWith(phone: event.value),
        AuthField.password => current.copyWith(password: event.value),
        AuthField.loginIdentifier => current.copyWith(loginIdentifier: event.value),
        AuthField.otp => current.copyWith(otp: event.value),
        AuthField.displayName => current.copyWith(displayName: event.value),
        AuthField.city => current.copyWith(city: event.value),
      };
      emit(state.copyWith(form: next));
    });
    on<AuthAdultConfirmationChanged>((event, emit) {
      emit(state.copyWith(form: state.form.copyWith(adultConfirmed: event.value)));
    });
    on<AuthInterestToggled>((event, emit) {
      final interests = Set<String>.from(state.form.interests);
      if (!interests.add(event.interest)) interests.remove(event.interest);
      emit(state.copyWith(form: state.form.copyWith(interests: interests)));
    });
  }
}
