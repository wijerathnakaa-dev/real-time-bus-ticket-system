import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';
import 'ticket_screen.dart';

/// P9 · Payment through PayHere (simulated). The seat is held for 5 minutes.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  PayMethod method = PayMethod.card;
  Timer? _timer;
  bool paying = false;
  bool done = false;
  Duration left = const Duration(minutes: 5);

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    WidgetsBinding.instance.addPostFrameCallback((_) => _tick());
  }

  void _tick() {
    if (!mounted || done) return;
    final s = AppScope.read(context);
    final until = s.holdUntil;
    if (until == null) return;
    final d = until.difference(DateTime.now());
    if (d.isNegative) {
      _timer?.cancel();
      done = true;
      s.releaseHold(expired: true);
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(const SnackBar(content: Text('Your seat hold ran out, so the seat was released. Pick a seat again.')));
      return;
    }
    setState(() => left = d);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _pay() async {
    setState(() => paying = true);
    await Future.delayed(const Duration(milliseconds: 1200)); // PayHere checkout would open here
    if (!mounted) return;
    done = true;
    _timer?.cancel();
    final t = AppScope.read(context).confirmPayment(method);
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => TicketScreen(ticket: t, justPaid: true)), (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final seat = s.selectedSeat ?? 14;
    final mm = '${left.inMinutes.toString().padLeft(2, '0')}:${(left.inSeconds % 60).toString().padLeft(2, '0')}';
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop && !done) {
          done = true;
          s.releaseHold();
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const TopBar('Payment'),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(color: AppColors.warningSoft, borderRadius: BorderRadius.circular(16)),
                      child: Row(children: [
                        const Icon(Icons.timer_outlined, color: AppColors.warningText),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Seat $seat is held for you', style: T.labelStrong.copyWith(color: AppColors.warningText)),
                            Text('Pay before the timer ends', style: T.caption.copyWith(color: AppColors.warningText)),
                          ]),
                        ),
                        Text(mm, style: T.h2.copyWith(color: AppColors.warningText, fontFeatures: const [FontFeature.tabularFigures()])),
                      ]),
                    ),
                    const SizedBox(height: 16),
                    CardBox(
                      child: Column(children: [
                        _stopRow('Kahathuduwa', 'Board', '08:12', AppColors.primary),
                        Padding(padding: const EdgeInsets.only(left: 6), child: Align(alignment: Alignment.centerLeft, child: Container(width: 2, height: 18, color: AppColors.border))),
                        _stopRow('Galle', 'Drop-off', '09:35', AppColors.danger),
                        const Divider(height: 28),
                        Row(children: [
                          _fact('Date', 'Thu 10 Dec'),
                          _fact('Seat', '$seat'),
                          _fact('Bus', AppState.plate),
                        ]),
                        const Divider(height: 28),
                        _line('Fare', 'LKR 1,100'),
                        const SizedBox(height: 6),
                        _line('Booking fee', 'LKR 50'),
                        const SizedBox(height: 10),
                        Row(children: [Text('Total', style: T.h3), const Spacer(), Text('LKR 1,150', style: T.h2)]),
                      ]),
                    ),
                    const SizedBox(height: 18),
                    Text('Pay with', style: T.h3),
                    const SizedBox(height: 10),
                    _method(PayMethod.card, Icons.credit_card, 'Card', 'Visa, Mastercard or Amex via PayHere'),
                    const SizedBox(height: 10),
                    _method(PayMethod.wallet, Icons.account_balance_wallet_outlined, 'Mobile wallet', 'eZ Cash, mCash or Genie via PayHere'),
                    const SizedBox(height: 14),
                    Row(children: [
                      const Icon(Icons.verified_user_outlined, size: 18, color: AppColors.successText),
                      const SizedBox(width: 8),
                      Expanded(child: Text('Payments are processed by PayHere. CityBus Go never sees your card number.', style: T.caption.copyWith(fontSize: 12.5))),
                    ]),
                  ],
                ),
              ),
              BottomBar(children: [
                AppButton(paying ? 'Processing…' : 'Pay LKR 1,150', icon: Icons.lock_outline, onPressed: paying ? null : _pay),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stopRow(String stop, String label, String time, Color c) => Row(children: [
        Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c, width: 3))),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(stop, style: T.bodyStrong), Text(label, style: T.caption)])),
        Text(time, style: T.labelStrong.copyWith(fontSize: 14)),
      ]);

  Widget _fact(String k, String v) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k, style: T.caption), const SizedBox(height: 2), Text(v, style: T.bodyStrong)]),
      );

  Widget _line(String k, String v) => Row(children: [Text(k, style: T.body.copyWith(color: AppColors.textSecondary)), const Spacer(), Text(v, style: T.body)]);

  Widget _method(PayMethod m, IconData icon, String title, String sub) {
    final on = method == m;
    return GestureDetector(
      onTap: () => setState(() => method = m),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: on ? AppColors.primary : AppColors.border, width: on ? 1.8 : 1.2),
        ),
        child: Row(children: [
          IconTile(icon, size: 42, bg: on ? AppColors.primarySoft : AppColors.background, fg: on ? AppColors.primary : AppColors.textSecondary),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: T.bodyStrong), Text(sub, style: T.caption)])),
          Icon(on ? Icons.radio_button_checked : Icons.radio_button_off, color: on ? AppColors.primary : AppColors.textMuted),
        ]),
      ),
    );
  }
}
