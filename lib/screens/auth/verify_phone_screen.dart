import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/otp.dart';
import '../../widgets/ui.dart';
import '../passenger/passenger_shell.dart';

/// P3 · Verify phone with a 6-digit SMS code.
class VerifyPhoneScreen extends StatefulWidget {
  final String phone;
  const VerifyPhoneScreen({super.key, required this.phone});

  @override
  State<VerifyPhoneScreen> createState() => _VerifyPhoneScreenState();
}

class _VerifyPhoneScreenState extends State<VerifyPhoneScreen> {
  String code = '';
  int seconds = 42;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _timer?.cancel();
    seconds = 42;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() => seconds = seconds > 0 ? seconds - 1 : 0);
      if (seconds == 0) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _verify() {
    AppScope.read(context).verifyPhone();
    goHome(context, const PassengerShell());
  }

  @override
  Widget build(BuildContext context) {
    final mm = '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const TopBar('Verify your number'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                children: [
                  const Center(child: IconTile(Icons.smartphone, size: 76, radius: 22)),
                  const SizedBox(height: 18),
                  Text('Enter the 6-digit code', textAlign: TextAlign.center, style: T.h1),
                  const SizedBox(height: 8),
                  Text('We sent it by SMS to ${widget.phone}.', textAlign: TextAlign.center, style: T.body.copyWith(color: AppColors.textSecondary)),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text('Change number', style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(height: 4),
                  OtpField(onChanged: (v) => setState(() => code = v)),
                  const SizedBox(height: 14),
                  Center(
                    child: seconds > 0
                        ? Text('Didn\'t get it? Resend in $mm', style: T.body.copyWith(color: AppColors.textMuted))
                        : TextButton(
                            onPressed: () {
                              _start();
                              showToast(context, 'New code sent to ${widget.phone}');
                            },
                            child: Text('Resend code', style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14)),
                          ),
                  ),
                  const SizedBox(height: 18),
                  CardBox(
                    shadow: false,
                    border: true,
                    padding: const EdgeInsets.all(14),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.verified_user_outlined, color: AppColors.successText, size: 22),
                      const SizedBox(width: 12),
                      Expanded(
                          child: Text('Your number is used for bus alerts and to get back into your account. We never share it.',
                              style: T.label.copyWith(fontSize: 13.5))),
                    ]),
                  ),
                  const SizedBox(height: 10),
                  Text('Demo: type any 6 digits.', textAlign: TextAlign.center, style: T.caption),
                ],
              ),
            ),
            BottomBar(children: [AppButton('Verify and continue', onPressed: code.length == 6 ? _verify : null)]),
          ],
        ),
      ),
    );
  }
}
