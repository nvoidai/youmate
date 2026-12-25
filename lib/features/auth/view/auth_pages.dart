import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:youmate/core/theme/app_theme.dart';
import 'package:youmate/features/auth/controller/auth_bloc.dart';
import 'package:youmate/features/auth/controller/auth_event.dart';
import 'package:youmate/features/auth/controller/auth_state.dart';

/// All entry points use the same phone-first authentication flow.
/// Login and registration are intentionally unified: the backend can decide
/// whether the verified phone number belongs to an existing or new account.
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) => const _PhoneEntryPage();
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => const _PhoneEntryPage();
}

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => const _PhoneEntryPage();
}

class _PhoneEntryPage extends StatelessWidget {
  const _PhoneEntryPage();

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        previous.otpSent != current.otpSent || previous.errorMessage != current.errorMessage,
    listener: (context, state) {
      if (state.errorMessage != null) _message(context, state.errorMessage!);
      if (state.otpSent && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OtpPage(phoneNumber: state.form.phone)),
        );
      }
    },
    child: Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 44),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _YouMateBrand(),
                    const SizedBox(height: 34),
                    Container(
                      height: 174,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: YouMateColors.blush,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Stack(
                        clipBehavior: Clip.hardEdge,
                        children: [
                          Positioned(
                            right: -18,
                            top: -34,
                            child: Container(
                              height: 142,
                              width: 142,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: YouMateColors.primary.withValues(alpha: .08),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 24,
                            bottom: 22,
                            child: Container(
                              height: 68,
                              width: 68,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .85),
                                borderRadius: BorderRadius.circular(22),
                              ),
                              child: const Icon(
                                Icons.favorite_rounded,
                                color: YouMateColors.primary,
                                size: 34,
                              ),
                            ),
                          ),
                          Positioned(
                            left: 108,
                            top: 28,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Real people.',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 21,
                                    color: YouMateColors.primaryDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Real moments.',
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontSize: 21,
                                    color: YouMateColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Your next connection starts here.',
                                  style: TextStyle(
                                    color: YouMateColors.muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Positioned(
                            right: 24,
                            bottom: 24,
                            child: Icon(
                              Icons.auto_awesome_rounded,
                              color: YouMateColors.primary.withValues(alpha: .55),
                              size: 30,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Welcome to YouMate',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontSize: 29,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'Enter your mobile number. We’ll send you a one-time code to securely continue.',
                      style: TextStyle(
                        color: YouMateColors.muted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 25),
                    const Text(
                      'Mobile number',
                      style: TextStyle(
                        color: YouMateColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 9),
                    BlocBuilder<AuthBloc, AuthState>(
                      buildWhen: (previous, current) =>
                          previous.form.phone != current.form.phone ||
                          previous.isSendingOtp != current.isSendingOtp,
                      builder: (context, state) {
                        final phone = state.form.phone;
                        final isValid = RegExp(r'^\d{10}$').hasMatch(phone);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.done,
                              maxLength: 10,
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(10),
                              ],
                              decoration: InputDecoration(
                                hintText: 'Enter 10-digit number',
                                counterText: '',
                                prefixIcon: Padding(
                                  padding: const EdgeInsets.only(left: 16, right: 12),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text('🇮🇳', style: TextStyle(fontSize: 19)),
                                      const SizedBox(width: 8),
                                      const Text(
                                        '+91',
                                        style: TextStyle(
                                          color: YouMateColors.ink,
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Container(
                                        height: 25,
                                        width: 1,
                                        color: YouMateColors.border,
                                      ),
                                    ],
                                  ),
                                ),
                                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                              ),
                              onChanged: (value) => context.read<AuthBloc>().add(
                                AuthFieldChanged(AuthField.phone, value),
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: isValid && !state.isSendingOtp
                                    ? () => context.read<AuthBloc>().add(AuthOtpSendRequested(phone))
                                    : null,
                                icon: state.isSendingOtp
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.arrow_forward_rounded, size: 19),
                                label: Text(state.isSendingOtp ? 'Sending code...' : 'Continue'),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 17),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lock_outline_rounded,
                          size: 16,
                          color: YouMateColors.green,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Your number is only used for account verification. It won’t be shown on your profile.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              height: 1.45,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Center(
                      child: Text(
                        'By continuing, you agree to our Terms of Service and Privacy Policy.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: YouMateColors.muted,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        '18+ only',
                        style: TextStyle(
                          color: YouMateColors.muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    ),
  );
}

class _YouMateBrand extends StatelessWidget {
  const _YouMateBrand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        height: 43,
        width: 43,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: [YouMateColors.primary, YouMateColors.primaryDark],
          ),
        ),
        child: const Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: 22,
        ),
      ),
      const SizedBox(width: 11),
      Text(
        'YouMate',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: YouMateColors.primary,
          fontSize: 23,
          letterSpacing: -.5,
        ),
      ),
    ],
  );
}

