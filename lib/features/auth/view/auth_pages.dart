import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/features/auth/controller/auth_bloc.dart';
import 'package:youmate/features/auth/controller/auth_event.dart';
import 'package:youmate/features/auth/controller/auth_state.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Spacer(),
            Container(
              width: 76,
              height: 76,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [YouMateColors.primary, YouMateColors.primaryDark],
                ),
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Colors.white,
                size: 35,
              ),
            ),
            const SizedBox(height: 22),
            Text(
              'YouMate',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: YouMateColors.primary,
                fontSize: 38,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Meet people. Find the place. Plan the date. Send the gift.',
              style: TextStyle(
                fontSize: 19,
                height: 1.35,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'A thoughtful way to discover people and plan real-world moments together.',
              style: TextStyle(color: YouMateColors.muted, height: 1.45),
            ),
            const Spacer(),
            ElevatedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              ),
              icon: const Icon(Icons.phone_iphone_rounded),
              label: const Text('Continue with phone'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const RegisterPage()),
              ),
              icon: const Icon(Icons.email_outlined),
              label: const Text('Continue with email'),
            ),
            const SizedBox(height: 16),
            Center(
              child: TextButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                ),
                child: const Text('I already have an account'),
              ),
            ),
            const SizedBox(height: 6),
            const Center(
              child: Text(
                '18+ only. By continuing you accept the Terms and Community rules.',
                textAlign: TextAlign.center,
                style: TextStyle(color: YouMateColors.muted, fontSize: 10),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Welcome back')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text(
          'Log in to see your matches and date plans.',
          style: TextStyle(color: YouMateColors.muted),
        ),
        const SizedBox(height: 22),
        TextField(
          decoration: const InputDecoration(labelText: 'Phone or email'),
          onChanged: (value) => context.read<AuthBloc>().add(
            AuthFieldChanged(AuthField.loginIdentifier, value),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onChanged: (value) => context.read<AuthBloc>().add(
            AuthFieldChanged(AuthField.password, value),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _message(
              context,
              'Password reset will be connected to authentication.',
            ),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () =>
              _message(context, 'Connect Firebase/Auth API to enable login.'),
          child: const Text('Log in'),
        ),
        const SizedBox(height: 18),
        const Center(
          child: Text(
            'or continue with',
            style: TextStyle(color: YouMateColors.muted),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () =>
              _message(context, 'Google sign-in is not connected yet.'),
          icon: const Icon(Icons.g_mobiledata_rounded, size: 25),
          label: const Text('Google'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () =>
              _message(context, 'Apple sign-in is not connected yet.'),
          icon: const Icon(Icons.phone_iphone_rounded),
          label: const Text('Apple'),
        ),
        const SizedBox(height: 18),
        Center(
          child: TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegisterPage()),
            ),
            child: const Text('New here? Create account'),
          ),
        ),
      ],
    ),
  );
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create account')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        TextField(
          decoration: const InputDecoration(labelText: 'Full name'),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.fullName, value)),
        ),
        const SizedBox(height: 12),
        TextField(
          keyboardType: TextInputType.emailAddress,
          decoration: const InputDecoration(labelText: 'Email'),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.email, value)),
        ),
        const SizedBox(height: 12),
        TextField(
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91  '),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.phone, value)),
        ),
        const SizedBox(height: 12),
        TextField(
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.password, value)),
        ),
        const SizedBox(height: 12),
        BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) => previous.form.adultConfirmed != current.form.adultConfirmed,
          builder: (context, state) => CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: state.form.adultConfirmed,
            onChanged: (value) => context.read<AuthBloc>().add(AuthAdultConfirmationChanged(value ?? false)),
            title: const Text(
              'I am 18 or older and accept the Terms, Privacy Policy and Community rules.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ),
        const SizedBox(height: 16),
        BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) => previous.form.adultConfirmed != current.form.adultConfirmed,
          builder: (context, state) => ElevatedButton(
            onPressed: state.form.adultConfirmed
                ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const OtpPage()))
                : null,
            child: const Text('Create account'),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: TextButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage())),
            child: const Text('Already a member? Log in'),
          ),
        ),
      ],
    ),
  );
}

class OtpPage extends StatelessWidget {
  const OtpPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Verify your number')),
    body: Padding(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 18),
          const Text(
            'Enter the 6-digit code sent to your phone.',
            style: TextStyle(color: YouMateColors.muted),
          ),
          const SizedBox(height: 24),
          TextField(
            keyboardType: TextInputType.number,
            maxLength: 6,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              letterSpacing: 12,
              fontWeight: FontWeight.w800,
            ),
            decoration: const InputDecoration(hintText: '••••••'),
            onChanged: (value) => context.read<AuthBloc>().add(
              AuthFieldChanged(AuthField.otp, value),
            ),
          ),
          const SizedBox(height: 18),
          ElevatedButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileSetupPage()),
            ),
            child: const Text('Verify'),
          ),
          const SizedBox(height: 10),
          Center(
            child: TextButton(
              onPressed: () => _message(
                context,
                'A new OTP will be sent by your authentication provider.',
              ),
              child: const Text('Resend code'),
            ),
          ),
        ],
      ),
    ),
  );
}

class ProfileSetupPage extends StatelessWidget {
  const ProfileSetupPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Create your profile')),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        const Text('STEP 2 OF 4', style: TextStyle(color: YouMateColors.primary, fontWeight: FontWeight.w800, letterSpacing: 1)),
        const SizedBox(height: 8),
        const Text('A little about you', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
        const SizedBox(height: 18),
        TextField(
          decoration: const InputDecoration(labelText: 'Display name'),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.displayName, value)),
        ),
        const SizedBox(height: 12),
        const TextField(
          decoration: InputDecoration(labelText: 'Date of birth (18+ only)'),
          readOnly: true,
        ),
        const SizedBox(height: 12),
        TextField(
          decoration: const InputDecoration(labelText: 'City'),
          onChanged: (value) => context.read<AuthBloc>().add(AuthFieldChanged(AuthField.city, value)),
        ),
        const SizedBox(height: 17),
        const Text('I am looking for', style: TextStyle(fontWeight: FontWeight.w800)),
        const Wrap(
          spacing: 8,
          children: [
            Chip(label: Text('Something serious')),
            Chip(label: Text('Dating')),
            Chip(label: Text('New friends')),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Interests', style: TextStyle(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        BlocBuilder<AuthBloc, AuthState>(
          buildWhen: (previous, current) => previous.form.interests != current.form.interests,
          builder: (context, state) => Wrap(
            spacing: 7,
            runSpacing: 6,
            children: ['Coffee', 'Live music', 'Books', 'Outdoors', 'Food']
                .map((interest) => FilterChip(
                  label: Text(interest),
                  selected: state.form.interests.contains(interest),
                  onSelected: (_) => context.read<AuthBloc>().add(AuthInterestToggled(interest)),
                ))
                .toList(),
          ),
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: () => _message(context, 'Profile setup is ready for your profile API.'),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
}

void _message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
