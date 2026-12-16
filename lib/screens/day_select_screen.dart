import 'package:flutter/material.dart';

import '../models/campus_level.dart';
import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/pixel_ui.dart';
import 'game_screen.dart';
import 'special_level_screen.dart';

class DaySelectScreen extends StatelessWidget {
  const DaySelectScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PixelHeader(
            title: 'PILIH HARI',
            onBack: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 10),
          Text(
            'Mockup: pilih hari untuk melihat tiap tingkat kesulitan. '
            'Di versi final, hari berjalan otomatis setelah hari sebelumnya selesai.',
            style: pixelText(size: 12.5, height: 1.35, color: AppColors.muted),
          ),
          const SizedBox(height: 16),
          const _SpecialCard(),
          const SizedBox(height: 18),
          Text(
            'HARI WARUNG',
            style: pixelText(
              size: 11,
              color: AppColors.muted,
              weight: FontWeight.w600,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          for (final DayConfig day in kDays) ...<Widget>[
            _DayCard(day: day),
            const SizedBox(height: 12),
          ],
        ],
      ),
    );
  }
}

/// Level khusus: kampus Fasilkom TI USU dengan jalur masuk dan keluar.
class _SpecialCard extends StatelessWidget {
  const _SpecialCard();

  @override
  Widget build(BuildContext context) {
    return PixelFrame(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.panelAlt,
                  border: Border.all(color: AppColors.black, width: 3),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Container(width: 24, height: 5, color: kLaneIn),
                    const SizedBox(height: 5),
                    Container(width: 24, height: 5, color: kLaneOut),
                    const SizedBox(height: 5),
                    Container(width: 24, height: 5, color: AppColors.accent),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            'LEVEL SPESIAL',
                            style: pixelText(size: 17, weight: FontWeight.w700),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const PixelChip(
                          label: 'BARU',
                          color: AppColors.good,
                          textColor: AppColors.ink,
                          fontSize: 9,
                          borderWidth: 1.5,
                          padding: EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Kampus Fasilkom TI USU. Gerbang masuk/keluar sama di '
                      'Jl. Universitas, jalur hijau masuk dan merah keluar '
                      'beda di tengah. Parkir P di kiri.',
                      style: pixelText(
                        size: 12,
                        height: 1.3,
                        color: AppColors.muted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 82,
                child: PixelButton(
                  label: 'MAIN',
                  primary: true,
                  height: 44,
                  fontSize: 14,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (BuildContext context) =>
                            const SpecialLevelScreen(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Row(
            children: <Widget>[
              _LaneDot(color: kLaneIn, label: 'MASUK'),
              const SizedBox(width: 14),
              _LaneDot(color: kLaneOut, label: 'KELUAR'),
              const SizedBox(width: 14),
              Text(
                '12 motor \u00B7 36 detik',
                style: pixelText(size: 11, color: AppColors.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LaneDot extends StatelessWidget {
  const _LaneDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.black, width: 1.5),
          ),
        ),
        const SizedBox(width: 5),
        Text(label, style: pixelText(size: 10.5)),
      ],
    );
  }
}

class _DayCard extends StatelessWidget {
  const _DayCard({required this.day});

  final DayConfig day;

  @override
  Widget build(BuildContext context) {
    return PixelFrame(
      padding: const EdgeInsets.all(10),
      child: Row(
        children: <Widget>[
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: day.color,
              border: Border.all(color: AppColors.black, width: 3),
            ),
            child: Text(
              '${day.index + 1}',
              style: pixelText(
                size: 26,
                weight: FontWeight.w700,
                color: day.index == 2 ? Colors.white : AppColors.ink,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${day.title} \u00B7 ${day.label}',
                  style: pixelText(size: 17, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Text(
                  '${day.bikes} motor \u00B7 ${day.scene} \u00B7 '
                  '${day.timeLimit.ceil()} dtk',
                  style: pixelText(size: 12, color: AppColors.muted),
                ),
                const SizedBox(height: 2),
                Text(
                  day.note,
                  style: pixelText(size: 11.5, color: AppColors.muted),
                ),
                const SizedBox(height: 8),
                Row(
                  children: List<Widget>.generate(3, (int i) {
                    return Container(
                      width: 18,
                      height: 8,
                      margin: const EdgeInsets.only(right: 4),
                      decoration: BoxDecoration(
                        color: i < day.difficulty
                            ? AppColors.accent
                            : AppColors.panelAlt,
                        border: Border.all(
                          color: AppColors.black,
                          width: 1.5,
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 82,
            child: PixelButton(
              label: 'MAIN',
              primary: true,
              height: 44,
              fontSize: 14,
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (BuildContext context) => GameScreen(day: day),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
