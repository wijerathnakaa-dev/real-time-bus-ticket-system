import 'package:flutter/material.dart';

import '../../widgets/ui.dart';
import 'sales_tab.dart';
import 'scan_ticket_screen.dart';
import 'trip_dashboard_tab.dart';
import 'update_seats_tab.dart';

/// Conductor mode: Trip, Seats, Scan and Sales tabs.
class ConductorShell extends StatefulWidget {
  const ConductorShell({super.key});

  static ConductorShellState? of(BuildContext context) => context.findAncestorStateOfType<ConductorShellState>();

  @override
  State<ConductorShell> createState() => ConductorShellState();
}

class ConductorShellState extends State<ConductorShell> {
  int tab = 0;

  void setTab(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: tab,
        sizing: StackFit.expand,
        children: [
          const TripDashboardTab(),
          const UpdateSeatsTab(),
          ScanTicketScreen(asTab: true, active: tab == 2),
          const SalesTab(),
        ],
      ),
      bottomNavigationBar: AppTabBar(
        index: tab,
        onTap: setTab,
        items: const [
          TabItemData(Icons.directions_bus_outlined, 'Trip'),
          TabItemData(Icons.event_seat_outlined, 'Seats'),
          TabItemData(Icons.qr_code_scanner, 'Scan'),
          TabItemData(Icons.payments_outlined, 'Sales'),
        ],
      ),
    );
  }
}
