import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';
import 'choose_seat_screen.dart';
import 'live_tracking_screen.dart';

/// P6 · Choose a bus: search results with live seat counts.
class ChooseBusScreen extends StatefulWidget {
  final String from;
  final String to;
  const ChooseBusScreen({super.key, this.from = 'Kahathuduwa', this.to = 'Galle'});

  @override
  State<ChooseBusScreen> createState() => _ChooseBusScreenState();
}

class _ChooseBusScreenState extends State<ChooseBusScreen> {
  int day = 0;

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final days = List.generate(5, (i) => DateTime(2026, 12, 10).add(Duration(days: i)));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            TopBar('${widget.from} → ${widget.to}', action: Icons.tune, onAction: () => showToast(context, 'Filters: departure time, seats, price')),
            SizedBox(
              height: 74,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                itemCount: days.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (_, i) {
                  final on = i == day;
                  return GestureDetector(
                    onTap: () => setState(() => day = i),
                    child: Container(
                      width: 58,
                      decoration: BoxDecoration(
                        color: on ? AppColors.primary : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: on ? null : Border.all(color: AppColors.border),
                      ),
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        Text(i == 0 ? 'Today' : dayShort(days[i]), style: T.caption.copyWith(color: on ? Colors.white70 : AppColors.textMuted)),
                        Text('${days[i].day}', style: T.h3.copyWith(color: on ? Colors.white : AppColors.text)),
                      ]),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Row(children: [
                Expanded(child: Text('${s.trips.length} buses ${day == 0 ? 'today' : 'on ${days[day].day} Dec'}', style: T.h3)),
                const ChipTag('Live seats on', tone: Tone.success),
              ]),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                itemCount: s.trips.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (_, i) => TripOptionCard(
                  trip: s.trips[i],
                  onTap: s.trips[i].seatsFree == 0
                      ? null
                      : () => push(context, s.trips[i].live ? const LiveTrackingScreen() : const ChooseSeatScreen()),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Figma "Trip Option" component.
class TripOptionCard extends StatelessWidget {
  final Trip trip;
  final VoidCallback? onTap;
  const TripOptionCard({super.key, required this.trip, this.onTap});

  @override
  Widget build(BuildContext context) {
    final full = trip.seatsFree == 0;
    final seatColor = full ? AppColors.dangerText : (trip.seatsFree <= 5 ? AppColors.warningText : AppColors.successText);
    return Opacity(
      opacity: full ? 0.6 : 1,
      child: CardBox(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Text('${trip.dep} → ${trip.arr}', style: T.h3),
            const Spacer(),
            Text(lkr(trip.price), style: T.bodyStrong),
          ]),
          const SizedBox(height: 4),
          Text('${trip.duration} · ${trip.route} · ${trip.plate}', style: T.caption),
          const SizedBox(height: 10),
          Row(children: [
            Icon(Icons.event_seat_outlined, size: 16, color: seatColor),
            const SizedBox(width: 5),
            Text(full ? 'Full' : '${trip.seatsFree} seats free', style: T.label.copyWith(color: seatColor, fontWeight: FontWeight.w600)),
            const Spacer(),
            ChipTag(trip.status, tone: trip.live ? Tone.info : (full ? Tone.danger : Tone.neutral)),
          ]),
        ]),
      ),
    );
  }
}
