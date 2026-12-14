import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';
import 'choose_bus_screen.dart';
import 'live_tracking_screen.dart';
import 'notifications_screen.dart';
import 'passenger_shell.dart';

/// P5 · Home: plan a trip and see the buses near you.
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  String from = 'Kahathuduwa';
  String to = 'Galle';
  int seatsWanted = 1;

  static const _stops = ['Makumbura', 'Kahathuduwa', 'Gelanigama', 'Dodangoda', 'Welipenna', 'Galle'];

  Future<void> _pickStop(bool isFrom) async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const SizedBox(height: 12),
          Text(isFrom ? 'Board at' : 'Get off at', style: T.h3),
          const SizedBox(height: 8),
          for (final s in _stops)
            ListTile(
              leading: const Icon(Icons.place_outlined, color: AppColors.primary),
              title: Text(s, style: T.bodyStrong),
              trailing: (isFrom ? from : to) == s ? const Icon(Icons.check, color: AppColors.primary) : null,
              onTap: () => Navigator.pop(c, s),
            ),
        ]),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFrom) {
        from = picked;
      } else {
        to = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Good morning', style: T.body.copyWith(color: AppColors.textSecondary)),
                Text(s.passengerName.split(' ').first, style: T.h1),
              ]),
            ),
            CircleBtn(Icons.notifications_none,
                onTap: () => push(context, const NotificationsScreen()),
                badge: s.unreadCount > 0 ? Container(width: 9, height: 9, decoration: const BoxDecoration(color: AppColors.danger, shape: BoxShape.circle)) : null),
            const SizedBox(width: 10),
            GestureDetector(onTap: () => PassengerShell.of(context)?.setTab(3), child: AvatarCircle(s.initials)),
          ]),
          const SizedBox(height: 18),
          CardBox(
            padding: const EdgeInsets.all(20),
            radius: 24,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Where are you going?', style: T.h3),
              const SizedBox(height: 14),
              Row(children: [
                Column(children: [
                  const Icon(Icons.radio_button_checked, size: 18, color: AppColors.primary),
                  Container(width: 2, height: 36, color: AppColors.border),
                  const Icon(Icons.place_outlined, size: 20, color: AppColors.danger),
                ]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _place('From', from == 'Kahathuduwa' ? 'Kahathuduwa · near you' : from, () => _pickStop(true)),
                    const Divider(height: 18),
                    _place('To', to, () => _pickStop(false)),
                  ]),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => setState(() {
                    final t = from;
                    from = to;
                    to = t;
                  }),
                  child: const IconTile(Icons.swap_vert, size: 48, radius: 24),
                ),
              ]),
              const SizedBox(height: 14),
              Row(children: [
                _pill(Icons.calendar_today_outlined, 'Today, 10 Dec', () {}),
                const SizedBox(width: 8),
                _pill(Icons.event_seat_outlined, '$seatsWanted seat${seatsWanted > 1 ? 's' : ''}', () => setState(() => seatsWanted = seatsWanted % 4 + 1)),
              ]),
              const SizedBox(height: 16),
              AppButton('Find buses', icon: Icons.search, onPressed: () => push(context, ChooseBusScreen(from: from, to: to))),
            ]),
          ),
          const SizedBox(height: 22),
          Row(children: [
            Expanded(child: Text('Buses near you', style: T.h3)),
            GestureDetector(onTap: () => PassengerShell.of(context)?.setTab(1), child: Text('See all', style: T.labelStrong.copyWith(color: AppColors.primary, fontSize: 14))),
          ]),
          const SizedBox(height: 12),
          for (final b in s.nearBuses) ...[BusCard(bus: b, onTap: () => push(context, const LiveTrackingScreen())), const SizedBox(height: 12)],
        ],
      ),
    );
  }

  Widget _place(String label, String value, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: T.caption),
          const SizedBox(height: 2),
          Text(value, style: T.bodyStrong),
        ]),
      );

  Widget _pill(IconData icon, String text, VoidCallback onTap) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 17, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(text, style: T.label.copyWith(color: AppColors.text)),
          ]),
        ),
      );
}

/// The Figma "Bus Card": route, plate, time at your stop, ETA and free seats.
class BusCard extends StatelessWidget {
  final NearBus bus;
  final VoidCallback? onTap;
  const BusCard({super.key, required this.bus, this.onTap});

  @override
  Widget build(BuildContext context) {
    final seatsText = bus.seatsFree == 0 ? 'Full' : (bus.seatsFree <= 5 ? '${bus.seatsFree} seats left' : '${bus.seatsFree} seats free');
    final seatsColor = bus.seatsFree == 0 ? AppColors.dangerText : (bus.seatsFree <= 5 ? AppColors.warningText : AppColors.successText);
    return CardBox(
      onTap: onTap,
      child: Row(children: [
        const IconTile(Icons.directions_bus_outlined, size: 56, radius: 16),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bus.title, style: T.bodyStrong),
            const SizedBox(height: 3),
            Text('${bus.route} · ${bus.plate} · At your stop ${bus.atStop}', style: T.caption),
            const SizedBox(height: 6),
            Row(children: [
              Icon(Icons.event_seat_outlined, size: 16, color: seatsColor),
              const SizedBox(width: 5),
              Text(seatsText, style: T.label.copyWith(color: seatsColor, fontWeight: FontWeight.w600)),
            ]),
          ]),
        ),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('${bus.eta} min', style: T.h2.copyWith(color: AppColors.primary, fontWeight: FontWeight.w800)),
          Text('away', style: T.caption),
        ]),
      ]),
    );
  }
}
