import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../features/auth/controller/auth_bloc.dart';
import '../features/auth/controller/auth_state.dart';
import '../features/auth/view/auth_pages.dart';
import 'app_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthBloc, AuthState>(
    buildWhen: (previous, current) =>
        previous.isAuthenticated != current.isAuthenticated,
    builder: (context, state) =>
        state.isAuthenticated ? const AppShell() : const WelcomePage(),
  );
}
