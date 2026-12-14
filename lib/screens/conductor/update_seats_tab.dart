import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/seat.dart';
import '../../widgets/ui.dart';

/// C7 · Update seats: tap a seat to mark who got on or off.
class UpdateSeatsTab extends StatelessWidget {
  const UpdateSeatsTab({super.key});

  void _openSeat(BuildContext context, int n) {
    final s = AppScope.read(context);
    final state = s.seats[n]!;
    final info = s.bookedInfo[n];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
            const SizedBox(height: 14),
            Row(children: [
              SeatTile(number: n, state: state, size: 44),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(
                      switch (state) {
                        SeatState.booked => 'Seat $n · booked in app',
                        SeatState.occupied => 'Seat $n · on board',
                        _ => 'Seat $n · free',
                      },
                      style: T.h3),
                  Text(info?.ticketId ?? 'No ticket on this seat', style: T.caption),
                ]),
              ),
              IconButton(onPressed: () => Navigator.pop(c), icon: const Icon(Icons.close)),
            ]),
            if (info != null) ...[
              const SizedBox(height: 14),
              _row('Passenger', info.passenger),
              _row('Boards at', info.boards),
              _row('Gets off at', info.alights),
              _row('Paid', info.paid),
            ],
            const SizedBox(height: 16),
            if (state != SeatState.occupied)
              AppButton(state == SeatState.booked ? 'Passenger is on board' : 'Walk-in passenger took this seat', icon: Icons.check, onPressed: () {
                s.markOnBoard(n);
                Navigator.pop(c);
              }),
            if (state != SeatState.free) ...[
              const SizedBox(height: 10),
              AppButton(state == SeatState.booked ? 'No-show · free this seat' : 'Passenger got off · free this seat', style: BtnStyle.danger, onPressed: () {
                s.freeSeat(n);
                Navigator.pop(c);
              }),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _row(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(children: [Text(k, style: T.label), const Spacer(), Text(v, style: T.labelStrong)]),
      );

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return SafeArea(
      child: Column(children: [
        TopBar('Seats · ${AppState.plate}', back: false),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(children: [
            ChipTag('${s.onBoardCount} on board', tone: Tone.dark),
            const SizedBox(width: 8),
            ChipTag('${s.bookedCount} booked', tone: Tone.warning),
            const SizedBox(width: 8),
            ChipTag('${s.freeCount} free', tone: Tone.success),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text('Tap a seat when someone gets on or off. Passengers see the change within a few seconds.', style: T.caption.copyWith(fontSize: 13)),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: CardBox(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
              child: Column(children: [
                const SeatLegend(),
                const SizedBox(height: 14),
                SeatMap(seatCount: AppState.seatCount, stateOf: (n) => s.seats[n]!, onTap: (n) => _openSeat(context, n)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }
}
