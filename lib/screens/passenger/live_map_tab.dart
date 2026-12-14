import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/map.dart';
import '../../widgets/ui.dart';
import 'home_tab.dart';
import 'live_tracking_screen.dart';

/// P12 · Live map: every bus nearby with free seats on its label.
class LiveMapTab extends StatefulWidget {
  const LiveMapTab({super.key});

  @override
  State<LiveMapTab> createState() => _LiveMapTabState();
}

class _LiveMapTabState extends State<LiveMapTab> {
  int filter = 0;
  static const filters = ['All buses', 'EX 01', 'EX 02', 'Stops near me'];

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final buses = <MapBus>[
      if (filter != 2) MapBus(0.25, 'ND-4521 · ${s.freeCount} free'),
      if (filter != 2) const MapBus(0.66, 'NB-3307 · 3 free'),
      if (filter != 1) const MapBus(0.86, 'NC-7810 · full', faded: true),
    ];
    return Stack(children: [
      Positioned.fill(child: ExpresswayMap(buses: buses, youAt: 0.42, onBusTap: (_) => push(context, const LiveTrackingScreen()))),
      SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
          child: Column(children: [
            Container(
              height: 56,
              padding: const EdgeInsets.only(left: 16, right: 6),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 14)]),
              child: Row(children: [
                const Icon(Icons.search, color: AppColors.textMuted),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(border: InputBorder.none, hintText: 'Search a stop or route', hintStyle: T.body.copyWith(color: AppColors.textMuted)),
                    style: T.body,
                  ),
                ),
                AvatarCircle(s.initials, size: 42),
              ]),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: filters.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => setState(() => filter = i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: i == filter ? AppColors.navy : Colors.white,
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 8)],
                    ),
                    child: Text(filters[i], style: T.labelStrong.copyWith(color: i == filter ? Colors.white : AppColors.text, fontSize: 14)),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
      Positioned(
        right: 16,
        bottom: 150,
        child: CircleBtn(Icons.near_me_outlined, size: 48, onTap: () => showToast(context, 'Centred on your location')),
      ),
      Positioned(
        left: 16,
        right: 16,
        bottom: 16,
        child: BusCard(bus: s.nearBuses.first, onTap: () => push(context, const LiveTrackingScreen())),
      ),
    ]);
  }
}
