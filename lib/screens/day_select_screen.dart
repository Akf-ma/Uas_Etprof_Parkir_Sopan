import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/pixel_ui.dart';
import 'game_screen.dart';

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
          for (final DayConfig day in kDays) ...<Widget>[
            _DayCard(day: day),
            const SizedBox(height: 12),
          ],
        ],
      ),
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
              color: AppColors.accent,
              border: Border.all(color: AppColors.black, width: 3),
            ),
            child: Text(
              '${day.index + 1}',
              style: pixelText(
                size: 26,
                weight: FontWeight.w700,
                color: AppColors.ink,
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
                  '${day.bikes} motor \u00B7 ${day.note}',
                  style: pixelText(size: 12, color: AppColors.muted),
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
