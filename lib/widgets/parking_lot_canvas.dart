import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../theme.dart';

const double kArtW = 160;
const double kArtH = 224;
const double kTile = 16;

/// Lapangan parkir: pixel-art dengan suasana berbeda tiap level
/// (1 pagi, 2 sore, 3 malam), pengendara di atas motor, dan balon percakapan.
class ParkingLotCanvas extends StatelessWidget {
  const ParkingLotCanvas({
    super.key,
    required this.bikes,
    this.selectedId,
    this.onSelect,
    this.dayIndex = 0,
  });

  final List<MockBike> bikes;
  final String? selectedId;
  final ValueChanged<MockBike?>? onSelect;
  final int dayIndex;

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
            painter: _LotPainter(
              bikes: bikes,
              selectedId: selectedId,
              dayIndex: dayIndex,
            ),
            child: const SizedBox.expand(),
          ),
        );
      },
    );
  }
}

class _Palette {
  const _Palette({
    required this.asphalt,
    required this.speck,
    required this.wall,
    required this.awningA,
    required this.awningB,
    required this.doorFrame,
    required this.doorPanel,
    required this.windowFrame,
    required this.windowGlow,
    required this.sidewalk,
    required this.sidewalkLine,
    required this.sidewalkEdge,
    required this.slotLine,
    required this.doorZone,
    required this.ditch,
    required this.ditchHi,
    required this.drain,
  });

  final Color asphalt;
  final Color speck;
  final Color wall;
  final Color awningA;
  final Color awningB;
  final Color doorFrame;
  final Color doorPanel;
  final Color windowFrame;
  final Color windowGlow;
  final Color sidewalk;
  final Color sidewalkLine;
  final Color sidewalkEdge;
  final Color slotLine;
  final Color doorZone;
  final Color ditch;
  final Color ditchHi;
  final Color drain;
}

const List<_Palette> _palettes = <_Palette>[
  // Level 1: pagi cerah.
  _Palette(
    asphalt: Color(0xFF565A63),
    speck: Color(0xFF4D515A),
    wall: Color(0xFFB5543B),
    awningA: Color(0xFFD96A4A),
    awningB: Color(0xFFF4E4C1),
    doorFrame: Color(0xFF3A2418),
    doorPanel: Color(0xFF7A4A2A),
    windowFrame: Color(0xFF2B3A55),
    windowGlow: Color(0xFF8FD0E8),
    sidewalk: Color(0xFFC7BBA4),
    sidewalkLine: Color(0xFFA99D86),
    sidewalkEdge: Color(0xFF8A7F6B),
    slotLine: Color(0xFFE9E6D8),
    doorZone: Color(0xFF8D4A38),
    ditch: Color(0xFF2C6B68),
    ditchHi: Color(0xFF4A9B92),
    drain: Color(0xFF565A63),
  ),
  // Level 2: sore hangat.
  _Palette(
    asphalt: Color(0xFF4F474A),
    speck: Color(0xFF443D40),
    wall: Color(0xFFB5623B),
    awningA: Color(0xFFE0854C),
    awningB: Color(0xFFF7D9A8),
    doorFrame: Color(0xFF3A2118),
    doorPanel: Color(0xFF7E4A28),
    windowFrame: Color(0xFF3C2F4A),
    windowGlow: Color(0xFFFFC46B),
    sidewalk: Color(0xFFC9AE8F),
    sidewalkLine: Color(0xFFAC8E6E),
    sidewalkEdge: Color(0xFF8B7054),
    slotLine: Color(0xFFF3DFC2),
    doorZone: Color(0xFF8A4B35),
    ditch: Color(0xFF2B5D60),
    ditchHi: Color(0xFF4E8E90),
    drain: Color(0xFF565A63),
  ),
  // Level 3: malam ramai.
  _Palette(
    asphalt: Color(0xFF252840),
    speck: Color(0xFF1D2036),
    wall: Color(0xFF5C2E44),
    awningA: Color(0xFF7A3A58),
    awningB: Color(0xFFD8A45C),
    doorFrame: Color(0xFF1C1526),
    doorPanel: Color(0xFF4C2E42),
    windowFrame: Color(0xFF1B2742),
    windowGlow: Color(0xFFFFE27A),
    sidewalk: Color(0xFF5E637E),
    sidewalkLine: Color(0xFF494E68),
    sidewalkEdge: Color(0xFF393D55),
    slotLine: Color(0xFFC4CBE2),
    doorZone: Color(0xFF4E2E4A),
    ditch: Color(0xFF173B48),
    ditchHi: Color(0xFF2E6877),
    drain: Color(0xFF252840),
  ),
];

