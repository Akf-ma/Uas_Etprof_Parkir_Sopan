import 'package:flutter/material.dart';

import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/parking_lot_canvas.dart';
import '../widgets/pixel_ui.dart';
import 'game_screen.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    required this.win,
    required this.dayIndex,
    required this.mood,
    required this.fixed,
    this.title,
    this.subtitle,
    this.hint,
    this.primaryLabel,
    this.onPrimary,
    this.stats,
  });

  final bool win;
  final int dayIndex;
  final int mood;
  final int fixed;

  /// Judul khusus (mis. level spesial). Default: menang/kalah hari biasa.
  final String? title;
  final String? subtitle;
  final String? hint;
  final String? primaryLabel;
  final void Function(BuildContext context)? onPrimary;
  final List<List<String>>? stats;

  int get _stars {
    if (!win) return 0;
    if (mood >= 80) return 3;
    if (mood >= 50) return 2;
    return 1;
  }

  String get _primaryLabel {
    if (primaryLabel != null) return primaryLabel!;
    if (!win) return 'COBA LAGI';
    return dayIndex < kDays.length - 1
        ? 'LANJUT HARI ${dayIndex + 2}'
        : 'MAIN LAGI DARI AWAL';
  }

  List<List<String>> get _stats {
    if (stats != null) return stats!;
    return <List<String>>[
      <String>['Kepuasan warga', '$mood%'],
      <String>['Motor dirapikan', '$fixed'],
      <String>['Hari', '${dayIndex + 1} / ${kDays.length}'],
    ];
  }

  void _primary(BuildContext context) {
    if (onPrimary != null) {
      onPrimary!(context);
      return;
    }
    if (!win) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) => GameScreen(day: kDays[dayIndex]),
        ),
      );
      return;
    }
    if (dayIndex < kDays.length - 1) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (BuildContext context) =>
              GameScreen(day: kDays[dayIndex + 1]),
        ),
      );
      return;
    }
    Navigator.of(context).popUntil((Route<dynamic> route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: <Widget>[
          Positioned.fill(
            child: Center(
              child: AspectRatio(
                aspectRatio: kArtW / kArtH,
                child: ParkingLotCanvas(
                  bikes: mockBikesForDay(dayIndex),
                  dayIndex: dayIndex,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: Container(color: const Color(0xE61B1C2B)),
          ),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 380),
                  child: PixelFrame(
                    padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
                    shadowOffset: const Offset(5, 5),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          '${'\u2605' * _stars}${'\u2606' * (3 - _stars)}',
                          style: pixelText(
                            size: 38,
                            color: AppColors.accent,
                            letterSpacing: 6,
                            height: 1,
                            shadows: kHardShadow,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          title ?? (win ? 'PARKIRAN RAPI!' : 'WARGA MARAH'),
                          textAlign: TextAlign.center,
                          style: pixelText(
                            size: 25,
                            weight: FontWeight.w700,
                            color: win ? AppColors.good : AppColors.bad,
                            shadows: kHardShadow,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          subtitle ??
                              (win
                                  ? 'Kepuasan warga $mood%.'
                                  : 'Parkiran terlalu lama berantakan.'),
                          textAlign: TextAlign.center,
                          style: pixelText(size: 14.5, height: 1.35),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          hint ??
                              (win
                                  ? 'Rapi-rapi begini yang bikin warga senang.'
                                  : 'Rapikan motor bertanda ! secepatnya.'),
                          textAlign: TextAlign.center,
                          style: pixelText(
                            size: 13,
                            height: 1.35,
                            color: AppColors.muted,
                          ),
                        ),
                        const SizedBox(height: 16),
                        PixelFrame(
                          color: AppColors.bg,
                          shadowOffset: Offset.zero,
                          borderWidth: 2,
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            children: <Widget>[
                              for (int i = 0; i < _stats.length; i++) ...<Widget>[
                                if (i > 0) const SizedBox(height: 6),
                                _statRow(_stats[i][0], _stats[i][1]),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        PixelButton(
                          label: _primaryLabel,
                          primary: true,
                          height: 54,
                          fontSize: 17,
                          onPressed: () => _primary(context),
                        ),
                        const SizedBox(height: 8),
                        PixelButton(
                          label: 'KE MENU',
                          height: 46,
                          fontSize: 14,
                          onPressed: () => Navigator.of(context)
                              .popUntil((Route<dynamic> route) => route.isFirst),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statRow(String label, String value) {
    return Row(
      children: <Widget>[
        Text(label, style: pixelText(size: 13, color: AppColors.muted)),
        const Spacer(),
        Text(
          value,
          style: pixelText(size: 15, weight: FontWeight.w700),
        ),
      ],
    );
  }
}
