import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/campus_level.dart';
import '../theme.dart';

/// Peta kampus Fasilkom TI USU: denah gedung, lapangan, parkir belakang,
/// dan dua jalur (hijau masuk, merah keluar).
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
    double bestDistance = 15;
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
  _Building(8, 44, 56, 30, 'TEN COFFEE'),
  _Building(128, 50, 68, 22, 'FASILKOM'),
  _Building(210, 46, 38, 26, 'PENDOPO'),
  _Building(24, 122, 64, 30, 'MAGISTER'),
  _Building(100, 112, 88, 34, 'DIREKTORAT'),
  _Building(150, 158, 46, 22, 'S3'),
  _Building(52, 166, 44, 18, 'USU PRESS'),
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
    _roads(rect);
    _field(rect);
    _lot(rect);
    _buildings3d(rect);
    _lanes(canvas);
    _gates(rect);

    for (final CampusBike bike in parked) {
      _sprite(canvas, rect, kSlots[bike.slot], -math.pi / 2, bike.color);
    }

    for (final CampusBike bike in bikes) {
      if (bike.wrong) {
        final Offset p = bike.position;
        rect(const Color(0x66000000), p.dx - 5, p.dy - 16, 10, 10);
        rect(AppColors.bad, p.dx - 5, p.dy - 17, 10, 10);
        rect(Colors.white, p.dx - 1, p.dy - 15, 2, 4);
        rect(Colors.white, p.dx - 1, p.dy - 9, 2, 2);
      }
      if (bike.flash > 0) {
        final Offset p = bike.position;
        final Paint ring = Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..isAntiAlias = false
          ..color = AppColors.good.withValues(alpha: bike.flash.clamp(0.0, 1.0));
        canvas.drawRect(Rect.fromCenter(center: p, width: 18, height: 18), ring);
      }
      _sprite(canvas, rect, bike.position, bike.angle, bike.color);
    }

    _labels(canvas);
    canvas.restore();
  }

  void _ground(void Function(Color, double, double, double, double) rect) {
    rect(const Color(0xFFC6CDD8), 0, 0, 288, kCampusH);

    // Rumput di pinggir kampus.
    rect(const Color(0xFF6E9160), 0, 78, 12, 44);
    rect(const Color(0xFF6E9160), 0, 158, 288, 50);
    rect(const Color(0xFF7DA36C), 0, 158, 288, 3);
    rect(const Color(0xFF6E9160), 66, 80, 12, 30);

    const List<Offset> trees = <Offset>[
      Offset(6, 88),
      Offset(6, 112),
      Offset(20, 168),
      Offset(24, 196),
      Offset(120, 180),
      Offset(208, 186),
      Offset(250, 170),
      Offset(232, 190),
    ];
    for (final Offset t in trees) {
      rect(const Color(0xFF3D5A38), t.dx - 5, t.dy + 1, 10, 4);
      rect(const Color(0xFF4E7443), t.dx - 4, t.dy - 4, 8, 8);
      rect(const Color(0xFF63915A), t.dx - 3, t.dy - 5, 6, 5);
    }

    // Halaman dalam kampus.
    rect(const Color(0xFFD8DDE6), 64, 76, 190, 90);
  }

  void _roads(void Function(Color, double, double, double, double) rect) {
    const Color road = Color(0xFF8C96A7);
    const Color kerb = Color(0xFFA9B3C2);
    const Color mark = Color(0xFFE9EDF4);

    // Jl. Alumni (atas).
    rect(road, 0, 8, 288, 26);
    rect(kerb, 0, 8, 288, 2);
    rect(kerb, 0, 32, 288, 2);
    for (double x = 6; x < 284; x += 16) {
      rect(mark, x, 20, 8, 2);
    }

    // Jl. Universitas (kanan).
    rect(road, 256, 0, 32, kCampusH);
    rect(kerb, 256, 0, 2, kCampusH);
    for (double y = 6; y < kCampusH - 6; y += 16) {
      rect(mark, 271, y, 2, 8);
    }
  }

  void _field(void Function(Color, double, double, double, double) rect) {
    // Lapangan futsal / jogging track di kiri.
    rect(const Color(0xFF8FA86C), 78, 82, 70, 12);
    rect(const Color(0xFF7C9A60), 78, 94, 70, 12);
    rect(const Color(0xFFE9EDF4), 82, 84, 62, 1);
    rect(const Color(0xFFE9EDF4), 82, 103, 62, 1);
    rect(const Color(0xFFE9EDF4), 112, 84, 1, 20);
  }

  void _lot(void Function(Color, double, double, double, double) rect) {
    // Parkir di belakang gedung.
    rect(const Color(0xFF7B8596), 196, 108, 52, 44);
    rect(const Color(0xFF9AA5B6), 196, 108, 52, 1);
    for (final Offset slot in kSlots) {
      rect(const Color(0xFFE9EDF4), slot.dx - 10, slot.dy - 8, 1, 18);
      rect(const Color(0xFFE9EDF4), slot.dx + 9, slot.dy - 8, 1, 18);
      rect(const Color(0xFFE9EDF4), slot.dx - 10, slot.dy + 9, 20, 1);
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
      for (double wx = b.x + 6; wx < b.x + b.w - 7; wx += 8) {
        for (double wy = b.y + 7; wy < b.y + b.h - 6; wy += 9) {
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
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = false
      ..color = color.withValues(alpha: 0.92);

    final Path path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final Offset p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path, paint);

    final double total = laneLength(points);
    final Paint arrow = Paint()
      ..isAntiAlias = false
      ..color = const Color(0xFFF4F1DE);
    for (double d = 12; d < total - 8; d += 26) {
      final Offset p = pointOnLane(points, d);
      final double a = angleOnLane(points, d);
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(a);
      final Path tri = Path()
        ..moveTo(3, 0)
        ..lineTo(-3, -3.2)
        ..lineTo(-3, 3.2)
        ..close();
      canvas.drawPath(tri, arrow);
      canvas.restore();
    }
  }

  void _gates(void Function(Color, double, double, double, double) rect) {
    // Dua palang gerbang di sisi depan kampus.
    rect(kLaneIn, 108, 34, 8, 3);
    rect(kLaneOut, 96, 34, 8, 3);
    rect(const Color(0xFF9AA5B6), 92, 37, 28, 1);
  }

  void _sprite(
    Canvas canvas,
    void Function(Color, double, double, double, double) rect,
    Offset position,
    double angle,
    Color color,
  ) {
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
    canvas.restore();
  }

  void _labels(Canvas canvas) {
    _label(canvas, 'JL. ALUMNI', 112, 21, 7, const Color(0xFF37404F));
    _label(canvas, 'JL. UNIVERSITAS', 278, 96, 6.5, const Color(0xFF37404F),
        vertical: true);
    _label(canvas, 'KELUAR', 62, 34, 6, kLaneOut);
    _label(canvas, 'MASUK', 68, 46, 6, kLaneIn);
    _label(canvas, 'P', 238, 108, 7, const Color(0xFFE9EDF4));
    _label(canvas, 'LAPANGAN', 88, 90, 5.6, const Color(0xFF2F4030));
    for (final _Building b in _buildings) {
      if (b.w < 40) continue;
      _label(
        canvas,
        b.label,
        b.x + 5,
        b.y + b.h - 9,
        5.4,
        const Color(0xFF5C6573),
      );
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
  }) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: kFont,
          fontSize: size,
          height: 1,
          color: color,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    canvas.save();
    canvas.translate(x, y);
    if (vertical) canvas.rotate(math.pi / 2);
    painter.paint(canvas, Offset.zero);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CampusPainter oldDelegate) => true;
}
