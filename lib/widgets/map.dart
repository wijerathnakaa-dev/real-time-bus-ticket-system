import 'package:flutter/material.dart';

import '../core/theme.dart';

/// A bus drawn on the map. [t] is how far along the route it is (0 = top, 1 = bottom).
class MapBus {
  final double t;
  final String label;
  final bool faded;
  final bool highlight;
  const MapBus(this.t, this.label, {this.faded = false, this.highlight = false});
}

class MapStop {
  final double t;
  final String name;
  const MapStop(this.t, this.name);
}

/// Stylised Southern Expressway map (the Figma "Map / Expressway" component),
/// drawn in code so no Maps API key is needed. Swap for google_maps_flutter later.
class ExpresswayMap extends StatelessWidget {
  final List<MapBus> buses;
  final List<MapStop> stops;
  final double? youAt; // route position the passenger is near
  final ValueChanged<String>? onBusTap;

  const ExpresswayMap({
    super.key,
    this.buses = const [],
    this.stops = const [
      MapStop(0.12, 'Makumbura'),
      MapStop(0.36, 'Kahathuduwa'),
      MapStop(0.56, 'Gelanigama'),
      MapStop(0.74, 'Dodangoda'),
      MapStop(0.9, 'Welipenna'),
    ],
    this.youAt,
    this.onBusTap,
  });

  static Path routePath(Size s) {
    final pts = [
      Offset(s.width * 0.98, -s.height * 0.06),
      Offset(s.width * 0.86, s.height * 0.16),
      Offset(s.width * 0.74, s.height * 0.36),
      Offset(s.width * 0.6, s.height * 0.55),
      Offset(s.width * 0.42, s.height * 0.74),
      Offset(s.width * 0.22, s.height * 0.92),
      Offset(s.width * 0.08, s.height * 1.08),
    ];
    final p = Path()..moveTo(pts[0].dx, pts[0].dy);
    for (var i = 1; i < pts.length - 1; i++) {
      final mid = Offset((pts[i].dx + pts[i + 1].dx) / 2, (pts[i].dy + pts[i + 1].dy) / 2);
      p.quadraticBezierTo(pts[i].dx, pts[i].dy, mid.dx, mid.dy);
    }
    p.lineTo(pts.last.dx, pts.last.dy);
    return p;
  }

  static Offset pointAt(Size s, double t) {
    final metric = routePath(s).computeMetrics().first;
    final tan = metric.getTangentForOffset(metric.length * t.clamp(0.0, 1.0));
    return tan?.position ?? Offset.zero;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      final size = Size(c.maxWidth, c.maxHeight);
      final children = <Widget>[Positioned.fill(child: CustomPaint(painter: _MapPainter(stops)))];
      if (youAt != null) {
        final p = pointAt(size, youAt!) + const Offset(-40, 10);
        children.add(Positioned(left: p.dx - 22, top: p.dy - 22, child: const _YouDot()));
      }
      for (final b in buses) {
        final p = pointAt(size, b.t);
        children.add(Positioned(
          left: p.dx - 22,
          top: p.dy - 22,
          child: GestureDetector(
            onTap: onBusTap == null ? null : () => onBusTap!(b.label),
            child: Opacity(opacity: b.faded ? 0.45 : 1, child: _BusMarker(highlight: b.highlight)),
          ),
        ));
        if (b.label.isNotEmpty) {
          final left = p.dx < size.width * 0.55;
          children.add(Positioned(
            left: left ? p.dx + 28 : null,
            right: left ? null : size.width - p.dx + 28,
            top: p.dy - 15,
            child: Opacity(opacity: b.faded ? 0.75 : 1, child: MapLabel(b.label)),
          ));
        }
      }
      return ClipRect(child: Stack(children: children));
    });
  }
}

class MapLabel extends StatelessWidget {
  final String text;
  const MapLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: AppColors.navy, borderRadius: BorderRadius.circular(10)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6, decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: T.caption.copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
      ]),
    );
  }
}

