import 'package:flutter/material.dart';

import '../models/campus_level.dart';
import '../theme.dart';
import '../widgets/pixel_ui.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  static const List<List<String>> _rules = <List<String>>[
    <String>[
      'Ketuk motornya',
      'Motor datang sendiri dibawa pengendara. Yang parkir asal ditandai ! merah dan beralasan "Sebentar saja pak, cuma ke warung aku pak!". Ketuk untuk memilih.',
    ],
    <String>[
      'Geser pakai panah',
      'Tombol \u25B2 \u25BC \u25C0 \u25B6 menggeser motor satu petak. Kalau terhalang, geser motor sebelahnya dulu.',
    ],
    <String>[
      'Putar kalau melintang',
      'Motor yang melintang menutup dua petak. Tombol Putar menegakkannya.',
    ],
    <String>[
      'Jaga kepuasan warga',
      'Motor datang sendiri tiap beberapa detik dan ada batas waktunya. Meter di atas lapangan turun selama masih ada motor berantakan. Kalau habis, hari gagal.',
    ],
    <String>[
      'Kotak hijau berarti rapi',
      'Motor di dalam kotak parkir dan tidak menutup pintu, trotoar, atau jalur keluar.',
    ],
    <String>[
      'Jalur masuk dan jalur keluar',
      'Di level spesial Fasilkom TI USU, gerbang masuk/keluar sama di Jl. Universitas. Jalur hijau masuk ke parkir P di kiri, jalur merah keluar; bedanya di tengah. Ketuk motor bertanda ! supaya putar balik.',
    ],
  ];

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PixelHeader(
            title: 'CARA MAIN',
            onBack: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < _rules.length; i++) ...<Widget>[
            _RuleCard(number: i + 1, title: _rules[i][0], body: _rules[i][1]),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 6),
          PixelFrame(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: <Widget>[
                const _Swatch(color: AppColors.good, label: 'rapi'),
                const SizedBox(width: 18),
                const _Swatch(color: AppColors.bad, label: 'berantakan'),
                const SizedBox(width: 18),
                const _Swatch(color: kLaneIn, label: 'masuk'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          PixelButton(
            label: 'MENGERTI',
            primary: true,
            height: 52,
            fontSize: 18,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class _RuleCard extends StatelessWidget {
  const _RuleCard({
    required this.number,
    required this.title,
    required this.body,
  });

  final int number;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return PixelFrame(
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.accent,
              border: Border.all(color: AppColors.black, width: 2),
            ),
            child: Text(
              '$number',
              style: pixelText(
                size: 14,
                weight: FontWeight.w700,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: pixelText(size: 16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: pixelText(
                    size: 13,
                    height: 1.35,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.black, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Text(label, style: pixelText(size: 13)),
      ],
    );
  }
}
