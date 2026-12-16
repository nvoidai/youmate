import 'package:equatable/equatable.dart';

class AuthFormModel extends Equatable {
  const AuthFormModel({
    this.fullName = '', this.email = '', this.phone = '', this.password = '', this.loginIdentifier = '',
    this.otp = '', this.displayName = '', this.city = '',
    this.adultConfirmed = false, this.interests = const {'Coffee'},
  });
  final String fullName, email, phone, password, loginIdentifier, otp, displayName, city;
  final bool adultConfirmed;
  final Set<String> interests;

  AuthFormModel copyWith({
    String? fullName, String? email, String? phone, String? password,
    String? loginIdentifier, String? otp, String? displayName, String? city, bool? adultConfirmed,
    Set<String>? interests,
  }) => AuthFormModel(
    fullName: fullName ?? this.fullName, email: email ?? this.email,
    phone: phone ?? this.phone, password: password ?? this.password,
    loginIdentifier: loginIdentifier ?? this.loginIdentifier, otp: otp ?? this.otp, displayName: displayName ?? this.displayName,
    city: city ?? this.city, adultConfirmed: adultConfirmed ?? this.adultConfirmed,
    interests: interests ?? this.interests,
  );

  @override
  List<Object?> get props => [
    fullName, email, phone, password, loginIdentifier, otp, displayName, city, adultConfirmed, interests,
  ];
}
