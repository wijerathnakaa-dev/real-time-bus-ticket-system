import 'package:flutter/material.dart';

import '../../widgets/ui.dart';
import 'home_tab.dart';
import 'live_map_tab.dart';
import 'my_tickets_tab.dart';
import 'profile_tab.dart';

/// Passenger mode: Home, Live map, Tickets and Profile tabs.
class PassengerShell extends StatefulWidget {
  final int initialTab;
  const PassengerShell({super.key, this.initialTab = 0});

  static PassengerShellState? of(BuildContext context) => context.findAncestorStateOfType<PassengerShellState>();

  @override
  State<PassengerShell> createState() => PassengerShellState();
}

class PassengerShellState extends State<PassengerShell> {
  late int tab = widget.initialTab;

  void setTab(int i) => setState(() => tab = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: tab, sizing: StackFit.expand, children: const [HomeTab(), LiveMapTab(), MyTicketsTab(), ProfileTab()]),
      bottomNavigationBar: AppTabBar(
        index: tab,
        onTap: setTab,
        items: const [
          TabItemData(Icons.home_outlined, 'Home'),
          TabItemData(Icons.map_outlined, 'Live map'),
          TabItemData(Icons.confirmation_number_outlined, 'Tickets'),
          TabItemData(Icons.person_outline, 'Profile'),
        ],
      ),
    );
  }
}
