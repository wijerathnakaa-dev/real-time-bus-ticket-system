import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/seat.dart';
import '../../widgets/ui.dart';

/// C8 · Issue ticket to a walk-in passenger; the seat is marked taken at once.
class IssueTicketScreen extends StatefulWidget {
  const IssueTicketScreen({super.key});

  @override
  State<IssueTicketScreen> createState() => _IssueTicketScreenState();
}

class _IssueTicketScreenState extends State<IssueTicketScreen> {
  static const fares = {'Gelanigama': 300, 'Dodangoda': 550, 'Welipenna': 800, 'Galle': 1100};
  String to = 'Galle';
  int passengers = 1;
  int? seat;
  int method = 0; // 0 cash, 1 card
  final _cash = TextEditingController(text: '2000');

  @override
  void dispose() {
    _cash.dispose();
    super.dispose();
  }

  int get fare => fares[to]! * passengers;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final free = s.freeSeats;
    seat ??= free.isNotEmpty ? (free.contains(23) ? 23 : free.first) : null;
    if (seat != null && !free.contains(seat)) seat = free.isNotEmpty ? free.first : null;
    final received = int.tryParse(_cash.text.replaceAll(',', '')) ?? 0;
    final change = received - fare;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Issue ticket'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                CardBox(
                  child: Column(children: [
                    _kv('From', 'Kahathuduwa', trailing: const ChipTag('Current stop', tone: Tone.info)),
                    const Divider(height: 22),
                    Row(children: [
                      Text('To', style: T.label),
                      const Spacer(),
                      DropdownButton<String>(
                        value: to,
                        underline: const SizedBox(),
                        style: T.bodyStrong,
                        borderRadius: BorderRadius.circular(14),
                        items: [for (final k in fares.keys) DropdownMenuItem(value: k, child: Text(k))],
                        onChanged: (v) => setState(() => to = v ?? to),
                      ),
                    ]),
                    const Divider(height: 22),
                    Row(children: [
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Passengers', style: T.bodyStrong), Text('Adults', style: T.caption)])),
                      _round(Icons.remove, passengers > 1 ? () => setState(() => passengers--) : null),
                      SizedBox(width: 36, child: Text('$passengers', textAlign: TextAlign.center, style: T.h3)),
                      _round(Icons.add, passengers < 4 ? () => setState(() => passengers++) : null, filled: true),
                    ]),
                  ]),
                ),
                const SizedBox(height: 18),
                Row(children: [Text('Seat', style: T.h3), const Spacer(), ChipTag('${free.length} free', tone: Tone.success)]),
                const SizedBox(height: 10),
                Wrap(spacing: 10, runSpacing: 10, children: [
                  for (final n in free.take(8))
                    SeatTile(number: n, state: n == seat ? SeatState.selected : SeatState.free, size: 46, onTap: () => setState(() => seat = n)),
                ]),
                const SizedBox(height: 18),
                Text('Payment', style: T.h3),
                const SizedBox(height: 10),
                Segmented(options: const ['Cash', 'Card'], index: method, onChanged: (i) => setState(() => method = i)),
                if (method == 0) ...[
                  const SizedBox(height: 14),
                  AppInput('Cash received (LKR)', controller: _cash, icon: Icons.payments_outlined, keyboard: TextInputType.number, onChanged: (_) => setState(() {})),
                  const SizedBox(height: 8),
                  Row(children: [
                    Text('Change to give', style: T.label),
                    const Spacer(),
                    Text(change >= 0 ? lkr(change) : 'Not enough cash', style: T.bodyStrong.copyWith(color: change >= 0 ? AppColors.successText : AppColors.dangerText)),
                  ]),
                ] else ...[
                  const SizedBox(height: 14),
                  Text('Ask the passenger to tap their card on the PayHere card reader.', style: T.label),
                ],
              ],
            ),
          ),
          BottomBar(children: [
            Row(children: [
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(lkr(fare), style: T.h2),
                  Text(seat == null ? 'No free seat' : 'Seat $seat · to $to', style: T.caption),
                ]),
              ),
              AppButton('Issue ticket',
                  expand: false,
                  icon: Icons.confirmation_number_outlined,
                  onPressed: seat == null || (method == 0 && change < 0)
                      ? null
                      : () {
                          final sale = s.issueTicket(seat: seat!, to: to, fare: fare, method: method == 0 ? PayMethod.cash : PayMethod.card);
                          final messenger = ScaffoldMessenger.of(context);
                          Navigator.of(context).pop();
                          messenger.showSnackBar(SnackBar(content: Text('Ticket ${sale.id} issued · seat ${sale.seat} is now on board')));
                        }),
            ]),
          ]),
        ]),
      ),
    );
  }

  Widget _kv(String k, String v, {Widget? trailing}) => Row(children: [
        Text(k, style: T.label),
        const Spacer(),
        Text(v, style: T.bodyStrong),
        if (trailing != null) ...[const SizedBox(width: 8), trailing],
      ]);

  Widget _round(IconData icon, VoidCallback? onTap, {bool filled = false}) => GestureDetector(
        onTap: onTap,
        child: Opacity(
          opacity: onTap == null ? 0.4 : 1,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: filled ? AppColors.primary : AppColors.background, shape: BoxShape.circle),
            child: Icon(icon, size: 20, color: filled ? Colors.white : AppColors.text),
          ),
        ),
      );
}
