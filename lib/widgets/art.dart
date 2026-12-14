import 'package:flutter/material.dart';

import '../core/theme.dart';

/// QR-style ticket code. It is drawn from the ticket number so every ticket looks
/// different. For real scanning, replace with the qr_flutter package.
class QrCode extends StatelessWidget {
  final String data;
  final double size;
  const QrCode(this.data, {super.key, this.size = 160});

  @override
  Widget build(BuildContext context) => SizedBox(width: size, height: size, child: CustomPaint(painter: _QrPainter(data)));
}

class _QrPainter extends CustomPainter {
  final String data;
  _QrPainter(this.data);

  @override
  void paint(Canvas canvas, Size s) {
    const n = 25;
    final cell = s.width / n;
    final dark = Paint()..color = AppColors.text;
    canvas.drawRect(Offset.zero & s, Paint()..color = Colors.white);
    var seed = 0;
    for (final c in data.codeUnits) {
      seed = (seed * 31 + c) & 0x7fffffff;
    }
    int next() {
      seed = (seed * 1103515245 + 12345) & 0x7fffffff;
      return seed;
    }

    bool inFinder(int x, int y) => (x < 8 && y < 8) || (x >= n - 8 && y < 8) || (x < 8 && y >= n - 8);
    for (var y = 0; y < n; y++) {
      for (var x = 0; x < n; x++) {
        if (inFinder(x, y)) continue;
        if (next() % 100 < 47) canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell + 0.4, cell + 0.4), dark);
      }
    }
    void finder(int fx, int fy) {
      canvas.drawRect(Rect.fromLTWH(fx * cell, fy * cell, cell * 7, cell * 7), dark);
      canvas.drawRect(Rect.fromLTWH((fx + 1) * cell, (fy + 1) * cell, cell * 5, cell * 5), Paint()..color = Colors.white);
      canvas.drawRect(Rect.fromLTWH((fx + 2) * cell, (fy + 2) * cell, cell * 3, cell * 3), dark);
    }

    finder(0, 0);
    finder(n - 7, 0);
    finder(0, n - 7);
  }

  @override
  bool shouldRepaint(covariant _QrPainter old) => old.data != data;
}

/// Side view of the expressway coach (the Figma "Illustration / Coach").
class CoachArt extends StatelessWidget {
  final double width;
  const CoachArt({super.key, this.width = 190});

  @override
  Widget build(BuildContext context) => SizedBox(width: width, height: width * 0.42, child: CustomPaint(painter: _CoachPainter()));
}

class _CoachPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    // ground shadow
    canvas.drawOval(Rect.fromLTWH(w * 0.04, h * 0.86, w * 0.92, h * 0.12), Paint()..color = AppColors.text.withValues(alpha: 0.08));
    // body
    final body = RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.02, h * 0.04, w * 0.96, h * 0.74),
        topLeft: Radius.circular(h * 0.16), bottomLeft: Radius.circular(h * 0.1), topRight: Radius.circular(h * 0.22), bottomRight: Radius.circular(h * 0.1));
    canvas.drawRRect(body, Paint()..color = Colors.white);
    canvas.drawRRect(
        body,
        Paint()
          ..color = const Color(0xFFCBD3E1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
    // windows
    final win = Paint()..color = AppColors.navy;
    final ww = w * 0.13, wh = h * 0.24, top = h * 0.14;
    for (var i = 0; i < 5; i++) {
      final x = w * 0.07 + i * (ww + w * 0.025);
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, top, i == 4 ? ww * 0.65 : ww, wh), Radius.circular(h * 0.05)), win);
    }
    canvas.drawRRect(
        RRect.fromRectAndCorners(Rect.fromLTWH(w * 0.86, top, w * 0.09, wh), topLeft: Radius.circular(h * 0.04), topRight: Radius.circular(h * 0.14), bottomLeft: Radius.circular(h * 0.04)),
        win);
    // stripes
    canvas.drawRect(Rect.fromLTWH(w * 0.02, h * 0.47, w * 0.96, h * 0.08), Paint()..color = AppColors.primary);
    canvas.drawRect(Rect.fromLTWH(w * 0.02, h * 0.56, w * 0.96, h * 0.03), Paint()..color = AppColors.accent);
    // door
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.79, h * 0.14, w * 0.035, h * 0.56), Radius.circular(h * 0.03)), win);
    // lights
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * 0.9, h * 0.06, w * 0.06, h * 0.035), const Radius.circular(3)), Paint()..color = AppColors.accent);
    canvas.drawCircle(Offset(w * 0.965, h * 0.66), h * 0.025, Paint()..color = AppColors.accent);
    // wheels
    for (final cx in [w * 0.22, w * 0.76]) {
      canvas.drawCircle(Offset(cx, h * 0.78), h * 0.13, Paint()..color = AppColors.navy);
      canvas.drawCircle(Offset(cx, h * 0.78), h * 0.05, Paint()..color = Colors.white);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// The yellow CityBus Go mark.
class BrandMark extends StatelessWidget {
  final double size;
  const BrandMark({super.key, this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(size * 0.27)),
        child: Icon(Icons.directions_bus_rounded, color: AppColors.navy, size: size * 0.56),
      );
}

/// Faint expressway line behind dark hero areas.
class RouteTexture extends StatelessWidget {
  const RouteTexture({super.key});

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _RouteTexturePainter(), size: Size.infinite);
}

class _RouteTexturePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(s.width * 0.72, -10)
      ..quadraticBezierTo(s.width * 0.6, s.height * 0.55, s.width * 0.22, s.height + 10);
    canvas.drawPath(
        p,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.06)
          ..strokeWidth = 26
          ..style = PaintingStyle.stroke);
    canvas.drawPath(
        p,
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.45)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke);
    final m = p.computeMetrics().first;
    for (final t in [0.12, 0.5]) {
      final pt = m.getTangentForOffset(m.length * t)!.position;
      canvas.drawCircle(pt, 8, Paint()..color = AppColors.navy);
      canvas.drawCircle(
          pt,
          8,
          Paint()
            ..color = AppColors.primary.withValues(alpha: 0.7)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 3);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
