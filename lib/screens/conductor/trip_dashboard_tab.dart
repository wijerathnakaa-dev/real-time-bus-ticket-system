import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/ui.dart';
import '../auth/sign_in_screen.dart';
import 'conductor_shell.dart';
import 'issue_ticket_screen.dart';
import 'trip_timeline_screen.dart';

/// C6 · Trip dashboard: where the bus is, how full it is, what to do next.
class TripDashboardTab extends StatelessWidget {
  const TripDashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final boarding = [for (final e in s.bookedInfo.entries) if (s.seats[e.key]!.name == 'booked' && e.value.boards == 'Kahathuduwa') e.key]..sort();
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            decoration: const BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.vertical(bottom: Radius.circular(28))),
            padding: EdgeInsets.fromLTRB(20, MediaQuery.of(context).padding.top + 14, 20, 22),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                GestureDetector(
                  onLongPress: () {
                    s.signOut();
                    goHome(context, const SignInScreen());
                  },
                  child: AvatarCircle(s.initials, size: 46),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Conductor', style: T.caption.copyWith(color: Colors.white60)),
                    Text(s.conductorName, style: T.bodyStrong.copyWith(color: Colors.white)),
                  ]),
                ),
                GestureDetector(
                  onTap: s.toggleGps,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(999)),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(s.sharingGps ? Icons.sensors : Icons.sensors_off, size: 18, color: s.sharingGps ? AppColors.accent : Colors.white54),
                      const SizedBox(width: 6),
                      Text(s.sharingGps ? 'Sharing GPS' : 'GPS off', style: T.labelStrong.copyWith(color: Colors.white)),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 16),
              Text('${AppState.routeCode} · ${AppState.plate}', style: T.overline.copyWith(color: Colors.white60)),
              const SizedBox(height: 4),
              Text('Makumbura → Galle', style: T.h1.copyWith(color: Colors.white)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(18)),
                child: Row(children: [
                  const IconTile(Icons.place_outlined, size: 46, bg: AppColors.accent, fg: AppColors.navy, radius: 14),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(s.departed ? 'Left' : 'Now at', style: T.caption.copyWith(color: Colors.white60)),
                      Text('Kahathuduwa', style: T.h3.copyWith(color: Colors.white)),
                    ]),
                  ),
                  Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text('Next stop', style: T.caption.copyWith(color: Colors.white60)),
                    Text('Gelanigama · 12 min', style: T.labelStrong.copyWith(color: AppColors.accent)),
                  ]),
                ]),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: StatTile('${s.onBoardCount}', 'on board', valueColor: Colors.white, bg: Colors.white.withValues(alpha: 0.08), labelColor: Colors.white60)),
                const SizedBox(width: 10),
                Expanded(child: StatTile('${s.bookedCount}', 'booked', valueColor: AppColors.accent, bg: Colors.white.withValues(alpha: 0.08), labelColor: Colors.white60)),
                const SizedBox(width: 10),
                Expanded(child: StatTile('${s.freeCount}', 'free', valueColor: const Color(0xFF4ADE80), bg: Colors.white.withValues(alpha: 0.08), labelColor: Colors.white60)),
              ]),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(children: [
              if (boarding.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  margin: const EdgeInsets.only(bottom: 14),
                  decoration: BoxDecoration(color: AppColors.accentSoft, borderRadius: BorderRadius.circular(18)),
                  child: Row(children: [
                    const IconTile(Icons.groups_outlined, size: 44, bg: AppColors.accent, fg: AppColors.navy),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('${boarding.length} passenger${boarding.length > 1 ? 's' : ''} board here', style: T.bodyStrong),
                        Text('Seats ${_join(boarding)} ${boarding.length > 1 ? 'were' : 'was'} booked in the app', style: T.caption.copyWith(color: AppColors.warningText)),
                      ]),
                    ),
                    AppButton('View', style: BtnStyle.dark, small: true, expand: false, onPressed: () => ConductorShell.of(context)?.setTab(1)),
                  ]),
                ),
              GridView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 12, crossAxisSpacing: 12, mainAxisExtent: 132),
                children: [
                  _Action(Icons.confirmation_number_outlined, 'Issue ticket', 'Cash or card', onTap: () => push(context, const IssueTicketScreen())),
                  _Action(Icons.qr_code_scanner, 'Scan QR', 'Check app tickets', onTap: () => ConductorShell.of(context)?.setTab(2)),
                  _Action(Icons.event_seat_outlined, 'Update seats', 'Who got on or off', onTap: () => ConductorShell.of(context)?.setTab(1)),
                  _Action(Icons.check_circle_outline, s.departed ? 'Departed' : 'Confirm departure', s.departed ? 'Time saved' : 'Leaving Kahathuduwa',
                      accent: true, onTap: () => push(context, const TripTimelineScreen())),
                ],
              ),
            ]),
          ),
        ],
      ),
    );
  }

  static String _join(List<int> seats) {
    if (seats.length == 1) return '${seats.first}';
    return '${seats.sublist(0, seats.length - 1).join(', ')} and ${seats.last}';
  }
}

class _Action extends StatelessWidget {
  final IconData icon;
  final String title;
  final String sub;
  final bool accent;
  final VoidCallback onTap;
  const _Action(this.icon, this.title, this.sub, {this.accent = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return CardBox(
      onTap: onTap,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        IconTile(icon, size: 48, bg: accent ? AppColors.accent : AppColors.primarySoft, fg: accent ? AppColors.navy : AppColors.primary, radius: 14),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: T.bodyStrong, maxLines: 1, overflow: TextOverflow.ellipsis),
          Text(sub, style: T.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ]),
    );
  }
}
