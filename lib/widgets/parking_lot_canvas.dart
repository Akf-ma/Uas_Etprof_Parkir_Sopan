import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../theme.dart';

const double kArtW = 160;
const double kArtH = 224;
const double kTile = 16;

/// Mockup lapangan parkir: pixel-art statis + pemilihan motor.
/// Belum ada spawn otomatis, timer, atau suara seperti versi HTML.
class ParkingLotCanvas extends StatelessWidget {
  const ParkingLotCanvas({
    super.key,
    required this.bikes,
    this.selectedId,
    this.onSelect,
  });

  final List<MockBike> bikes;
  final String? selectedId;
  final ValueChanged<MockBike?>? onSelect;

  MockBike? _pick(Offset art) {
    MockBike? best;
    double bestDistance = 9;
    for (final MockBike bike in bikes) {
      final double left = bike.x * kTile;
      final double top = bike.y * kTile;
      final double w = bike.vertical ? kTile : kTile * 2;
      final double h = bike.vertical ? kTile * 2 : kTile;
      final double dx = math.max(
        math.max(left - art.dx, 0),
        art.dx - (left + w),
      );
      final double dy = math.max(
        math.max(top - art.dy, 0),
        art.dy - (top + h),
      );
      final double distance = math.sqrt(dx * dx + dy * dy);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = bike;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double scale = constraints.maxWidth / kArtW;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (TapDownDetails details) {
            onSelect?.call(
              _pick(
                Offset(
                  details.localPosition.dx / scale,
                  details.localPosition.dy / scale,
                ),
              ),
            );
          },
          child: CustomPaint(
            painter: _LotPainter(bikes: bikes, selectedId: selectedId),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _LotPainter extends CustomPainter {
  _LotPainter({required this.bikes, this.selectedId});

  final List<MockBike> bikes;
  final String? selectedId;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / kArtW;
    canvas.save();
    canvas.scale(s);

    final Paint paint = Paint()..isAntiAlias = false;
    void rect(Color color, double x, double y, double w, double h) {
      paint.color = color;
      canvas.drawRect(Rect.fromLTWH(x, y, w, h), paint);
    }

    _scene(rect);

    // Sorotan kotak untuk motor yang dipilih.
    MockBike? selected;
    for (final MockBike bike in bikes) {
      if (bike.id == selectedId) selected = bike;
    }
    if (selected != null) {
      final bool ok = LotRules.isLegal(
        selected.x,
        selected.y,
        selected.vertical,
      );
      final Color tint = ok
          ? const Color(0x8852D273)
          : const Color(0x88FF5A4F);
      for (final List<int> cell in LotRules.cells(
        selected.x,
        selected.y,
        selected.vertical,
      )) {
        rect(tint, cell[0] * kTile, cell[1] * kTile, kTile, kTile);
      }
      final Paint outline = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..isAntiAlias = false
        ..color = Colors.white;
      canvas.drawRect(
        Rect.fromLTWH(
          selected.x * kTile + 0.5,
          selected.y * kTile + 0.5,
          selected.vertical ? kTile - 1 : kTile * 2 - 1,
          selected.vertical ? kTile * 2 - 1 : kTile - 1,
        ),
        outline,
      );
    }

    for (final MockBike bike in bikes) {
      _bike(canvas, rect, bike);
    }

    // Tanda seru di atas motor yang belum rapi.
    for (final MockBike bike in bikes) {
      if (LotRules.isLegal(bike.x, bike.y, bike.vertical)) continue;
      final double w = bike.vertical ? kTile : kTile * 2;
      final double bx = bike.x * kTile + w / 2 - 4;
      final double by = bike.y * kTile - 6;
      rect(AppColors.black, bx - 1, by - 1, 10, 12);
      rect(AppColors.bad, bx, by, 8, 10);
      rect(Colors.white, bx + 3, by + 2, 2, 4);
      rect(Colors.white, bx + 3, by + 7, 2, 2);
    }

    // Satu pejalan kaki di trotoar supaya terasa hidup.
    _person(rect, 78, 35, const Color(0xFF3F8FE8));

    canvas.restore();
  }

  void _scene(void Function(Color, double, double, double, double) rect) {
    rect(const Color(0xFF565A63), 0, 0, 160, 224);
    for (int i = 0; i < 240; i++) {
      rect(
        const Color(0xFF4D515A),
        ((i * 53) % 160).toDouble(),
        ((i * 97) % 224).toDouble(),
        2,
        1,
      );
    }

    // Warung + kanopi bergaris.
    rect(const Color(0xFFB5543B), 0, 0, 160, 32);
    for (double x = 0; x < 160; x += 8) {
      rect(const Color(0xFFD96A4A), x, 0, 4, 10);
      rect(const Color(0xFFF4E4C1), x + 4, 0, 4, 10);
    }
    rect(const Color(0xFF3A2418), 66, 13, 28, 19);
    rect(const Color(0xFF7A4A2A), 68, 15, 11, 17);
    rect(const Color(0xFF7A4A2A), 81, 15, 11, 17);
    for (final double x in <double>[8, 32, 108, 132]) {
      rect(const Color(0xFF2B3A55), x, 15, 18, 11);
      rect(const Color(0xFF8FD0E8), x + 2, 17, 6, 7);
      rect(const Color(0xFF8FD0E8), x + 10, 17, 6, 7);
    }

    // Trotoar.
    rect(const Color(0xFFC7BBA4), 0, 32, 160, 16);
    for (double x = 0; x < 160; x += 16) {
      rect(const Color(0xFFA99D86), x, 32, 1, 16);
    }
    rect(const Color(0xFF8A7F6B), 0, 47, 160, 1);

    // Garis kotak parkir.
    for (final int y in LotRules.slotRows) {
      for (int x = 1; x < LotRules.width; x++) {
        if (y == 3 && (x == 4 || x == 5)) continue;
        rect(const Color(0xFFE9E6D8), x * kTile, y * kTile, 1, 32);
        rect(const Color(0xFFE9E6D8), x * kTile + 15, y * kTile, 1, 32);
        rect(
          const Color(0xFFE9E6D8),
          x * kTile,
          y == 9 ? y * kTile + 31 : y * kTile,
          16,
          1,
        );
      }
    }

    // Area bergaris kuning di depan pintu warung.
    rect(const Color(0xFF8D4A38), 64, 48, 32, 32);
    for (int i = 0; i < 32; i += 8) {
      rect(AppColors.accent, 64 + i.toDouble(), 48 + i.toDouble(), 8, 2);
      rect(AppColors.accent, 88 - i.toDouble(), 48 + i.toDouble(), 8, 2);
    }

    // Marka jalur.
    for (double x = 20; x < 160; x += 24) {
      rect(AppColors.accent, x, 95, 10, 2);
      rect(AppColors.accent, x, 191, 10, 2);
    }

    // Parit + tanaman.
    rect(const Color(0xFF2C6B68), 0, 213, 160, 11);
    for (double x = 4; x < 160; x += 14) {
      rect(const Color(0xFF4A9B92), x, 217, 6, 2);
    }
    rect(const Color(0xFF565A63), 0, 208, 20, 16);
  }

  void _bike(
    Canvas canvas,
    void Function(Color, double, double, double, double) rect,
    MockBike bike,
  ) {
    final double px = bike.x * kTile;
    final double py = bike.y * kTile;
    canvas.save();
    canvas.translate(px, py + (bike.vertical ? 0 : kTile));
    if (!bike.vertical) {
      canvas.rotate(-math.pi / 2);
    }
    rect(const Color(0x66000000), 4, 3, 10, 28);
    rect(const Color(0xFF111111), 6, 1, 4, 7);
    rect(const Color(0xFF111111), 6, 24, 4, 7);
    rect(const Color(0xFF888888), 3, 7, 10, 2);
    rect(const Color(0xFF222222), 2, 6, 2, 4);
    rect(const Color(0xFF222222), 12, 6, 2, 4);
    rect(bike.color, 5, 8, 6, 18);
    rect(bike.color, 4, 12, 8, 10);
    rect(const Color(0x66FFFFFF), 5, 12, 1, 9);
    rect(const Color(0xFFFFF2A8), 7, 5, 2, 3);
    rect(const Color(0xFF222222), 6, 15, 4, 8);
    rect(const Color(0xFFE33333), 7, 26, 2, 2);
    canvas.restore();
  }

  void _person(
    void Function(Color, double, double, double, double) rect,
    double x,
    double y,
    Color shirt,
  ) {
    rect(const Color(0xFF3B2A20), x + 2, y, 4, 2);
    rect(const Color(0xFFE8B48A), x + 2, y + 2, 4, 3);
    rect(shirt, x + 1, y + 5, 6, 5);
    rect(const Color(0xFF222A44), x + 2, y + 10, 2, 2);
    rect(const Color(0xFF222A44), x + 4, y + 10, 2, 3);
  }

  @override
  bool shouldRepaint(_LotPainter oldDelegate) => true;
}
