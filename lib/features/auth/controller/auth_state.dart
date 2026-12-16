import 'package:equatable/equatable.dart';
import '../model/auth_form_model.dart';

class AuthState extends Equatable {
  const AuthState({this.form = const AuthFormModel()});
  final AuthFormModel form;
  AuthState copyWith({AuthFormModel? form}) => AuthState(form: form ?? this.form);
  @override
  List<Object?> get props => [form];
}
