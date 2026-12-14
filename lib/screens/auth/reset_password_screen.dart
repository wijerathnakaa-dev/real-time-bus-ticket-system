import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/otp.dart';
import '../../widgets/ui.dart';

/// P4 / C5 · Reset password with an SMS code and a new password typed twice.
class ResetPasswordScreen extends StatefulWidget {
  final Role role;
  const ResetPasswordScreen({super.key, this.role = Role.passenger});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  String code = '';
  late final _phone = TextEditingController(text: widget.role == Role.conductor ? '+94 71 456 7890' : '+94 77 123 4567');
  final _pw = TextEditingController();
  final _pw2 = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _pw.dispose();
    _pw2.dispose();
    super.dispose();
  }

  void _reset() {
    if (code.length != 6) {
      showToast(context, 'Enter the 6-digit code from the SMS.');
      return;
    }
    if (_pw.text.length < 8) {
      showToast(context, 'Use at least 8 characters.');
      return;
    }
    if (_pw.text != _pw2.text) {
      showToast(context, 'The two passwords don\'t match.');
      return;
    }
    final error = AppScope.read(context).resetPassword(widget.role, _phone.text, _pw.text);
    if (error != null) {
      showToast(context, error);
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).pop();
    messenger.showSnackBar(const SnackBar(content: Text('Password changed. Sign in with your new password.')));
  }

  @override
  Widget build(BuildContext context) {
    final conductor = widget.role == Role.conductor;
    final phone = _phone.text.trim().isEmpty ? 'your mobile number' : _phone.text.trim();
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TopBar('Reset password'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
                children: [
                  const Center(child: IconTile(Icons.lock_outline, size: 76, radius: 22)),
                  const SizedBox(height: 18),
                  Text('Reset your password', textAlign: TextAlign.center, style: T.h1),
                  const SizedBox(height: 8),
                  Text(
                    conductor
                        ? 'Enter the code we sent to $phone, the number on your conductor account, then choose a new password.'
                        : 'Enter the code we sent to $phone, then choose a new password.',
                    textAlign: TextAlign.center,
                    style: T.body.copyWith(color: AppColors.textSecondary),
                  ),
                  const SizedBox(height: 14),
                  AppInput('Mobile number on your account', controller: _phone, icon: Icons.smartphone, keyboard: TextInputType.phone, onChanged: (_) => setState(() {})),
                  const SizedBox(height: 14),
                  OtpField(autofocus: false, onChanged: (v) => setState(() => code = v)),
                  const SizedBox(height: 10),
                  Center(child: Text('Didn\'t get it? Resend in 0:38', style: T.body.copyWith(color: AppColors.textMuted))),
                  const SizedBox(height: 18),
                  AppInput('New password', controller: _pw, icon: Icons.lock_outline, obscure: true, onChanged: (_) => setState(() {})),
                  const SizedBox(height: 10),
                  PasswordStrength(_pw.text),
                  const SizedBox(height: 14),
                  AppInput('Confirm new password', controller: _pw2, icon: Icons.lock_outline, obscure: true),
                ],
              ),
            ),
            BottomBar(children: [
              AppButton('Reset password', onPressed: _reset),
              LinkRow('Remembered it?', 'Sign in', onTap: () => Navigator.of(context).pop()),
            ]),
          ],
        ),
      ),
    );
  }
}
