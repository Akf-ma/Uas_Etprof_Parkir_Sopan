import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Peta level spesial: kampus Fasilkom TI USU.
/// Semua koordinat dalam "piksel seni", lalu digambar ulang sesuai lebar layar.
const double kCampusW = 288;
const double kCampusH = 208;

/// Kecepatan motor di peta kampus (piksel seni per detik).
const double kCampusSpeed = 42;
const int kCampusBikes = 14;
const double kCampusGap = 2.4;
const double kCampusTime = 62;
const double kWrongRate = 0.5;

/// Jalur masuk (hijau): dari gerbang depan, menyusuri sisi gedung,
/// lalu turun ke parkir di belakang.
const List<Offset> kEntryLane = <Offset>[
  Offset(110, 46),
  Offset(118, 46),
  Offset(118, 76),
  Offset(200, 76),
  Offset(200, 104),
  Offset(222, 104),
];

/// Jalur keluar (merah): dari parkir, memutar ke sisi luar,
/// lalu kembali ke gerbang depan.
const List<Offset> kExitLane = <Offset>[
  Offset(222, 104),
  Offset(204, 96),
  Offset(204, 42),
  Offset(100, 42),
];

/// Kotak parkir di belakang gedung.
const List<Offset> kSlots = <Offset>[
  Offset(212, 124),
  Offset(236, 124),
  Offset(212, 140),
  Offset(236, 140),
];

const Color kLaneIn = Color(0xFF2FBF57);
const Color kLaneOut = Color(0xFFE8483F);

double laneLength(List<Offset> points) {
  double total = 0;
  for (int i = 1; i < points.length; i++) {
    total += (points[i] - points[i - 1]).distance;
  }
  return total;
}

Offset pointOnLane(List<Offset> points, double distance) {
  double left = distance;
  for (int i = 1; i < points.length; i++) {
    final Offset a = points[i - 1];
    final Offset b = points[i];
    final double len = (b - a).distance;
    if (left <= len || i == points.length - 1) {
      if (len == 0) return b;
      final double t = (left / len).clamp(0.0, 1.0);
      return Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);
    }
    left -= len;
  }
  return points.last;
}

double angleOnLane(List<Offset> points, double distance) {
  double left = distance;
  for (int i = 1; i < points.length; i++) {
    final Offset a = points[i - 1];
    final Offset b = points[i];
    final double len = (b - a).distance;
    if (left <= len || i == points.length - 1) {
      return math.atan2(b.dy - a.dy, b.dx - a.dx);
    }
    left -= len;
  }
  final Offset a = points[points.length - 2];
  final Offset b = points.last;
  return math.atan2(b.dy - a.dy, b.dx - a.dx);
}

/// Jalur benar untuk motor yang masuk: dari gerbang ke kotak parkir.
List<Offset> entryPathFor(int slot) => <Offset>[...kEntryLane, kSlots[slot]];

/// Jalur benar untuk motor yang keluar: dari kotak parkir ke gerbang.
List<Offset> exitPathFor(int slot) => <Offset>[
  kSlots[slot],
  ...kExitLane.skip(1),
];

/// Jalur salah: masuk lewat jalur keluar (dari gerbang, jalur merah).
List<Offset> wrongEntryPathFor(int slot) => <Offset>[
  ...kExitLane.reversed,
  kSlots[slot],
];

/// Jalur salah: keluar lewat jalur masuk (dari parkir ke gerbang, jalur hijau).
List<Offset> wrongExitPathFor(int slot) => <Offset>[
  kSlots[slot],
  ...kEntryLane.reversed.skip(1),
];

/// Satu motor yang bergerak di peta kampus.
class CampusBike {
  CampusBike({
    required this.id,
    required this.name,
    required this.color,
    required this.entering,
    required this.slot,
    required this.path,
    this.wrong = false,
  });

  final String id;
  final String name;
  final Color color;
  final bool entering;
  final int slot;

  List<Offset> path;
  bool wrong;
  double dist = 0;
  double flash = 0;

  double get length => laneLength(path);
  Offset get position => pointOnLane(path, math.min(dist, length));
  double get angle => angleOnLane(path, math.min(dist, length));
  bool get done => dist >= length;
}
