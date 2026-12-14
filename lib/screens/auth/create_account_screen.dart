import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/ui.dart';
import '../conductor/register_screens.dart';
import 'verify_phone_screen.dart';

/// P2 · Create account (passenger sign-up).
class CreateAccountScreen extends StatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  State<CreateAccountScreen> createState() => _CreateAccountScreenState();
}

class _CreateAccountScreenState extends State<CreateAccountScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _pw = TextEditingController();
  bool agree = true;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _pw]) {
      c.dispose();
    }
    super.dispose();
  }

  void _create() {
    final error = AppScope.read(context).registerPassenger(name: _name.text, phone: _phone.text, email: _email.text, password: _pw.text);
    if (error != null) {
      showToast(context, error);
      return;
    }
    push(context, VerifyPhoneScreen(phone: _phone.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TopBar('Create account'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                children: [
                  Text('Join CityBus Go', style: T.h1),
                  const SizedBox(height: 4),
                  Text('Book seats and follow your bus live on Sri Lanka\'s expressways.', style: T.body.copyWith(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  Segmented(
                    options: const ['Passenger', 'Conductor'],
                    index: 0,
                    onChanged: (i) {
                      if (i == 1) Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const RegisterConductorScreen()));
                    },
                  ),
                  const SizedBox(height: 16),
                  AppInput('Full name', controller: _name, icon: Icons.person_outline, hint: 'e.g. Dilini Perera'),
                  const SizedBox(height: 12),
                  AppInput('Mobile number', controller: _phone, icon: Icons.smartphone, keyboard: TextInputType.phone, hint: '+94 7X XXX XXXX'),
                  const SizedBox(height: 12),
                  AppInput('Email (optional)', controller: _email, icon: Icons.mail_outline, keyboard: TextInputType.emailAddress),
                  const SizedBox(height: 12),
                  AppInput('Create a password', controller: _pw, icon: Icons.lock_outline, obscure: true, hint: 'At least 8 characters', onChanged: (_) => setState(() {})),
                  const SizedBox(height: 10),
                  PasswordStrength(_pw.text),
                  const SizedBox(height: 14),
                  Row(children: [
                    CheckBox(value: agree, onChanged: (v) => setState(() => agree = v)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('I agree to the Terms of Use and Privacy Policy', style: T.label.copyWith(fontSize: 14))),
                  ]),
                ],
              ),
            ),
            BottomBar(children: [
              AppButton('Create account', onPressed: agree ? _create : null),
              LinkRow('Already have an account?', 'Sign in', onTap: () => Navigator.of(context).pop()),
            ]),
          ],
        ),
      ),
    );
  }
}
