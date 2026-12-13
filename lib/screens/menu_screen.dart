import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/parking_lot_canvas.dart';
import '../widgets/pixel_ui.dart';
import 'day_select_screen.dart';
import 'flow_screen.dart';
import 'how_to_play_screen.dart';
import 'special_level_screen.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  void _open(BuildContext context, Widget screen) {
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
          Row(
            children: <Widget>[
              const PixelChip(
                label: 'MOCKUP UI',
                color: AppColors.accent,
                textColor: AppColors.ink,
                fontSize: 11,
              ),
              const Spacer(),
              ValueListenableBuilder<bool>(
                valueListenable: appSoundOn,
                builder: (BuildContext context, bool on, Widget? child) {
                  return MergeSemantics(
                    child: GestureDetector(
                      onTap: () => appSoundOn.value = !on,
                      child: PixelChip(
                        label: on
                            ? '\u266A SUARA HIDUP'
                            : '\u00D7 SUARA MATI',
                        fontSize: 11,
                        textColor: on ? AppColors.fg : AppColors.muted,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(
            'JURU PARKIR WARUNG',
            textAlign: TextAlign.center,
            style: pixelText(
              size: 13,
              color: AppColors.accent,
              weight: FontWeight.w600,
              letterSpacing: 3,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'PARKIR\nSOPAN',
            textAlign: TextAlign.center,
            style: pixelText(
              size: 54,
              weight: FontWeight.w700,
              height: 0.92,
              letterSpacing: 1,
              shadows: kHardShadow,
            ),
          ),
          const SizedBox(height: 12),
          const _PixelRule(),
          const SizedBox(height: 16),
          PixelFrame(
            padding: const EdgeInsets.all(10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                SizedBox(
                  width: 96,
                  child: AspectRatio(
                    aspectRatio: kArtW / kArtH,
                    child: ParkingLotCanvas(bikes: mockBikesForDay(0)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'WARUNG BU TETEH',
                        style: pixelText(
                          size: 15,
                          weight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Kau juru parkirnya. Motor yang parkir asal '
                        'ditandai ! dan harus dirapikan sebelum warga marah.',
                        style: pixelText(
                          size: 12.5,
                          height: 1.35,
                          color: AppColors.fg,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '7 \u00B7 11 \u00B7 15 motor / hari',
                        style: pixelText(size: 11.5, color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          PixelButton(
            label: 'MULAI',
            primary: true,
            height: 58,
            fontSize: 22,
            onPressed: () => _open(context, const DaySelectScreen()),
          ),
          const SizedBox(height: 10),
          PixelButton(
            label: 'LEVEL SPESIAL',
            height: 50,
            onPressed: () => _open(context, const SpecialLevelScreen()),
          ),
          const SizedBox(height: 10),
          PixelButton(
            label: 'CARA MAIN',
            height: 50,
            onPressed: () => _open(context, const HowToPlayScreen()),
          ),
          const SizedBox(height: 10),
          PixelButton(
            label: 'ALUR APLIKASI',
            height: 50,
            onPressed: () => _open(context, const FlowScreen()),
          ),
          const SizedBox(height: 20),
          Text(
            'Demo Flutter \u00B7 motor datang otomatis \u00B7 level spesial Fasilkom',
            textAlign: TextAlign.center,
            style: pixelText(size: 11.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _PixelRule extends StatelessWidget {
  const _PixelRule();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List<Widget>.generate(15, (int i) {
        return Container(
          width: 10,
          height: 3,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          color: i.isEven ? AppColors.accent : AppColors.panelAlt,
        );
      }),
    );
  }
}
