import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/art.dart';
import '../../widgets/ui.dart';
import 'live_tracking_screen.dart';

/// P10 · Ticket with the QR code the conductor scans.
class TicketScreen extends StatelessWidget {
  final Ticket ticket;
  final bool justPaid;
  const TicketScreen({super.key, required this.ticket, this.justPaid = false});

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final valid = t.status == TicketStatus.valid || t.status == TicketStatus.booked;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TopBar('My ticket', action: Icons.download_outlined, onAction: () => showToast(context, 'Ticket saved to your phone')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  if (justPaid)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 14),
                      decoration: BoxDecoration(color: AppColors.successSoft, borderRadius: BorderRadius.circular(14)),
                      child: Row(children: [
                        const Icon(Icons.check_circle, color: AppColors.success),
                        const SizedBox(width: 10),
                        Text('Paid ${lkr(t.amount)} · Ticket ${t.id}', style: T.labelStrong.copyWith(color: AppColors.successText)),
                      ]),
                    ),
                  CardBox(
                    padding: EdgeInsets.zero,
                    radius: 24,
                    child: Column(children: [
                      Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(children: [
                          Row(children: [
                            Expanded(child: _end(t.from, t.dep, CrossAxisAlignment.start)),
                            const Icon(Icons.arrow_forward, color: AppColors.textMuted),
                            Expanded(child: _end(t.to, t.arr, CrossAxisAlignment.end)),
                          ]),
                          const SizedBox(height: 18),
                          Row(children: [
                            _fact('Date', '${dayShort(t.date)}, ${t.date.day} ${monthShort(t.date)} ${t.date.year}'),
                            _fact('Seat', '${t.seat}'),
                          ]),
                          const SizedBox(height: 12),
                          Row(children: [
                            _fact('Bus', '${t.route} · ${t.plate}'),
                            _fact('Passenger', t.passenger),
                          ]),
                        ]),
                      ),
                      const _Perforation(),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
                        child: Column(children: [
                          Opacity(opacity: valid ? 1 : 0.3, child: QrCode(t.id, size: 170)),
                          const SizedBox(height: 10),
                          Text('Show this code to the conductor when you board', style: T.caption, textAlign: TextAlign.center),
                          const SizedBox(height: 10),
                          ChipTag(
                            switch (t.status) {
                              TicketStatus.valid => 'Valid · boards at ${t.from}',
                              TicketStatus.booked => 'Booked · ${t.date.day} ${monthShort(t.date)}',
                              TicketStatus.completed => 'Trip completed',
                              TicketStatus.refunded => 'Refunded',
                            },
                            tone: valid ? Tone.success : (t.status == TicketStatus.refunded ? Tone.warning : Tone.neutral),
                          ),
                        ]),
                      ),
                    ]),
                  ),
                  const SizedBox(height: 16),
                  if (valid) AppButton('Track my bus', style: BtnStyle.tonal, icon: Icons.map_outlined, onPressed: () => push(context, const LiveTrackingScreen())),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _end(String stop, String time, CrossAxisAlignment a) => Column(crossAxisAlignment: a, children: [
        Text(stop, style: T.h3),
        Text(time, style: T.body.copyWith(color: AppColors.textSecondary)),
      ]);

  Widget _fact(String k, String v) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(k, style: T.caption), const SizedBox(height: 2), Text(v, style: T.bodyStrong)]),
      );
}

class _Perforation extends StatelessWidget {
  const _Perforation();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(children: [
        Container(width: 10, height: 20, decoration: const BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.horizontal(right: Radius.circular(10)))),
        Expanded(
          child: LayoutBuilder(builder: (_, c) {
            final n = (c.maxWidth / 12).floor();
            return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(n, (_) => Container(width: 6, height: 2, color: AppColors.border)));
          }),
        ),
        Container(width: 10, height: 20, decoration: const BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.horizontal(left: Radius.circular(10)))),
      ]),
    );
  }
}
