import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';
import '../auth/sign_in_screen.dart';

/// C11 · Today's sales: cash to hand over, counts, trips and latest tickets.
class SalesTab extends StatelessWidget {
  const SalesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return SafeArea(
      child: Column(children: [
        TopBar('Today\'s sales', back: false, action: Icons.download_outlined, onAction: () => showToast(context, 'Day report saved')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Cash to hand over', style: T.label.copyWith(color: Colors.white70)),
                  const SizedBox(height: 4),
                  Text(lkr(s.cashTotal), style: T.display.copyWith(color: Colors.white)),
                  Text('${s.cashTickets} cash tickets · 2 trips today', style: T.label.copyWith(color: Colors.white70)),
                  const SizedBox(height: 16),
                  AppButton(s.cashTotal == 0 ? 'Cash handed over' : 'Hand over cash',
                      style: BtnStyle.accent,
                      icon: Icons.payments_outlined,
                      onPressed: s.cashTotal == 0
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (c) => AlertDialog(
                                  title: const Text('Hand over cash?'),
                                  content: Text('Record that you handed ${lkr(s.cashTotal)} to the depot.'),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancel')),
                                    FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hand over')),
                                  ],
                                ),
                              );
                              if (ok == true) s.handOverCash();
                            }),
                ]),
              ),
              const SizedBox(height: 14),
              Row(children: [
                Expanded(child: StatTile('${s.ticketsSold}', 'tickets sold', bg: Colors.white)),
                const SizedBox(width: 10),
                Expanded(child: StatTile(lkr(s.cardTotal), 'paid by card', bg: Colors.white)),
                const SizedBox(width: 10),
                Expanded(child: StatTile('${s.appScanned}', 'app tickets scanned', bg: Colors.white, valueColor: AppColors.primary)),
              ]),
              const Overline('Trips today'),
              _group([
                _tripRow('Galle → Makumbura', '05:30 – 07:05 · 22 tickets', 'LKR 24,300', const ChipTag('Done', tone: Tone.neutral)),
                _tripRow('Makumbura → Galle', '08:00 – now · ${s.sales.length + 20} tickets', 'LKR 27,300', const ChipTag('Now', tone: Tone.info)),
              ]),
              const Overline('Latest tickets'),
              _group([
                for (final x in s.sales.take(6))
                  _tripRow('${x.id} · Seat ${x.seat}', '${x.from} → ${x.to} · ${x.method == PayMethod.cash ? 'cash' : 'card'} · ${x.time}', lkr(x.amount), null),
              ]),
              const SizedBox(height: 20),
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    s.signOut();
                    goHome(context, const SignInScreen(initialRole: Role.conductor));
                  },
                  icon: const Icon(Icons.logout, color: AppColors.dangerText),
                  label: Text('End shift and sign out', style: T.labelStrong.copyWith(color: AppColors.dangerText)),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }

  Widget _group(List<Widget> rows) => Container(
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)),
        child: Column(children: [
          for (var i = 0; i < rows.length; i++) ...[if (i > 0) const Divider(height: 1, color: AppColors.border), rows[i]],
        ]),
      );

  Widget _tripRow(String title, String sub, String amount, Widget? chip) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: T.bodyStrong), Text(sub, style: T.caption)])),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text(amount, style: T.bodyStrong),
            if (chip != null) ...[const SizedBox(height: 4), chip],
          ]),
        ]),
      );
}
