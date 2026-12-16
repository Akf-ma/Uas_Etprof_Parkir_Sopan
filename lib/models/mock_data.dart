import 'package:flutter/material.dart';

/// Konfigurasi tiap hari, disalin dari DAYS pada mockup HTML.
class DayConfig {
  const DayConfig({
    required this.index,
    required this.bikes,
    required this.gap,
    required this.badRate,
    required this.label,
    required this.note,
    required this.scene,
    required this.color,
  });

  final int index;
  final int bikes;
  final double gap;
  final double badRate;
  final String label;
  final String note;

  /// Nuansa tampilan tiap level: PAGI / SORE / MALAM.
  final String scene;
  final Color color;

  String get title => 'Hari ${index + 1}';
  int get difficulty => index + 1;

  /// Batas waktu tiap level, dibuat singkat supaya permainan tidak lama.
  double get timeLimit => bikes * gap + 10;
}

const List<DayConfig> kDays = <DayConfig>[
  DayConfig(
    index: 0,
    bikes: 7,
    gap: 2.8,
    badRate: 0.50,
    label: 'Santai',
    note: 'Pagi cerah, lapangan masih lega.',
    scene: 'PAGI',
    color: Color(0xFF52D273),
  ),
  DayConfig(
    index: 1,
    bikes: 10,
    gap: 2.5,
    badRate: 0.60,
    label: 'Rame',
    note: 'Sore sibuk, motor mulai berdesakan.',
    scene: 'SORE',
    color: Color(0xFFFF9F43),
  ),
  DayConfig(
    index: 2,
    bikes: 13,
    gap: 2.2,
    badRate: 0.70,
    label: 'Padat',
    note: 'Malam ramai, hampir semua parkir asal.',
    scene: 'MALAM',
    color: Color(0xFF8E7CFF),
  ),
];

/// Kalimat pembelaan pengendara yang parkir asal.
const String kBadParkingQuote =
    'Sebentar saja pak, cuma ke warung aku pak!';

/// Variasi kalimat pengendara saat parkir asal.
const List<String> kBadParkingQuotes = <String>[
  kBadParkingQuote,
  kBadParkingQuote,
  'Bentar saja pak, cuma ke warung aku pak!',
  'Pak, sebentar saja, aku cuma ke warung!',
];

const List<String> kNames = <String>[
  'Ucok',
  'Butet',
  'Regar',
  'Lina',
  'Budi',
  'Sari',
  'Togar',
  'Ayu',
  'Joni',
  'Rian',
  'Melda',
  'Tumpal',
];

const List<Color> kBikeColors = <Color>[
  Color(0xFFE8483F),
  Color(0xFF3F8FE8),
  Color(0xFF52B45A),
  Color(0xFFB96AD9),
  Color(0xFFF08C2E),
  Color(0xFFE85D9B),
  Color(0xFF2FB8B0),
  Color(0xFFE8E4D8),
];

/// Satu motor di lapangan. Posisi dalam satuan petak (16 px).
class MockBike {
  MockBike({
    required this.id,
    required this.name,
    required this.color,
    required this.x,
    required this.y,
    this.vertical = true,
  });

  final String id;
  final String name;
  final Color color;
  int x;
  int y;
  bool vertical;

  /// Baris tujuan saat motor masih berjalan dari gerbang bawah.
  /// Null berarti motor sudah sampai di tempat parkir.
  int? driveToY;

  /// Hitung mundur balon percakapan pengendara saat parkir asal.
  double talk = 0;

  bool get driving => driveToY != null;
}

MockBike _bike(int i, int x, int y, {bool vertical = true}) {
  return MockBike(
    id: 'bike-$i',
    name: kNames[i % kNames.length],
    color: kBikeColors[i % kBikeColors.length],
    x: x,
    y: y,
    vertical: vertical,
  );
}

