import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/seat.dart';
import '../../widgets/ui.dart';
import 'payment_screen.dart';

/// P8 · Choose seat: live seat map; only free seats can be picked.
class ChooseSeatScreen extends StatelessWidget {
  const ChooseSeatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final sel = s.selectedSeat;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TopBar('Choose your seat', action: Icons.info_outline, onAction: () => showToast(context, 'Seats update live as people book and board.')),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
              child: CardBox(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  const IconTile(Icons.directions_bus_outlined, size: 42),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Kahathuduwa → Galle', style: T.bodyStrong),
                      Text('Thu 10 Dec · 08:12 · ${AppState.plate}', style: T.caption),
                    ]),
                  ),
                  ChipTag('${s.freeCount} free', tone: Tone.success),
                ]),
              ),
            ),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 20), child: SeatLegend()),
            const SizedBox(height: 10),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                child: CardBox(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
                  child: SeatMap(
                    seatCount: AppState.seatCount,
                    stateOf: s.seatState,
                    onTap: (n) {
                      if (s.seats[n] == SeatState.free) {
                        s.selectSeat(n);
                      } else {
                        showToast(context, 'Seat $n is taken. Pick a green seat.');
                      }
                    },
                  ),
                ),
              ),
            ),
            BottomBar(children: [
              Row(children: [
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(sel == null ? 'No seat selected' : 'Seat $sel · ${sel % 4 == 2 || sel % 4 == 3 ? 'aisle' : 'window'}', style: T.bodyStrong),
                    Text('LKR 1,150 · held 5 min while you pay', style: T.caption),
                  ]),
                ),
                AppButton('Continue',
                    expand: false,
                    icon: Icons.arrow_forward,
                    onPressed: sel == null
                        ? null
                        : () {
                            s.startHold();
                            push(context, const PaymentScreen());
                          }),
              ]),
            ]),
          ],
        ),
      ),
    );
  }
}
