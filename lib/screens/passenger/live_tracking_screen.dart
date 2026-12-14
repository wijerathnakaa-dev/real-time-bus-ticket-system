import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/art.dart';
import '../../widgets/map.dart';
import '../../widgets/ui.dart';
import 'choose_seat_screen.dart';

/// P7 · Live tracking: where the bus is and when it reaches your stop.
class LiveTrackingScreen extends StatelessWidget {
  const LiveTrackingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: MediaQuery.of(context).size.height * 0.5,
            child: const ExpresswayMap(buses: [MapBus(0.25, 'ND-4521 · 4 min')], youAt: 0.42),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                CircleBtn(Icons.arrow_back, onTap: () => Navigator.of(context).pop()),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(999), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 10)]),
                  child: Row(children: [
                    Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppColors.success, shape: BoxShape.circle)),
                    const SizedBox(width: 8),
                    Text('${AppState.routeCode} · ${AppState.plate}', style: T.labelStrong.copyWith(fontSize: 14)),
                  ]),
                ),
                const Spacer(),
                CircleBtn(Icons.near_me_outlined, onTap: () => showToast(context, 'Centred on your location')),
              ]),
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.56,
            minChildSize: 0.56,
            maxChildSize: 0.9,
            builder: (context, controller) => Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 20)],
              ),
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
                children: [
                  Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)))),
                  const SizedBox(height: 14),
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('ARRIVING AT KAHATHUDUWA', style: T.overline),
                        const SizedBox(height: 4),
                        Text('4 min', style: T.number.copyWith(fontSize: 46)),
                        Text('08:12 · on time', style: T.label.copyWith(color: AppColors.successText, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                    const CoachArt(width: 130),
                  ]),
                  const SizedBox(height: 16),
                  Row(children: [
                    Expanded(child: StatTile('${s.freeCount}', 'seats free', valueColor: AppColors.successText)),
                    const SizedBox(width: 10),
                    const Expanded(child: StatTile('2.4 km', 'away')),
                    const SizedBox(width: 10),
                    const Expanded(child: StatTile(AppState.plate, 'number plate')),
                  ]),
                  const SizedBox(height: 18),
                  const StopTimeline(items: [
                    TimelineItem('Kahathuduwa', 'Your stop · boarding in 4 min', '08:12', current: true),
                    TimelineItem('Gelanigama', 'Next stop after yours', '08:24'),
                    TimelineItem('Galle', 'Your drop-off', '09:35', last: true),
                  ]),
                  const SizedBox(height: 18),
                  AppButton('Book a seat · LKR 1,150', icon: Icons.event_seat_outlined, onPressed: () => push(context, const ChooseSeatScreen())),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TimelineItem {
  final String title;
  final String note;
  final String time;
  final bool current;
  final bool passed;
  final bool last;
  const TimelineItem(this.title, this.note, this.time, {this.current = false, this.passed = false, this.last = false});
}

/// The Figma "Stop Row" list: passed, current and upcoming stops.
class StopTimeline extends StatelessWidget {
  final List<TimelineItem> items;
  const StopTimeline({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final it in items)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              SizedBox(
                width: 28,
                child: Column(children: [
                  const SizedBox(height: 2),
                  Container(
                    width: it.current ? 20 : 14,
                    height: it.current ? 20 : 14,
                    decoration: BoxDecoration(
                      color: it.current ? AppColors.accent : (it.passed ? AppColors.primary : Colors.white),
                      shape: BoxShape.circle,
                      border: Border.all(color: it.current ? AppColors.navy : (it.passed ? AppColors.primary : AppColors.textMuted), width: it.current ? 3 : 2),
                    ),
                  ),
                  if (!it.last) Expanded(child: Container(width: 2, color: it.passed ? AppColors.primary : AppColors.border)),
                ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.title, style: it.current ? T.bodyStrong : T.body),
                    if (it.note.isNotEmpty) Text(it.note, style: T.caption.copyWith(color: it.current ? AppColors.primary : AppColors.textMuted, fontSize: 13)),
                  ]),
                ),
              ),
              Text(it.time, style: T.labelStrong.copyWith(color: it.current ? AppColors.primary : AppColors.textSecondary, fontSize: 14)),
            ]),
          ),
      ],
    );
  }
}
