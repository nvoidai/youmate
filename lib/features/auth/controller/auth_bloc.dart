import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/network/youmate_api.dart';
import '../model/auth_form_model.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required YouMateApi api, bool initiallyAuthenticated = false})
      : _api = api,
        super(AuthState(isAuthenticated: initiallyAuthenticated)) {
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
      emit(state.copyWith(form: next, clearError: true, clearOtpSent: true));
    });
    on<AuthAdultConfirmationChanged>((event, emit) {
      emit(state.copyWith(form: state.form.copyWith(adultConfirmed: event.value)));
    });
    on<AuthInterestToggled>((event, emit) {
      final interests = Set<String>.from(state.form.interests);
      if (!interests.add(event.interest)) interests.remove(event.interest);
      emit(state.copyWith(form: state.form.copyWith(interests: interests)));
    });
    on<AuthOtpSendRequested>(_sendOtp);
    on<AuthOtpVerifyRequested>(_verifyOtp);
    on<AuthSignedOut>((event, emit) async {
      await _api.signOut();
      emit(const AuthState());
    });
  }

  final YouMateApi _api;

  Future<void> _sendOtp(AuthOtpSendRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isSendingOtp: true, clearError: true, clearOtpSent: true));
    try {
      await _api.sendOtp(event.phone);
      emit(state.copyWith(isSendingOtp: false, otpSent: true, clearError: true));
    } catch (error) {
      emit(state.copyWith(isSendingOtp: false, errorMessage: _message(error)));
    }
  }

  Future<void> _verifyOtp(AuthOtpVerifyRequested event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isVerifyingOtp: true, clearError: true));
    try {
      await _api.verifyOtp(
        phone: event.phone,
        otp: event.otp,
        name: event.name,
      );
      emit(state.copyWith(isVerifyingOtp: false, isAuthenticated: true, clearError: true));
    } catch (error) {
      emit(state.copyWith(isVerifyingOtp: false, errorMessage: _message(error)));
    }
  }

  String _message(Object error) {
    final text = error.toString();
    if (text.contains('SocketException') || text.contains('Failed host lookup')) {
      return 'Could not reach YouMate. Check your connection and try again.';
    }
    if (text.contains('DioException')) return 'The server could not complete this request. Please try again.';
    return text.replaceFirst('Exception: ', '');
  }
}
