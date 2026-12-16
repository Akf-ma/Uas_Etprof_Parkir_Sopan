import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Peta level spesial: kampus Fasilkom TI USU.
/// Semua koordinat dalam "piksel seni", lalu digambar ulang sesuai lebar layar.
/// Denah mengikuti gambar acuan: Jl. Alumni di atas, Jl. Universitas di kanan,
/// gerbang masuk/keluar yang sama di Jl. Universitas, jalur hijau masuk lewat
/// sisi dalam, jalur merah keluar lewat sisi luar, dan parkir (P) di kiri.
const double kCampusW = 288;
const double kCampusH = 180;

/// Kecepatan motor di peta kampus (piksel seni per detik).
const double kCampusSpeed = 46;
const int kCampusBikes = 12;
const double kCampusGap = 1.8;
const double kCampusTime = 36;
const double kWrongRate = 0.55;

/// Jalur masuk (hijau): dari Jl. Universitas lewat gerbang bersama, menyusuri
/// sisi dalam gedung, lalu masuk ke parkir di kiri (lambang P).
const List<Offset> kEntryLane = <Offset>[
  Offset(270, 103),
  Offset(209, 103),
  Offset(209, 69),
  Offset(147, 69),
  Offset(147, 31),
  Offset(102, 31),
  Offset(102, 34),
];

/// Jalur keluar (merah): dari parkir lewat sisi luar gedung, lalu kembali ke
/// gerbang yang sama di Jl. Universitas.
const List<Offset> kExitLane = <Offset>[
  Offset(102, 26),
  Offset(213, 24),
  Offset(213, 86),
  Offset(207, 93),
  Offset(207, 98),
  Offset(270, 98),
];

/// Kotak parkir di kiri gedung (area bertanda P).
const List<Offset> kSlots = <Offset>[
  Offset(102, 48),
  Offset(122, 48),
  Offset(102, 62),
  Offset(122, 62),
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

/// Jalur benar untuk motor yang masuk: dari Jl. Universitas ke kotak parkir.
List<Offset> entryPathFor(int slot) => <Offset>[...kEntryLane, kSlots[slot]];

/// Jalur benar untuk motor yang keluar: dari kotak parkir ke Jl. Universitas.
List<Offset> exitPathFor(int slot) => <Offset>[
  kSlots[slot],
  ...kExitLane,
];

/// Jalur salah: masuk lewat jalur keluar (dari Jl. Universitas, jalur merah).
List<Offset> wrongEntryPathFor(int slot) => <Offset>[
  ...kExitLane.reversed,
  kSlots[slot],
];

/// Jalur salah: keluar lewat jalur masuk (dari parkir ke Jl. Universitas).
List<Offset> wrongExitPathFor(int slot) => <Offset>[
  kSlots[slot],
  ...kEntryLane.reversed,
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