/// Data contoh per hari: satu motor rapi, sisanya sengaja berantakan
/// supaya mockup langsung memperlihatkan tanda "!".
List<MockBike> mockBikesForDay(int dayIndex) {
  switch (dayIndex) {
    case 1:
      return <MockBike>[
        _bike(0, 3, 10, vertical: false),
        _bike(1, 6, 7),
        _bike(2, 1, 9),
        _bike(3, 4, 3),
        _bike(4, 2, 11),
        _bike(5, 8, 9),
        _bike(6, 5, 4),
        _bike(7, 7, 7, vertical: false),
        _bike(8, 6, 3),
      ];
    case 2:
      return <MockBike>[
        _bike(0, 2, 10, vertical: false),
        _bike(1, 7, 9),
        _bike(2, 1, 7),
        _bike(3, 4, 3),
        _bike(4, 10, 11),
        _bike(5, 8, 7),
        _bike(6, 5, 4),
        _bike(7, 3, 9, vertical: false),
        _bike(8, 9, 3),
        _bike(9, 6, 9),
        _bike(10, 10, 7),
        _bike(11, 2, 7, vertical: false),
      ];
    default:
      return <MockBike>[
        _bike(0, 3, 10, vertical: false),
        _bike(1, 6, 7),
        _bike(2, 1, 9),
        _bike(3, 4, 3),
        _bike(4, 2, 11),
        _bike(5, 8, 9),
      ];
  }
}

/// Aturan parkir, hasil port langsung dari fungsi legal/free/why di HTML.
class LotRules {
  LotRules._();

  static const int width = 10;
  static const int height = 14;
  static const List<int> slotRows = <int>[3, 7, 9];

  static List<List<int>> cells(int x, int y, bool vertical) {
    return vertical
        ? <List<int>>[
            <int>[x, y],
            <int>[x, y + 1],
          ]
        : <List<int>>[
            <int>[x, y],
            <int>[x + 1, y],
          ];
  }

  static bool isDoor(int x, int y) {
    return (x == 4 || x == 5) && (y == 3 || y == 4);
  }

  static bool inside(int x, int y, bool vertical) {
    return cells(x, y, vertical).every(
      (List<int> c) => c[0] >= 0 && c[0] < width && c[1] >= 2 && c[1] < height,
    );
  }

  static bool isLegal(int x, int y, bool vertical) {
    return vertical &&
        slotRows.contains(y) &&
        x >= 1 &&
        !(y == 3 && (x == 4 || x == 5));
  }

  static bool isFree(
    int x,
    int y,
    bool vertical,
    List<MockBike> bikes, {
    String? ignoreId,
  }) {
    final List<List<int>> target = cells(x, y, vertical);
    for (final MockBike other in bikes) {
      if (other.id == ignoreId) continue;
      final List<List<int>> occupied = cells(other.x, other.y, other.vertical);
      for (final List<int> c in occupied) {
        if (target.any((List<int> t) => t[0] == c[0] && t[1] == c[1])) {
          return false;
        }
      }
    }
    return true;
  }

  static bool canPlace(
    int x,
    int y,
    bool vertical,
    List<MockBike> bikes, {
    String? ignoreId,
  }) {
    return inside(x, y, vertical) &&
        isFree(x, y, vertical, bikes, ignoreId: ignoreId);
  }

  static String why(MockBike bike) {
    final List<List<int>> c = cells(bike.x, bike.y, bike.vertical);
    if (c.any((List<int> cell) => cell[1] == 2)) {
      return 'Menutup trotoar. Pejalan kaki tak bisa lewat!';
    }
    if (c.any((List<int> cell) => isDoor(cell[0], cell[1]))) {
      return 'Menutup jalan ke pintu warung!';
    }
    if (c.any(
      (List<int> cell) =>
          cell[0] == 0 || cell[1] == 5 || cell[1] == 6 || cell[1] >= 11,
    )) {
      return 'Menghalangi jalur keluar!';
    }
    if (!bike.vertical) {
      return 'Parkirnya melintang. Tegakkan motornya!';
    }
    return 'Belum pas di dalam garis kotak parkir.';
  }
}