class OtpPage extends StatelessWidget {
  const OtpPage({super.key, this.phoneNumber = ''});

  final String phoneNumber;

  @override
  Widget build(BuildContext context) => BlocListener<AuthBloc, AuthState>(
    listenWhen: (previous, current) =>
        previous.isAuthenticated != current.isAuthenticated ||
        previous.errorMessage != current.errorMessage,
    listener: (context, state) {
      if (state.errorMessage != null) _message(context, state.errorMessage!);
      if (state.isAuthenticated) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      }
    },
    child: Scaffold(
    appBar: AppBar(
      title: const Text('Verify your number'),
      leading: IconButton(
        tooltip: 'Go back',
        onPressed: () => Navigator.maybePop(context),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
    ),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        height: 92,
                        width: 92,
                        decoration: BoxDecoration(
                          color: YouMateColors.blush,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Icon(
                          Icons.sms_rounded,
                          size: 42,
                          color: YouMateColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Enter the code',
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontSize: 29,
                      ),
                    ),
                    const SizedBox(height: 9),
                    const Text(
                      'We sent a 6-digit verification code to',
                      style: TextStyle(
                        color: YouMateColors.muted,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '+91 ${_maskedPhone(phoneNumber)}',
                            style: const TextStyle(
                              color: YouMateColors.ink,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .2,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Navigator.maybePop(context),
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    const Text(
                      '6-digit code',
                      style: TextStyle(
                        color: YouMateColors.ink,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 10),
                    BlocBuilder<AuthBloc, AuthState>(
                      buildWhen: (previous, current) =>
                          previous.form.otp != current.form.otp ||
                          previous.isVerifyingOtp != current.isVerifyingOtp,
                      builder: (context, state) {
                        final otp = state.form.otp;
                        final isValid = RegExp(r'^\d{6}$').hasMatch(otp);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            TextField(
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              textAlign: TextAlign.center,
                              maxLength: 6,
                              autofillHints: const [AutofillHints.oneTimeCode],
                              inputFormatters: [
                                FilteringTextInputFormatter.digitsOnly,
                                LengthLimitingTextInputFormatter(6),
                              ],
                              style: const TextStyle(
                                color: YouMateColors.ink,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 13,
                              ),
                              decoration: const InputDecoration(
                                hintText: '• • • • • •',
                                hintStyle: TextStyle(
                                  color: YouMateColors.border,
                                  letterSpacing: 7,
                                ),
                                counterText: '',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 18,
                                ),
                              ),
                              onChanged: (value) => context.read<AuthBloc>().add(
                                AuthFieldChanged(AuthField.otp, value),
                              ),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: isValid && !state.isVerifyingOtp
                                    ? () => context.read<AuthBloc>().add(
                                          AuthOtpVerifyRequested(
                                            phone: phoneNumber,
                                            otp: otp,
                                            name: state.form.displayName,
                                          ),
                                        )
                                    : null,
                                icon: state.isVerifyingOtp
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(strokeWidth: 2),
                                      )
                                    : const Icon(Icons.verified_rounded, size: 19),
                                label: Text(state.isVerifyingOtp ? 'Verifying...' : 'Verify & continue'),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Column(
                        children: [
                          const Text(
                            'Didn’t receive the code?',
                            style: TextStyle(
                              color: YouMateColors.muted,
                              fontSize: 13,
                            ),
                          ),
                          TextButton(
                            onPressed: () => context.read<AuthBloc>().add(
                              AuthOtpSendRequested(phoneNumber),
                            ),
                            child: const Text('Resend code'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: YouMateColors.greenSoft,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.shield_outlined,
                            size: 19,
                            color: YouMateColors.green,
                          ),
                          SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'Never share your verification code with anyone, including someone claiming to be from YouMate.',
                              style: TextStyle(
                                color: YouMateColors.green,
                                fontSize: 12,
                                height: 1.45,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    ),
  );
}

String _maskedPhone(String phone) {
  if (phone.length < 4) return phone;
  return '${phone.substring(0, 2)} •••• ${phone.substring(phone.length - 4)}';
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
