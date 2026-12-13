import 'package:flutter/material.dart';

/// Palet warna diambil langsung dari mockup HTML aslinya.
class AppColors {
  AppColors._();

  static const bg = Color(0xFF1B1C2B);
  static const fg = Color(0xFFF4F1DE);
  static const panel = Color(0xFF2D2F47);
  static const panelAlt = Color(0xFF3A3D59);
  static const accent = Color(0xFFFFCC33);
  static const ink = Color(0xFF1B1C2B);
  static const bad = Color(0xFFFF5A4F);
  static const good = Color(0xFF52D273);
  static const black = Color(0xFF000000);
  static const muted = Color(0xFF9A9CB8);
}

const String kFont = 'PixelifySans';

const List<Shadow> kHardShadow = <Shadow>[
  Shadow(color: AppColors.black, offset: Offset(3, 3)),
];

TextStyle pixelText({
  double size = 16,
  Color color = AppColors.fg,
  FontWeight weight = FontWeight.w500,
  double height = 1.25,
  double letterSpacing = 0,
  List<Shadow>? shadows,
}) {
  return TextStyle(
    fontFamily: kFont,
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: height,
    letterSpacing: letterSpacing,
    shadows: shadows,
  );
}

ThemeData buildAppTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: kFont,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: AppColors.accent,
      onPrimary: AppColors.ink,
      surface: AppColors.panel,
      onSurface: AppColors.fg,
    ),
  ).copyWith(
    textTheme: const TextTheme().apply(
      bodyColor: AppColors.fg,
      displayColor: AppColors.fg,
      fontFamily: kFont,
    ),
  );
}
