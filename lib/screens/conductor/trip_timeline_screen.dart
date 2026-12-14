import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/ui.dart';
import '../passenger/live_tracking_screen.dart';

/// C10 · Trip timeline: per-stop times, delay and departure confirmation.
class TripTimelineScreen extends StatelessWidget {
  const TripTimelineScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          const TopBar('Trip timeline'),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.warningSoft, borderRadius: BorderRadius.circular(16)),
                  child: Row(children: [
                    const Icon(Icons.schedule, color: AppColors.warningText),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Running 3 min late', style: T.labelStrong.copyWith(color: AppColors.warningText)),
                        Text('Passengers get the new times automatically.', style: T.caption.copyWith(color: AppColors.warningText)),
                      ]),
                    ),
                  ]),
                ),
                const SizedBox(height: 16),
                CardBox(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 4),
                  child: StopTimeline(items: [
                    const TimelineItem('Makumbura', 'Left 07:55 · 22 got on', '07:55', passed: true),
                    TimelineItem('Kahathuduwa', s.departed ? 'Departed · times sent to passengers' : 'Now · ${s.bookedCount} booked seats board here', '08:15', current: !s.departed, passed: s.departed),
                    TimelineItem('Gelanigama', s.departed ? 'Next stop · 2 get off' : '2 get off', '08:27', current: s.departed),
                    const TimelineItem('Dodangoda', '1 gets on', '08:43'),
                    const TimelineItem('Welipenna', '4 get off', '09:01'),
                    const TimelineItem('Galle', 'Last stop', '09:38', last: true),
                  ]),
                ),
                const SizedBox(height: 16),
                CardBox(
                  shadow: false,
                  border: true,
                  child: Row(children: [
                    const IconTile(Icons.notifications_active_outlined, size: 44),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Next stop in 2.1 km', style: T.bodyStrong),
                        Text('Seats 9 and 33 become free at Gelanigama', style: T.caption.copyWith(fontSize: 13)),
                      ]),
                    ),
                  ]),
                ),
              ],
            ),
          ),
          BottomBar(children: [
            AppButton(s.departed ? 'Departure confirmed' : 'Confirm departure',
                style: BtnStyle.accent,
                icon: Icons.check_circle_outline,
                onPressed: s.departed
                    ? null
                    : () {
                        s.confirmDeparture();
                        showToast(context, 'Departure time saved. ETAs updated for later stops.');
                      }),
          ]),
        ]),
      ),
    );
  }
}
