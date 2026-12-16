import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/campus_level.dart';
import '../theme.dart';

/// Peta kampus Fasilkom TI USU: Jl. Alumni di atas, Jl. Universitas di kanan,
/// gerbang masuk/keluar bersama di Jl. Universitas, jalur hijau (masuk) lewat
/// sisi dalam, jalur merah (keluar) lewat sisi luar, parkir (P) di kiri.
class CampusMapCanvas extends StatelessWidget {
  const CampusMapCanvas({
    super.key,
    required this.bikes,
    required this.parked,
    this.onTapBike,
  });

  final List<CampusBike> bikes;
  final List<CampusBike> parked;
  final ValueChanged<CampusBike>? onTapBike;

  CampusBike? _pick(Offset art) {
    CampusBike? best;
    double bestDistance = 16;
    for (final CampusBike bike in bikes) {
      final double d = (bike.position - art).distance;
      if (d < bestDistance) {
        bestDistance = d;
        best = bike;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = constraints.maxWidth / kCampusW;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) {
            final CampusBike? bike = _pick(details.localPosition / scale);
            if (bike != null) onTapBike?.call(bike);
          },
          child: CustomPaint(
            painter: _CampusPainter(bikes: bikes, parked: parked),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _Building {
  const _Building(this.x, this.y, this.w, this.h, this.label);

  final double x;
  final double y;
  final double w;
  final double h;
  final String label;
}

const List<_Building> _buildings = <_Building>[
  _Building(22, 27, 54, 15, 'TEN COFFEE'),
  _Building(156, 40, 46, 21, 'FASILKOM'),
  _Building(226, 41, 26, 35, 'PENDOPO'),
  _Building(18, 113, 68, 27, 'MAGISTER'),
  _Building(102, 120, 92, 27, 'DIREKTORAT SI'),
  _Building(206, 125, 44, 31, 'S3 ILMU\nKOMPUTER'),
  _Building(34, 143, 42, 13, 'USU PRESS'),
];

class _CampusPainter extends CustomPainter {
  _CampusPainter({required this.bikes, required this.parked});

  final List<CampusBike> bikes;
  final List<CampusBike> parked;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / kCampusW;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(s);

    final Paint paint = Paint()..isAntiAlias = false;
    void rect(Color color, double x, double y, double w, double h) {
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);
    }

    _ground(rect);
    _grass(rect);
    _roads(rect);
    _corridor(rect);
    _field(rect);
    _lot(rect);
    _buildings3d(rect);
    _lanes(canvas);
    _gate(rect);

    for (final CampusBike bike in parked) {
      _sprite(canvas, rect, kSlots[bike.slot], -math.pi / 2, bike.color);
    }

    for (final CampusBike bike in bikes) {
      final Offset p = bike.position;
      if (bike.flash > 0) {
        final Paint ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..isAntiAlias = false
          ..color = AppColors.good.withValues(alpha: bike.flash.clamp(0.0, 1.0));
        canvas.drawRect(Rect.fromCenter(center: p, width: 20, height: 20), ring);
      }
      _sprite(canvas, rect, p, bike.angle, bike.color, rider: true);
      if (bike.wrong) {
        // Balon tanda seru merah di atas motor yang salah jalur.
        final double bx = p.dx - 5;
        final double by = p.dy - 22;
        rect(AppColors.black, bx - 1.5, by - 1.5, 13, 15);
        rect(AppColors.bad, bx, by, 10, 12);
        rect(const Color(0xFFFFD9D6), bx + 1, by + 1, 8, 1);
        rect(Colors.white, bx + 4, by + 2.5, 2, 4.5);
        rect(Colors.white, bx + 4, by + 8.5, 2, 2);
        // Ekor balon kecil mengarah ke motor.
        rect(AppColors.bad, p.dx - 1.5, by + 12, 3, 3);
      }
    }

    _labels(canvas);
    canvas.restore();
  }

  void _ground(void Function(Color, double, double, double, double) rect) {
    rect(const Color(0xFFDCE2EA), 0, 0, 288, kCampusH);
  }

  void _grass(void Function(Color, double, double, double, double) rect) {
    // Taman dan pepohonan di tepi kampus.
    rect(const Color(0xFF6E9160), 0, 22, 8, 132);
    rect(const Color(0xFF6E9160), 0, 156, 256, 24);
    rect(const Color(0xFF7DA36C), 0, 156, 256, 2);

    const List<Offset> trees = <Offset>[
      Offset(4, 60),
      Offset(4, 96),
      Offset(16, 164),
      Offset(88, 168),
      Offset(140, 170),
      Offset(190, 168),
      Offset(244, 164),
      Offset(230, 174),
      Offset(66, 174),
    ];
    for (final Offset t in trees) {
      rect(const Color(0xFF3D5A38), t.dx - 5, t.dy + 1, 10, 4);
      rect(const Color(0xFF4E7443), t.dx - 4, t.dy - 4, 8, 8);
      rect(const Color(0xFF63915A), t.dx - 3, t.dy - 5, 6, 5);
    }
  }

  void _roads(void Function(Color, double, double, double, double) rect) {
    const Color road = Color(0xFF98A5B8);
    const Color kerb = Color(0xFFC6D0DD);
    const Color mark = Color(0xFFE9EDF4);

    // Jl. Alumni (atas).
    rect(road, 0, 0, 288, 20);
    rect(kerb, 0, 19, 288, 1);
    for (double x = 6; x < 284; x += 16) {
      if (x > 92 && x < 186) continue;
      rect(mark, x, 15, 8, 2);
    }

    // Jl. Universitas (kanan), menyambung ke Jl. Alumni.
    rect(road, 258, 0, 30, kCampusH);
    rect(kerb, 258, 20, 1, kCampusH - 20);
    for (double y = 26; y < kCampusH - 6; y += 16) {
      rect(mark, 271, y, 2, 8);
    }
  }

  void _corridor(void Function(Color, double, double, double, double) rect) {
    // Jalan internal kampus: mulut gerbang bersama + lintasan memutar gedung.
    const Color yardRoad = Color(0xFFAAB6C7);
    const Color edge = Color(0xFFC9D3DF);

    rect(yardRoad, 203, 94, 55, 15);
    rect(edge, 203, 93, 55, 1);
    rect(edge, 203, 109, 55, 1);

    rect(yardRoad, 203, 22, 16, 87);
    rect(yardRoad, 140, 63, 79, 13);
    rect(yardRoad, 140, 25, 13, 51);
    rect(yardRoad, 98, 21, 121, 15);

    // Pembatas jalan internal supaya tetap terbaca sebagai jalan.
    rect(edge, 203, 22, 1, 72);
    rect(edge, 140, 63, 1, 13);
    rect(edge, 140, 75, 66, 1);
    rect(edge, 98, 21, 123, 1);
  }

  void _field(void Function(Color, double, double, double, double) rect) {
    // Lapangan futsal Fasilkom di kiri atas.
    rect(const Color(0xFF8FA86C), 10, 48, 62, 36);
    rect(const Color(0xFF7C9A60), 13, 51, 56, 30);
    rect(const Color(0xFFE9EDF4), 16, 54, 50, 1);
    rect(const Color(0xFFE9EDF4), 16, 77, 50, 1);
    rect(const Color(0xFFE9EDF4), 16, 54, 1, 24);
    rect(const Color(0xFFE9EDF4), 65, 54, 1, 24);
    rect(const Color(0xFFE9EDF4), 41, 54, 1, 24);
    rect(const Color(0xFFE9EDF4), 30, 61, 22, 12);
  }

  void _lot(void Function(Color, double, double, double, double) rect) {
    // Parkir di kiri dengan lambang P.
    rect(const Color(0xFF7B8596), 86, 36, 50, 36);
    rect(const Color(0xFF9AA5B6), 86, 36, 50, 1);
    rect(const Color(0xFFE9EDF4), 86, 71, 50, 1);
    for (final Offset slot in kSlots) {
      rect(const Color(0xFFE9EDF4), slot.dx - 9, slot.dy - 7, 1, 15);
      rect(const Color(0xFFE9EDF4), slot.dx + 8, slot.dy - 7, 1, 15);
      rect(const Color(0xFFE9EDF4), slot.dx - 9, slot.dy + 7, 17, 1);
    }
  }

  void _buildings3d(
    void Function(Color, double, double, double, double) rect,
  ) {
    for (final _Building b in _buildings) {
      rect(const Color(0x33000000), b.x + 2, b.y + 2, b.w, b.h);
      rect(const Color(0xFFE7EBF2), b.x, b.y, b.w, b.h);
      rect(const Color(0xFF8F99A9), b.x, b.y, b.w, 1);
      rect(const Color(0xFF8F99A9), b.x, b.y + b.h - 1, b.w, 1);
      rect(const Color(0xFF8F99A9), b.x, b.y, 1, b.h);
      rect(const Color(0xFF8F99A9), b.x + b.w - 1, b.y, 1, b.h);
      rect(const Color(0xFFD3D9E4), b.x + 3, b.y + 3, b.w - 6, b.h - 6);
      for (double wx = b.x + 5; wx < b.x + b.w - 6; wx += 8) {
        for (double wy = b.y + 5; wy < b.y + b.h - 5; wy += 8) {
          rect(const Color(0xFF9BA6B6), wx, wy, 3, 3);
        }
      }
    }
  }

  void _lanes(Canvas canvas) {
    _lane(canvas, kEntryLane, kLaneIn);
    _lane(canvas, kExitLane, kLaneOut);
  }

  void _lane(Canvas canvas, List<Offset> points, Color color) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = false
      ..color = color.withValues(alpha: 0.96);

    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);

    final double total = laneLength(points);
    final Paint arrow = Paint()
      ..isAntiAlias = false
      ..color = const Color(0xFFF7F4E6);
    for (double d = 10; d < total - 6; d += 24) {
      final Offset p = pointOnLane(points, d);
      final double a = angleOnLane(points, d);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a);
      final Path tri = Path()
        ..moveTo(2.4, 0)
        ..lineTo(-2.4, -2.6)
        ..lineTo(-2.4, 2.6)
        ..close();
      canvas.drawPath(tri, arrow);
      canvas.restore();
    }
  }

  void _gate(void Function(Color, double, double, double, double) rect) {
    // Gerbang masuk/keluar bersama di mulut jalan dari Jl. Universitas.
    rect(const Color(0xFF37404F), 251, 91, 2, 3);
    rect(const Color(0xFF37404F), 251, 108, 2, 3);
    rect(AppColors.accent, 251, 94, 2, 14);
    rect(const Color(0xFF000000), 251, 97, 2, 2);
    rect(const Color(0xFF000000), 251, 103, 2, 2);
  }

  void _sprite(
    Canvas canvas,
    void Function(Color, double, double, double, double) rect,
    Offset position,
    double angle,
    Color color, {
    bool rider = false,
  }) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle + math.pi / 2);
    rect(const Color(0x55000000), -4, -5, 9, 13);
    rect(const Color(0xFF15161E), -3, -8, 6, 3);
    rect(const Color(0xFF15161E), -3, 5, 6, 3);
    rect(const Color(0xFF2A2C38), -4, -6, 8, 12);
    rect(color, -3, -4, 6, 6);
    rect(const Color(0x66FFFFFF), -3, -4, 1, 5);
    rect(const Color(0xFFFFE9A8), -1, -7, 3, 2);
    rect(const Color(0xFFE33333), -1, 7, 2, 2);
    if (rider) {
      // Pengendara yang membawa motor.
      rect(const Color(0xFFE8B48A), -3, -3, 1, 2);
      rect(const Color(0xFFE8B48A), 2, -3, 1, 2);
      rect(const Color(0xFF3F8FE8), -2, -2, 4, 4);
      rect(const Color(0xFFE8B48A), -1, -4, 2, 2);
      rect(const Color(0xFF15161E), -2, -6, 4, 2);
      rect(const Color(0xFFFFCC33), -2, -6, 4, 1);
    }
    canvas.restore();
  }

  void _labels(Canvas canvas) {
    _label(canvas, 'JL. ALUMNI', 144, 12, 7.5, const Color(0xFF37404F),
        center: true);
    _label(canvas, 'JL. UNIVERSITAS', 283, 86, 6.5, const Color(0xFF37404F),
        vertical: true);
    _label(canvas, 'GERBANG', 235, 119, 5.4, const Color(0xFF37404F),
        center: true);

    // Lambang P parkir yang jelas di sebelah kiri.
    final Paint pPaint = Paint()..isAntiAlias = false;
    pPaint.color = const Color(0xFF000000);
    canvas.drawRect(const Rect.fromLTWH(71.5, 38.5, 13, 13), pPaint);
    pPaint.color = const Color(0xFF2F6FED);
    canvas.drawRect(const Rect.fromLTWH(73, 40, 10, 10), pPaint);
    _label(canvas, 'P', 78, 48.5, 11, Colors.white, center: true);
    _label(canvas, 'PARKIR', 111, 80, 5.2, const Color(0xFF37404F),
        center: true);

    _label(canvas, 'LAPANGAN', 41, 81, 4.8, const Color(0xFF2F4030),
        center: true, bold: true);
    _label(canvas, 'FUTSAL', 41, 86, 4.8, const Color(0xFF2F4030),
        center: true, bold: true);

    for (final _Building b in _buildings) {
      final List<String> lines = b.label.split('\n');
      final double lineH = 5.8;
      final double baseY = b.y + b.h - 4 - (lines.length - 1) * lineH;
      for (int i = 0; i < lines.length; i++) {
        _label(
          canvas,
          lines[i],
          b.x + 4,
          baseY + i * lineH,
          b.h < 16 ? 4.6 : 5.2,
          const Color(0xFF5C6573),
          bold: true,
        );
      }
    }
  }

  void _label(
    Canvas canvas,
    String text,
    double x,
    double y,
    double size,
    Color color, {
    bool vertical = false,
    bool center = false,
    bool bold = false,
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: kFont,
          fontSize: size,
          height: 1,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(x, y);
    if (vertical) canvas.rotate(math.pi / 2);
    final Offset origin = center ? Offset(-painter.width / 2, -size * 0.78) : Offset.zero;
    painter.paint(canvas, origin);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CampusPainter oldDelegate) => true;
}
