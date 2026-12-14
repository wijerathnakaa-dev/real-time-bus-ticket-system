import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/art.dart';
import '../../widgets/ui.dart';
import '../conductor/conductor_shell.dart';
import '../conductor/register_screens.dart';
import '../passenger/passenger_shell.dart';
import 'create_account_screen.dart';
import 'reset_password_screen.dart';

/// P1 / C1 · Sign in. One screen for both roles; the switch decides the mode.
class SignInScreen extends StatefulWidget {
  final Role initialRole;
  const SignInScreen({super.key, this.initialRole = Role.passenger});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late Role role = widget.initialRole;
  final _id = TextEditingController();
  final _pw = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fillDemo();
  }

  void _fillDemo() {
    // Sample values from the mockups so the demo can be clicked through quickly.
    _id.text = role == Role.passenger ? 'dilini.perera@gmail.com' : 'CND-1042';
    _pw.text = AppState.demoPassword;
  }

  @override
  void dispose() {
    _id.dispose();
    _pw.dispose();
    super.dispose();
  }

  void _signIn() {
    if (_id.text.trim().isEmpty || _pw.text.isEmpty) {
      showToast(context, 'Enter your ${role == Role.passenger ? 'email or phone' : 'Conductor ID'} and password.');
      return;
    }
    final state = AppScope.read(context);
    final error = state.signIn(role, _id.text, _pw.text);
    if (error != null) {
      showToast(context, error);
      return;
    }
    goHome(context, role == Role.passenger ? const PassengerShell() : const ConductorShell());
  }

  @override
  Widget build(BuildContext context) {
    final passenger = role == Role.passenger;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.navy2,
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  const Positioned.fill(child: RouteTexture()),
                  SafeArea(
                    bottom: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 36),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(children: [
                            const BrandMark(size: 48),
                            const SizedBox(width: 12),
                            Text('CityBus Go', style: T.h1.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                          ]),
                          const SizedBox(height: 28),
                          Text(passenger ? 'Live seats.\nLive buses.' : 'Run your trip.\nFill every seat.',
                              style: T.display.copyWith(color: Colors.white, fontSize: 34, height: 1.15)),
                          const SizedBox(height: 12),
                          Text(
                            passenger
                                ? 'Book an expressway seat in seconds and watch your bus move towards your stop.'
                                : 'Issue tickets, keep seats up to date and share your bus location in a few taps.',
                            style: T.body.copyWith(color: Colors.white.withValues(alpha: 0.72)),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text('Sign in', style: T.h1),
                      const SizedBox(height: 4),
                      Text(passenger ? 'Choose how you use CityBus Go today.' : 'Conductor mode for your bus and route.', style: T.body.copyWith(color: AppColors.textSecondary)),
                      const SizedBox(height: 18),
                      Segmented(
                        options: const ['Passenger', 'Conductor'],
                        index: passenger ? 0 : 1,
                        onChanged: (i) => setState(() {
                          role = i == 0 ? Role.passenger : Role.conductor;
                          _fillDemo();
                        }),
                      ),
                      const SizedBox(height: 18),
                      AppInput(passenger ? 'Email or phone' : 'Conductor ID or mobile number',
                          controller: _id, icon: passenger ? Icons.mail_outline : Icons.person_outline, keyboard: passenger ? TextInputType.emailAddress : TextInputType.text),
                      const SizedBox(height: 14),
                      AppInput('Password', controller: _pw, icon: Icons.lock_outline, obscure: true),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => push(context, ResetPasswordScreen(role: role)),
                          child: Text('Forgot password?', style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14)),
                        ),
                      ),
                      AppButton('Sign in', onPressed: _signIn),
                      const SizedBox(height: 8),
                      Text('Sample accounts: dilini.perera@gmail.com (passenger) or CND-1042 (conductor), password demo1234.',
                          textAlign: TextAlign.center, style: T.caption),
                      LinkRow(passenger ? 'New to CityBus Go?' : 'New conductor?', passenger ? 'Create an account' : 'Register your bus',
                          onTap: () => push(context, passenger ? const CreateAccountScreen() : const RegisterConductorScreen())),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