class _BusMarker extends StatelessWidget {
  final bool highlight;
  const _BusMarker({this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.accent,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(color: (highlight ? AppColors.warning : AppColors.navy).withValues(alpha: highlight ? 0.6 : 0.25), blurRadius: highlight ? 0 : 8, spreadRadius: highlight ? 4 : 0, offset: highlight ? Offset.zero : const Offset(0, 3)),
        ],
      ),
      child: const Icon(Icons.directions_bus_rounded, size: 22, color: AppColors.navy),
    );
  }
}

class _YouDot extends StatelessWidget {
  const _YouDot();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: AppColors.primary.withValues(alpha: 0.16), shape: BoxShape.circle),
      child: Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(color: AppColors.primary, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3)),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  final List<MapStop> stops;
  _MapPainter(this.stops);

  void _label(Canvas canvas, String text, Offset at, {double size = 12, Color color = AppColors.textSecondary, FontWeight w = FontWeight.w500}) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: TextStyle(fontFamily: 'PlusJakartaSans', fontSize: size, color: color, fontWeight: w)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, at);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    canvas.drawRect(Offset.zero & s, Paint()..color = AppColors.mapLand);
    // river on the left
    final water = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.1, 0)
      ..quadraticBezierTo(w * 0.16, h * 0.45, w * 0.06, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(water, Paint()..color = AppColors.mapWater);
    // parks
    final park = Paint()..color = AppColors.mapPark;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.2, h * 0.12, w * 0.3, h * 0.14), const Radius.circular(28)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.78, h * 0.62, w * 0.3, h * 0.12), const Radius.circular(28)), park);
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.56, h * 0.86, w * 0.24, h * 0.1), const Radius.circular(24)), park);
    // local roads
    final road = Paint()
      ..color = AppColors.mapRoad
      ..strokeWidth = 7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(0, h * 0.08), Offset(w, h * 0.1), road);
    canvas.drawLine(Offset(0, h * 0.3), Offset(w, h * 0.33), road);
    canvas.drawLine(Offset(0, h * 0.52), Offset(w, h * 0.5), road);
    canvas.drawLine(Offset(w * 0.28, h * 0.7), Offset(w, h * 0.68), road);
    canvas.drawLine(Offset(0, h * 0.85), Offset(w, h * 0.88), road);
    canvas.drawLine(Offset(w * 0.3, 0), Offset(w * 0.32, h * 0.6), road);
    canvas.drawLine(Offset(w * 0.68, h * 0.45), Offset(w * 0.7, h), road);
    // town names
    _label(canvas, 'Panadura', Offset(w * 0.2, h * 0.2), size: 11, color: AppColors.textMuted);
    _label(canvas, 'Horana', Offset(w * 0.86, h * 0.36), size: 11, color: AppColors.textMuted);
    _label(canvas, 'Kalutara', Offset(w * 0.17, h * 0.58), size: 11, color: AppColors.textMuted);
    // expressway: yellow band with the blue route line on top
    final route = ExpresswayMap.routePath(s);
    canvas.drawPath(
        route,
        Paint()
          ..color = AppColors.accent.withValues(alpha: 0.9)
          ..strokeWidth = 16
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round);
    canvas.drawPath(
        route,
        Paint()
          ..color = AppColors.primary
          ..strokeWidth = 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round);
    // stops
    final metric = route.computeMetrics().first;
    for (final st in stops) {
      final p = metric.getTangentForOffset(metric.length * st.t)!.position;
      canvas.drawCircle(p, 9, Paint()..color = AppColors.primary);
      canvas.drawCircle(p, 5.5, Paint()..color = Colors.white);
      _label(canvas, st.name, p + const Offset(14, -8), size: 12, color: AppColors.textSecondary, w: FontWeight.w600);
    }
  }

  @override
  bool shouldRepaint(covariant _MapPainter old) => old.stops != stops;
}

