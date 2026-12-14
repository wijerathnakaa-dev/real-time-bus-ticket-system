import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/art.dart';
import '../../widgets/ui.dart';

/// C9 · Scan ticket. The camera view is simulated: after a moment it "reads"
/// the next booked passenger's QR code. Add the mobile_scanner package for a real camera.
class ScanTicketScreen extends StatefulWidget {
  final bool asTab;
  final bool active;
  const ScanTicketScreen({super.key, this.asTab = false, this.active = true});

  @override
  State<ScanTicketScreen> createState() => _ScanTicketScreenState();
}

class _ScanTicketScreenState extends State<ScanTicketScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _line = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600))..repeat(reverse: true);
  Timer? _timer;
  int? found; // seat number of the ticket that was read
  bool none = false;

  @override
  void initState() {
    super.initState();
    if (widget.active) _scan(rebuild: false);
  }

  @override
  void didUpdateWidget(covariant ScanTicketScreen old) {
    super.didUpdateWidget(old);
    if (widget.active && !old.active) _scan(rebuild: false);
    if (!widget.active) _timer?.cancel();
  }

  void _scan({bool rebuild = true}) {
    _timer?.cancel();
    found = null;
    none = false;
    if (rebuild) setState(() {});
    _timer = Timer(const Duration(milliseconds: 1800), () {
      if (!mounted) return;
      final seat = AppScope.read(context).nextBookedSeat;
      HapticFeedback.mediumImpact();
      setState(() {
        found = seat;
        none = seat == null;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _line.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final info = found == null ? null : s.bookedInfo[found];
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Container(
        color: const Color(0xFF0A1226),
        child: Column(children: [
          SafeArea(bottom: false, child: TopBar('Scan ticket', dark: true, back: !widget.asTab, action: Icons.flashlight_on_outlined, onAction: () => showToast(context, 'Torch on'))),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 250,
                height: 250,
                child: Stack(children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.all(34),
                      child: Opacity(opacity: found != null ? 0.95 : 0.35, child: Container(color: Colors.white, padding: const EdgeInsets.all(8), child: QrCode(info?.ticketId ?? 'scan'))),
                    ),
                  ),
                  const Positioned.fill(child: CustomPaint(painter: _Brackets())),
                  if (found == null && !none)
                    AnimatedBuilder(
                      animation: _line,
                      builder: (_, __) => Positioned(
                        left: 24,
                        right: 24,
                        top: 24 + _line.value * 196,
                        child: Container(height: 3, decoration: BoxDecoration(color: AppColors.accent, boxShadow: [BoxShadow(color: AppColors.accent.withValues(alpha: 0.6), blurRadius: 12)])),
                      ),
                    ),
                ]),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text(found == null && !none ? 'Hold the passenger\'s QR code inside the frame' : '', style: T.label.copyWith(color: Colors.white70)),
          ),
          if (found != null && info != null) _result(context, s, found!, info.ticketId, info.passenger, info.boards, info.alights),
          if (none)
            _sheet(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Row(children: [
                const IconTile(Icons.info_outline, size: 44),
                const SizedBox(width: 12),
                Expanded(child: Text('No more booked passengers to scan on this trip.', style: T.bodyStrong)),
              ]),
              const SizedBox(height: 14),
              AppButton('Scan again', style: BtnStyle.outline, icon: Icons.refresh, onPressed: _scan),
            ])),
        ]),
      ),
    );
  }

  Widget _sheet(Widget child) => Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
        child: SafeArea(top: false, child: child),
      );

  Widget _result(BuildContext context, AppState s, int seat, String id, String name, String from, String to) {
    return _sheet(Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        const IconTile(Icons.check_circle, size: 46, bg: AppColors.successSoft, fg: AppColors.success),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Valid ticket', style: T.h3.copyWith(color: AppColors.successText)),
            Text('$id · $name', style: T.caption.copyWith(fontSize: 13)),
          ]),
        ),
      ]),
      const SizedBox(height: 14),
      Row(children: [
        Expanded(child: StatTile('$seat', 'seat')),
        const SizedBox(width: 10),
        Expanded(flex: 2, child: StatTile('$from → $to', 'stops')),
      ]),
      const SizedBox(height: 14),
      AppButton('Mark seat $seat on board', icon: Icons.check, onPressed: () {
        s.markOnBoard(seat);
        showToast(context, 'Seat $seat is on board');
        _scan();
      }),
      const SizedBox(height: 10),
      AppButton('Scan next ticket', style: BtnStyle.outline, icon: Icons.qr_code_scanner, onPressed: _scan),
    ]));
  }
}

class _Brackets extends CustomPainter {
  const _Brackets();

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = AppColors.accent
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    const l = 42.0;
    final w = s.width, h = s.height;
    canvas.drawPath(Path()..moveTo(0, l)..lineTo(0, 0)..lineTo(l, 0), p);
    canvas.drawPath(Path()..moveTo(w - l, 0)..lineTo(w, 0)..lineTo(w, l), p);
    canvas.drawPath(Path()..moveTo(0, h - l)..lineTo(0, h)..lineTo(l, h), p);
    canvas.drawPath(Path()..moveTo(w - l, h)..lineTo(w, h)..lineTo(w, h - l), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