class _LotPainter extends CustomPainter {
  _LotPainter({required this.bikes, this.selectedId, this.dayIndex = 0});

  final List<MockBike> bikes;
  final String? selectedId;
  final int dayIndex;

  _Palette get _p => _palettes[dayIndex.clamp(0, _palettes.length - 1)];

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
      final double by = bike.y * kTile - 6 +
          ((bike.talk > 0) ? -2 - ((math.sin(bike.talk * 8) + 1) * 1.2) : 0);
      rect(AppColors.black, bx - 1, by - 1, 10, 12);
      rect(AppColors.bad, bx, by, 8, 10);
      rect(Colors.white, bx + 3, by + 2, 2, 4);
      rect(Colors.white, bx + 3, by + 7, 2, 2);
    }

    // Balon percakapan pengendara yang parkir asal.
    for (final MockBike bike in bikes) {
      if (bike.talk <= 0 || bike.driving) continue;
      if (LotRules.isLegal(bike.x, bike.y, bike.vertical)) continue;
      _speechBubble(canvas, rect, bike);
    }

    // Satu pejalan kaki di trotoar supaya terasa hidup.
    final Color shirt = dayIndex == 2
        ? const Color(0xFF8E7CFF)
        : dayIndex == 1
        ? const Color(0xFFF08C2E)
        : const Color(0xFF3F8FE8);
    _person(rect, 78 + (math.sin(_personPhase) * 2), 35, shirt);

    canvas.restore();
  }

  double get _personPhase => 0;

  void _scene(void Function(Color, double, double, double, double) rect) {
    final _Palette p = _p;
    final bool night = dayIndex == 2;
    final bool evening = dayIndex == 1;

    rect(p.asphalt, 0, 0, 160, 224);
    for (int i = 0; i < 240; i++) {
      rect(
        p.speck,
        ((i * 53) % 160).toDouble(),
        ((i * 97) % 224).toDouble(),
        2,
        1,
      );
    }

    // Warung + kanopi bergaris.
    rect(p.wall, 0, 0, 160, 32);
    for (double x = 0; x < 160; x += 8) {
      rect(p.awningA, x, 0, 4, 10);
      rect(p.awningB, x + 4, 0, 4, 10);
    }
    rect(p.doorFrame, 66, 13, 28, 19);
    rect(p.doorPanel, 68, 15, 11, 17);
    rect(p.doorPanel, 81, 15, 11, 17);
    for (final double x in <double>[8, 32, 108, 132]) {
      if (night || evening) {
        // Pendar lampu di jendela.
        rect(p.windowGlow.withValues(alpha: night ? 0.22 : 0.12),
            x - 2, 13, 22, 15);
      }
      rect(p.windowFrame, x, 15, 18, 11);
      rect(p.windowGlow, x + 2, 17, 6, 7);
      rect(p.windowGlow, x + 10, 17, 6, 7);
    }

    // Dekorasi khas tiap level.
    if (evening) {
      // Lentera sore menggantung di kanopi.
      for (double lx = 14; lx < 150; lx += 18) {
        rect(const Color(0xFF2A1C18), lx, 10, 1, 3);
        rect(const Color(0xFFFFD27A), lx - 1, 13, 3, 4);
        rect(const Color(0xFFFF9F43), lx - 1, 16, 3, 1);
      }
    }
    if (night) {
      // Lampu jalan menyala dan bintang neon kecil di kanopi.
      for (final Offset lamp in <Offset>[Offset(10, 88), Offset(148, 190)]) {
        rect(const Color(0x14FFE27A), lamp.dx - 24, lamp.dy - 24, 48, 48);
        rect(const Color(0x22FFE27A), lamp.dx - 14, lamp.dy - 14, 28, 28);
        rect(const Color(0x33FFE27A), lamp.dx - 6, lamp.dy - 6, 12, 12);
      }
      for (double lx = 18; lx < 146; lx += 24) {
        rect(const Color(0xFF45E0E8), lx, 4, 2, 2);
        rect(const Color(0xFFFF7AD9), lx + 8, 6, 2, 2);
      }
    } else {
      // Matahari pagi / sore: potongan cahaya di trotoar.
      rect(
        dayIndex == 1
            ? const Color(0x22FFB45E)
            : const Color(0x22FFF2B0),
        0,
        32,
        160,
        16,
      );
    }

    // Trotoar.
    rect(p.sidewalk, 0, 32, 160, 16);
    for (double x = 0; x < 160; x += 16) {
      rect(p.sidewalkLine, x, 32, 1, 16);
    }
    rect(p.sidewalkEdge, 0, 47, 160, 1);

    // Garis kotak parkir.
    for (final int y in LotRules.slotRows) {
      for (int x = 1; x < LotRules.width; x++) {
        if (y == 3 && (x == 4 || x == 5)) continue;
        rect(p.slotLine, x * kTile, y * kTile, 1, 32);
        rect(p.slotLine, x * kTile + 15, y * kTile, 1, 32);
        rect(
          p.slotLine,
          x * kTile,
          y == 9 ? y * kTile + 31 : y * kTile,
          16,
          1,
        );
      }
    }

    // Area bergaris kuning di depan pintu warung.
    rect(p.doorZone, 64, 48, 32, 32);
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
    rect(p.ditch, 0, 213, 160, 11);
    for (double x = 4; x < 160; x += 14) {
      rect(p.ditchHi, x, 217, 6, 2);
    }
    rect(p.drain, 0, 208, 20, 16);

    // Kon / pembatas kecil khas tiap level.
    final Color cone = dayIndex == 2
        ? const Color(0xFFFF8A4C)
        : const Color(0xFFFF7A2E);
    for (final double cx in <double>[4, 152]) {
      rect(const Color(0xFF2A2C38), cx, 202, 4, 2);
      rect(cone, cx + 1, 198, 2, 4);
      rect(const Color(0xFFF4F1DE), cx + 1, 200, 2, 1);
    }
  }

  void _speechBubble(
    Canvas canvas,
    void Function(Color, double, double, double, double) rect,
    MockBike bike,
  ) {
    const double w = 56;
    const double h = 13;
    final double cx = bike.x * kTile + (bike.vertical ? 8 : 16);
    final double bx = (cx - w / 2).clamp(2.0, kArtW - w - 2);
    final double by = (bike.y * kTile - h - 13).clamp(2.0, kArtH - h - 2);

    rect(AppColors.black, bx - 1, by - 1, w + 2, h + 2);
    rect(const Color(0xFFFFF8E7), bx, by, w, h);
    // Ekor balon.
    rect(AppColors.black, cx - 3, by + h, 6, 4);
    rect(const Color(0xFFFFF8E7), cx - 2, by + h, 4, 3);

    final TextPainter tp = TextPainter(
      text: const TextSpan(
        text: 'BENTAR PAK!',
        style: TextStyle(
          fontFamily: kFont,
          fontSize: 5.4,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1B1C2B),
          height: 1,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(bx + (w - tp.width) / 2, by + (h - tp.height) / 2));
  }

  void _bike(
    Canvas canvas,
    void Function(Color, double, double, double, double) rect,
    MockBike bike,
  ) {
    final double px = bike.x * kTile;
    final double py = bike.y * kTile;
    final bool riding = bike.driving;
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

    if (riding) {
      // Pengendara yang membawa motor masuk.
      final Color shirt = dayIndex == 2
          ? const Color(0xFF8E7CFF)
          : dayIndex == 1
          ? const Color(0xFFF08C2E)
          : const Color(0xFF3F8FE8);
      rect(const Color(0xFF1E2A44), 4, 18, 3, 7);
      rect(const Color(0xFF1E2A44), 9, 18, 3, 7);
      rect(shirt, 4, 10, 8, 9);
      rect(const Color(0xFF222222), 1, 9, 14, 2);
      rect(const Color(0xFFE8B48A), 2, 10, 2, 5);
      rect(const Color(0xFFE8B48A), 12, 10, 2, 5);
      rect(const Color(0xFFE8B48A), 5, 6, 6, 4);
      rect(const Color(0xFF15161E), 4, 3, 8, 4);
      rect(AppColors.accent, 4, 6, 8, 1);
    }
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
