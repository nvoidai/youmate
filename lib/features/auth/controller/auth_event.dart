import 'package:equatable/equatable.dart';

enum AuthField { fullName, email, phone, password, loginIdentifier, otp, displayName, city }

sealed class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthFieldChanged extends AuthEvent {
  const AuthFieldChanged(this.field, this.value);
  final AuthField field;
  final String value;
  @override
  List<Object?> get props => [field, value];
}

class AuthAdultConfirmationChanged extends AuthEvent {
  const AuthAdultConfirmationChanged(this.value);
  final bool value;
  @override
  List<Object?> get props => [value];
}

class AuthInterestToggled extends AuthEvent {
  const AuthInterestToggled(this.interest);
  final String interest;
  @override
  List<Object?> get props => [interest];
}

class AuthOtpSendRequested extends AuthEvent {
  const AuthOtpSendRequested(this.phone);
  final String phone;
  @override
  List<Object?> get props => [phone];
}

class AuthOtpVerifyRequested extends AuthEvent {
  const AuthOtpVerifyRequested({required this.phone, required this.otp, this.name});
  final String phone;
  final String otp;
  final String? name;
  @override
  List<Object?> get props => [phone, otp, name];
}

class AuthSignedOut extends AuthEvent {
  const AuthSignedOut();
}
