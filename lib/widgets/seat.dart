import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/models.dart';

class SeatTile extends StatelessWidget {
  final int number;
  final SeatState state;
  final VoidCallback? onTap;
  final double size;

  const SeatTile({super.key, required this.number, required this.state, this.onTap, this.size = 40});

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color border;
    Color fg;
    switch (state) {
      case SeatState.free:
        bg = Colors.white;
        border = AppColors.success;
        fg = AppColors.successText;
        break;
      case SeatState.booked:
        bg = AppColors.warningSoft;
        border = AppColors.warning;
        fg = AppColors.warningText;
        break;
      case SeatState.occupied:
        bg = AppColors.occupied;
        border = AppColors.occupied;
        fg = Colors.white;
        break;
      case SeatState.selected:
        bg = AppColors.primary;
        border = AppColors.primary;
        fg = Colors.white;
        break;
    }
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: border, width: 1.6),
          boxShadow: state == SeatState.selected ? [BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 10, offset: const Offset(0, 3))] : null,
        ),
        child: Text('$number', style: T.labelStrong.copyWith(color: fg, fontSize: 13)),
      ),
    );
  }
}

class SeatLegend extends StatelessWidget {
  const SeatLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget item(SeatState s, String label) => Row(mainAxisSize: MainAxisSize.min, children: [
          SizedBox(width: 14, height: 14, child: FittedBox(child: SeatTile(number: 0, state: s, size: 40))),
          const SizedBox(width: 6),
          Text(label, style: T.caption.copyWith(color: AppColors.textSecondary)),
        ]);
    return Wrap(spacing: 14, runSpacing: 6, children: [
      item(SeatState.free, 'Free'),
      item(SeatState.booked, 'Booked'),
      item(SeatState.occupied, 'On board'),
      item(SeatState.selected, 'Yours'),
    ]);
  }
}

/// 2 + 2 coach layout with the row number in the aisle; the back row has 5 seats.
class SeatMap extends StatelessWidget {
  final int seatCount;
  final SeatState Function(int) stateOf;
  final void Function(int)? onTap;
  final double seatSize;

  const SeatMap({super.key, required this.seatCount, required this.stateOf, this.onTap, this.seatSize = 40});

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    final fullRows = (seatCount - 5) ~/ 4; // last row is a bench of 5
    for (var r = 0; r < fullRows; r++) {
      final b = r * 4;
      rows.add(Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _seat(b + 1),
            SizedBox(width: seatSize * 0.25),
            _seat(b + 2),
            SizedBox(width: seatSize * 0.95, child: Text('${r + 1}', textAlign: TextAlign.center, style: T.caption)),
            _seat(b + 3),
            SizedBox(width: seatSize * 0.25),
            _seat(b + 4),
          ],
        ),
      ));
    }
    final start = fullRows * 4 + 1;
    final gap = (seatSize * 2 + seatSize * 0.25 * 2 + seatSize * 0.95 + seatSize * 2 - seatSize * 5) / 4;
    rows.add(Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 5; i++) ...[if (i > 0) SizedBox(width: gap), _seat(start + i)],
      ],
    ));
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            children: [
              _tag(Icons.arrow_back, 'Door'),
              Expanded(child: Text('FRONT', textAlign: TextAlign.center, style: T.overline)),
              _tag(Icons.person_outline, 'Driver'),
            ],
          ),
        ),
        ...rows,
      ],
    );
  }

  Widget _seat(int n) => SeatTile(number: n, state: stateOf(n), size: seatSize, onTap: onTap == null ? null : () => onTap!(n));

  Widget _tag(IconData icon, String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(999)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 13, color: AppColors.textMuted),
          const SizedBox(width: 4),
          Text(label, style: T.caption.copyWith(fontSize: 11)),
        ]),
      );
}
