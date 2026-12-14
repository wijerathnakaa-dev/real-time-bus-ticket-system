import 'package:flutter/material.dart';

import '../../core/nav.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../data/models.dart';
import '../../widgets/ui.dart';
import 'live_tracking_screen.dart';
import 'ticket_screen.dart';

/// P11 · My tickets: next trip, other upcoming trips and past trips.
class MyTicketsTab extends StatelessWidget {
  const MyTicketsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final next = s.nextTrip;
    final upcoming = s.myTickets.where((t) => t.status == TicketStatus.booked).toList();
    final past = s.myTickets.where((t) => t.status == TicketStatus.completed || t.status == TicketStatus.refunded).toList();
    return SafeArea(
      child: Column(children: [
        TopBar('My tickets', back: false, action: Icons.calendar_month_outlined, onAction: () => showToast(context, 'Filter by date')),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            children: [
              const Overline('Upcoming'),
              if (next != null) _NextTripCard(ticket: next),
              if (next == null)
                CardBox(
                  child: Row(children: [
                    const IconTile(Icons.confirmation_number_outlined),
                    const SizedBox(width: 12),
                    Expanded(child: Text('No ticket for today yet. Book a seat from Home.', style: T.label)),
                  ]),
                ),
              const SizedBox(height: 12),
              for (final t in upcoming) ...[TicketRow(ticket: t), const SizedBox(height: 12)],
              if (past.isNotEmpty) const Overline('Past trips'),
              for (final t in past) ...[TicketRow(ticket: t), const SizedBox(height: 12)],
            ],
          ),
        ),
      ]),
    );
  }
}

class _NextTripCard extends StatelessWidget {
  final Ticket ticket;
  const _NextTripCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${ticket.from} → ${ticket.to}', style: T.h2.copyWith(color: Colors.white)),
              const SizedBox(height: 4),
              Text('Today · ${ticket.dep} → ${ticket.arr} · Seat ${ticket.seat}', style: T.label.copyWith(color: Colors.white70)),
            ]),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(10)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.schedule, size: 16, color: AppColors.navy),
              const SizedBox(width: 4),
              Text('in 4 min', style: T.labelStrong.copyWith(color: AppColors.navy)),
            ]),
          ),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: AppButton('Show QR', style: BtnStyle.accent, small: true, icon: Icons.qr_code_2, onPressed: () => push(context, TicketScreen(ticket: ticket)))),
          const SizedBox(width: 10),
          Expanded(child: AppButton('Track bus', style: BtnStyle.tonal, small: true, icon: Icons.map_outlined, onPressed: () => push(context, const LiveTrackingScreen()))),
        ]),
      ]),
    );
  }
}

/// The Figma "Ticket Row" component.
class TicketRow extends StatelessWidget {
  final Ticket ticket;
  const TicketRow({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final t = ticket;
    final upcoming = t.status == TicketStatus.booked;
    final chip = switch (t.status) {
      TicketStatus.booked => const ChipTag('Booked', tone: Tone.info),
      TicketStatus.completed => const ChipTag('Completed', tone: Tone.neutral),
      TicketStatus.refunded => const ChipTag('Refunded', tone: Tone.warning),
      TicketStatus.valid => const ChipTag('Valid', tone: Tone.success),
    };
    return CardBox(
      onTap: () => push(context, TicketScreen(ticket: t)),
      padding: const EdgeInsets.all(14),
      child: Row(children: [
        Container(
          width: 64,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(color: upcoming ? AppColors.primarySoft : AppColors.background, borderRadius: BorderRadius.circular(14)),
          child: Column(children: [
            Text(dayShort(t.date).toUpperCase(), style: T.overline.copyWith(color: upcoming ? AppColors.primary : AppColors.textSecondary)),
            Text('${t.date.day}', style: T.h2.copyWith(color: upcoming ? AppColors.primary : AppColors.text)),
            Text(monthShort(t.date), style: T.caption.copyWith(color: upcoming ? AppColors.primary : AppColors.textSecondary)),
          ]),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${t.from} → ${t.to}', style: T.bodyStrong),
            const SizedBox(height: 2),
            Text('${t.dep} → ${t.arr} · Seat ${t.seat}', style: T.label),
            Text('${t.route} · ${t.plate}', style: T.caption),
          ]),
        ),
        const SizedBox(width: 8),
        chip,
      ]),
    );
  }
}
