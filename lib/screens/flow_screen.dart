import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/pixel_ui.dart';
import 'day_select_screen.dart';
import 'game_screen.dart';
import 'how_to_play_screen.dart';
import 'result_screen.dart';
import 'special_level_screen.dart';

/// Peta alur aplikasi; tiap kartu membuka mockup layarnya.
class FlowScreen extends StatelessWidget {
  const FlowScreen({super.key});

  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (BuildContext context) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          PixelHeader(
            title: 'ALUR APLIKASI',
            onBack: () => Navigator.of(context).pop(),
          ),
          const SizedBox(height: 10),
          Text(
            'Ketuk kartu untuk membuka mockup layarnya.',
            style: pixelText(size: 12.5, color: AppColors.muted),
          ),
          const SizedBox(height: 14),
          _Node(
            number: '1',
            title: 'Menu utama',
            subtitle: 'Mulai \u00B7 Cara main \u00B7 Alur \u00B7 Suara',
            tag: 'AWAL',
            onTap: () => Navigator.of(context).pop(),
          ),
          const _Arrow(),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _Node(
                  number: '2',
                  title: 'Cara main',
                  subtitle: 'Aturan & kontrol',
                  tag: 'OPSIONAL',
                  onTap: () => _push(context, const HowToPlayScreen()),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Node(
                  number: '3',
                  title: 'Pilih hari',
                  subtitle: 'Hari 1\u20133, makin padat',
                  tag: 'CABANG',
                  onTap: () => _push(context, const DaySelectScreen()),
                ),
              ),
            ],
          ),
          const _Arrow(),
          _Node(
            number: '3b',
            title: 'Level spesial',
            subtitle: 'Kampus Fasilkom TI USU \u00B7 jalur masuk & keluar',
            tag: 'AKTIF',
            tagColor: AppColors.good,
            onTap: () => _push(context, const SpecialLevelScreen()),
          ),
          const _Arrow(label: 'MULAI / MAIN'),
          _Node(
            number: '4',
            title: 'Bermain',
            subtitle: 'HUD \u00B7 meter warga \u00B7 lapangan \u00B7 pad',
            tag: 'INTI',
            onTap: () => _push(context, GameScreen(day: kDays.first)),
          ),
          const _Arrow(label: 'SELESAI'),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: _Node(
                  number: '5a',
                  title: 'Hasil menang',
                  subtitle: 'Bintang + lanjut',
                  tag: 'MENANG',
                  tagColor: AppColors.good,
                  onTap: () => _push(
                    context,
                    const ResultScreen(
                      win: true,
                      dayIndex: 0,
                      mood: 88,
                      fixed: 5,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Node(
                  number: '5b',
                  title: 'Hasil kalah',
                  subtitle: 'Warga marah',
                  tag: 'KALAH',
                  tagColor: AppColors.bad,
                  onTap: () => _push(
                    context,
                    const ResultScreen(
                      win: false,
                      dayIndex: 1,
                      mood: 0,
                      fixed: 2,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const _Arrow(label: 'LANJUT / ULANG'),
          _Node(
            number: '6',
            title: 'Hari berikutnya',
            subtitle: 'Hari 1 \u2192 2 \u2192 3, lalu kembali ke menu',
            tag: 'LOOP',
            onTap: () => _push(context, GameScreen(day: kDays[1])),
          ),
          const SizedBox(height: 18),
          PixelFrame(
            padding: const EdgeInsets.all(12),
            color: AppColors.bg,
            shadowOffset: Offset.zero,
            borderWidth: 2,
            child: Text(
              'Motor datang otomatis dan tiap level punya batas waktu. '
              'Level spesial memakai peta kampus sungguhan: jalur hijau masuk, '
              'jalur merah keluar.',
              style: pixelText(size: 12.5, height: 1.4, color: AppColors.muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Node extends StatelessWidget {
  const _Node({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tag,
    this.tagColor,
  });

  final String number;
  final String title;
  final String subtitle;
  final String? tag;
  final Color? tagColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: PixelFrame(
        padding: const EdgeInsets.all(9),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.panelAlt,
                    border: Border.all(color: AppColors.black, width: 2),
                  ),
                  child: Text(
                    number,
                    style: pixelText(
                      size: 12,
                      weight: FontWeight.w700,
                      color: AppColors.accent,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: pixelText(size: 15, weight: FontWeight.w700),
                  ),
                ),
                Text(
                  '\u25B6',
                  style: pixelText(size: 12, color: AppColors.accent),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: pixelText(
                size: 11.5,
                height: 1.3,
                color: AppColors.muted,
              ),
            ),
            if (tag != null) ...<Widget>[
              const SizedBox(height: 7),
              PixelChip(
                label: tag!,
                fontSize: 9,
                color: tagColor ?? AppColors.panelAlt,
                textColor: tagColor == null ? AppColors.muted : AppColors.ink,
                borderWidth: 1.5,
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
              ),
            ],
          ],
        ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow({this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: <Widget>[
          Text(
            '\u25BC',
            style: pixelText(size: 14, color: AppColors.accent),
          ),
          if (label != null)
            Text(
              label!,
              style: pixelText(size: 10, color: AppColors.muted),
            ),
        ],
      ),
    );
  }
}
