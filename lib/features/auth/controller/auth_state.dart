import 'package:equatable/equatable.dart';
import '../model/auth_form_model.dart';

class AuthState extends Equatable {
  const AuthState({
    this.form = const AuthFormModel(),
    this.isAuthenticated = false,
    this.isSendingOtp = false,
    this.isVerifyingOtp = false,
    this.otpSent = false,
    this.errorMessage,
  });

  final AuthFormModel form;
  final bool isAuthenticated;
  final bool isSendingOtp;
  final bool isVerifyingOtp;
  final bool otpSent;
  final String? errorMessage;

  AuthState copyWith({
    AuthFormModel? form,
    bool? isAuthenticated,
    bool? isSendingOtp,
    bool? isVerifyingOtp,
    bool? otpSent,
    String? errorMessage,
    bool clearError = false,
    bool clearOtpSent = false,
  }) => AuthState(
    form: form ?? this.form,
    isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    isSendingOtp: isSendingOtp ?? this.isSendingOtp,
    isVerifyingOtp: isVerifyingOtp ?? this.isVerifyingOtp,
    otpSent: clearOtpSent ? false : otpSent ?? this.otpSent,
    errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
  );

  @override
  List<Object?> get props => [
    form, isAuthenticated, isSendingOtp, isVerifyingOtp, otpSent, errorMessage,
  ];
}
