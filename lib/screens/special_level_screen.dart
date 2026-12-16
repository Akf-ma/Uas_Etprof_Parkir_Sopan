import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio_service.dart';
import '../models/campus_level.dart';
import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/campus_map_canvas.dart';
import '../widgets/pixel_ui.dart';
import 'result_screen.dart';

/// Level spesial: jalur masuk (hijau) dan jalur keluar (merah) kampus
/// Fasilkom TI USU. Sebagian motor lewat jalur yang salah; ketuk motornya
/// supaya putar balik ke jalur yang benar.
class SpecialLevelScreen extends StatefulWidget {
  const SpecialLevelScreen({super.key});

  @override
  State<SpecialLevelScreen> createState() => _SpecialLevelScreenState();
}

class _SpecialLevelScreenState extends State<SpecialLevelScreen> {
  static const double _dt = 0.1;

  final math.Random _rnd = math.Random();
  final List<CampusBike> _bikes = <CampusBike>[];
  final List<CampusBike> _parked = <CampusBike>[];
  final Set<int> _reserved = <int>{};

  Timer? _ticker;
  double _timeLeft = kCampusTime;
  double _spawnClock = 1.2;
  double _mood = 100;
  int _spawned = 0;
  int _fixed = 0;
  int _escaped = 0;
  bool _ended = false;
  String _message = 'Ketuk motor yang lewat jalur salah.';

  @override
  void initState() {
    super.initState();
    GameAudio.instance.playMusic(GameAudio.specialMusic);
    _ticker = Timer.periodic(const Duration(milliseconds: 100), _tick);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    GameAudio.instance.stopMusic();
    super.dispose();
  }

  int? _freeSlot() {
    for (int i = 0; i < kSlots.length; i++) {
      if (_reserved.contains(i)) continue;
      if (_parked.any((CampusBike b) => b.slot == i)) continue;
      return i;
    }
    return null;
  }

  void _spawn() {
    final int? free = _freeSlot();
    final bool preferEnter = _rnd.nextDouble() < 0.6;
    late final int slot;
    late final bool entering;

    if (preferEnter && free != null) {
      entering = true;
      slot = free;
    } else if (_parked.isNotEmpty) {
      entering = false;
      final CampusBike leaving =
          _parked.removeAt(_rnd.nextInt(_parked.length));
      slot = leaving.slot;
    } else if (free != null) {
      entering = true;
      slot = free;
    } else {
      return;
    }

    final bool wrong = _rnd.nextDouble() < kWrongRate;
    final List<Offset> path = entering
        ? (wrong ? wrongEntryPathFor(slot) : entryPathFor(slot))
        : (wrong ? wrongExitPathFor(slot) : exitPathFor(slot));

    if (entering) _reserved.add(slot);

    final int i = _spawned;
    _bikes.add(
      CampusBike(
        id: 'campus-$i',
        name: kNames[i % kNames.length],
        color: kBikeColors[i % kBikeColors.length],
        entering: entering,
        slot: slot,
        path: path,
        wrong: wrong,
      ),
    );
    _spawned++;

    if (wrong) {
      _message = entering
          ? 'Salah jalur pak! Ada yang masuk lewat jalur keluar. Ketuk motornya!'
          : 'Salah jalur pak! Ada yang keluar lewat jalur masuk. Ketuk motornya!';
    }
  }

  void _resolve(CampusBike bike) {
    if (bike.entering) _reserved.remove(bike.slot);
    if (bike.wrong) {
      _escaped++;
      _mood = math.max(0, _mood - 12);
      _message = bike.entering
          ? 'Salah jalur pak! Ada yang masuk lewat jalur keluar.'
          : 'Salah jalur pak! Ada yang keluar lewat jalur masuk.';
      GameAudio.instance.sfx(GameAudio.sfxWrong);
      return;
    }
    if (bike.entering) _parked.add(bike);
  }

  void _tick(Timer timer) {
    if (!mounted || _ended) return;

    setState(() {
      _timeLeft = math.max(0, _timeLeft - _dt);
      _spawnClock += _dt;
      if (_spawned < kCampusBikes && _spawnClock >= kCampusGap) {
        _spawnClock = 0;
        _spawn();
      }

      final List<CampusBike> arrived = <CampusBike>[];
      for (final CampusBike bike in _bikes) {
        bike.dist += kCampusSpeed * _dt;
        if (bike.flash > 0) bike.flash -= _dt;
        if (bike.done) arrived.add(bike);
      }
      for (final CampusBike bike in arrived) {
        _bikes.remove(bike);
        _resolve(bike);
      }

      final int wrongOnRoad = _bikes.where((CampusBike b) => b.wrong).length;
      if (wrongOnRoad > 0) {
        _mood = math.max(0, _mood - 0.6 * _dt * wrongOnRoad);
      }
    });

    if (_timeLeft <= 0 ||
        (_spawned >= kCampusBikes && _bikes.isEmpty) ||
        _mood <= 0) {
      _finish();
    }
  }

  void _tapBike(CampusBike bike) {
    if (_ended) return;
    setState(() {
      if (bike.wrong) {
        bike.wrong = false;
        bike.path = bike.entering
            ? entryPathFor(bike.slot)
            : exitPathFor(bike.slot);
        bike.dist = 0;
        bike.flash = 0.9;
        _fixed++;
        _mood = math.min(100, _mood + 6);
        _message = bike.entering
            ? 'Salah jalur pak! Putar balik, masuk lewat jalur hijau.'
            : 'Salah jalur pak! Putar balik, keluar lewat jalur merah.';
        GameAudio.instance.sfx(GameAudio.sfxFix);
      } else {
        _message = 'Itu sudah benar, biarkan lewat.';
        GameAudio.instance.sfx(GameAudio.sfxTap);
      }
    });
  }

  void _finish() {
    if (_ended || !mounted) return;
    _ended = true;
    _ticker?.cancel();

    final int mood = _mood.round();
    final bool win = mood >= 50;
    GameAudio.instance.sfx(win ? GameAudio.sfxWin : GameAudio.sfxLose);
    GameAudio.instance.stopMusic();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ResultScreen(
          win: win,
          dayIndex: 0,
          mood: mood,
          fixed: _fixed,
          title: win ? 'JALUR AMAN!' : 'BANYAK SALAH JALUR',
          subtitle: 'Kepatuhan jalur $mood%.',
          hint: win
              ? 'Semua motor lewat jalur yang benar.'
              : 'Ketuk motor yang salah jalur lebih cepat.',
          primaryLabel: 'MAIN LAGI',
          onPrimary: (BuildContext context) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (BuildContext context) => const SpecialLevelScreen(),
              ),
            );
          },
          stats: <List<String>>[
            <String>['Kepatuhan jalur', '$mood%'],
            <String>['Diputar balik', '$_fixed'],
            <String>['Lolos salah jalur', '$_escaped'],
          ],
        ),
      ),
    );
  }

  String _clock(double seconds) {
    final int total = seconds.ceil();
    return '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return ScreenFrame(
      scroll: false,
      padding: const EdgeInsets.fromLTRB(16, 10, 19, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _hud(),
          const SizedBox(height: 8),
          _meter(),
          SizedBox(
            height: 46,
            child: Center(
              child: Text(
                _message,
                textAlign: TextAlign.center,
                style: pixelText(size: 13.5, height: 1.3),
              ),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                final double w = math.min(
                  c.maxWidth,
                  math.max(160, (c.maxHeight - 12) * (kCampusW / kCampusH)),
                );
                return Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: w,
                    child: PixelFrame(
                      padding: EdgeInsets.zero,
                      shadowOffset: const Offset(4, 4),
                      child: AspectRatio(
                        aspectRatio: kCampusW / kCampusH,
                        child: CampusMapCanvas(
                          bikes: _bikes,
                          parked: _parked,
                          onTapBike: _tapBike,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          _scoreStrip(),
          const SizedBox(height: 10),
          _hint(),
          const SizedBox(height: 8),
          _legend(),
          const SizedBox(height: 10),
          PixelButton(
            label: 'SELESAIKAN',
            height: 46,
            fontSize: 14,
            onPressed: _finish,
          ),
        ],
      ),
    );
  }

  Widget _hud() {
    return Row(
      children: <Widget>[
        SizedBox(
          width: 42,
          child: PixelButton(
            label: '\u25C0',
            height: 38,
            fontSize: 13,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
        ),
        const SizedBox(width: 6),
        PixelChip(
          label: 'SPESIAL',
          color: AppColors.accent,
          textColor: AppColors.ink,
          fontSize: 11,
        ),
        const SizedBox(width: 6),
        const PixelChip(
          label: 'FASILKOM',
          fontSize: 11,
          textColor: AppColors.muted,
        ),
        const Spacer(),
        PixelChip(
          label: 'SISA ${_clock(_timeLeft)}',
          fontSize: 11,
          textColor: _timeLeft <= 10 ? AppColors.bad : AppColors.fg,
        ),
        const SizedBox(width: 6),
        ValueListenableBuilder<bool>(
          valueListenable: appSoundOn,
          builder: (BuildContext context, bool on, Widget? child) {
            return MergeSemantics(
              child: GestureDetector(
                onTap: () => appSoundOn.value = !on,
                child: PixelChip(
                  label: on ? '\u266A' : '\u00D7',
                  fontSize: 12,
                  textColor: on ? AppColors.accent : AppColors.muted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 3,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _meter() {
    return Row(
      children: <Widget>[
        Expanded(
          child: SizedBox(
            height: 12,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.panel,
                border: Border.all(color: AppColors.black, width: 2),
              ),
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  return Stack(
                    children: <Widget>[
                      Container(color: AppColors.panel),
                      Container(
                        width: constraints.maxWidth * (_mood / 100),
                        color: _mood > 50 ? AppColors.good : AppColors.bad,
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '$_spawned/$kCampusBikes',
          style: pixelText(size: 11, color: AppColors.muted),
        ),
        const SizedBox(width: 8),
        Text(
          'BALIK $_fixed',
          style: pixelText(size: 11, color: AppColors.accent),
        ),
      ],
    );
  }

  Widget _scoreStrip() {
    return Row(
      children: <Widget>[
        Expanded(
          child: _ScoreBox(
            value: '$_fixed',
            label: 'DIPUTAR BALIK',
            color: AppColors.good,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ScoreBox(
            value: '$_escaped',
            label: 'LOLOS SALAH',
            color: AppColors.bad,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _ScoreBox(
            value: '$_spawned/$kCampusBikes',
            label: 'MOTOR',
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }

  Widget _hint() {
    return PixelFrame(
      color: AppColors.bg,
      shadowOffset: Offset.zero,
      borderWidth: 2,
      padding: const EdgeInsets.all(9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'MASUK: jalur hijau dari Jl. Universitas ke parkir P (kiri).',
            style: pixelText(size: 11.5, height: 1.3),
          ),
          const SizedBox(height: 3),
          Text(
            'KELUAR: jalur merah dari parkir P kembali ke Jl. Universitas.',
            style: pixelText(size: 11.5, height: 1.3),
          ),
          const SizedBox(height: 3),
          Text(
            'Gerbang sama, tengahnya beda. Motor ! salah jalur: ketuk untuk putar balik.',
            style: pixelText(size: 11.5, height: 1.3, color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _legend() {
    return PixelFrame(
      color: AppColors.bg,
      shadowOffset: Offset.zero,
      borderWidth: 2,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      child: Row(
        children: <Widget>[
          const _Swatch(color: kLaneIn, label: 'JALUR MASUK'),
          const SizedBox(width: 14),
          const _Swatch(color: kLaneOut, label: 'JALUR KELUAR'),
          const Spacer(),
          Text(
            'KETUK MOTOR !',
            style: pixelText(size: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return PixelFrame(
      color: AppColors.bg,
      shadowOffset: Offset.zero,
      borderWidth: 2,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Column(
        children: <Widget>[
          Text(
            value,
            style: pixelText(size: 19, weight: FontWeight.w700, color: color),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            textAlign: TextAlign.center,
            style: pixelText(size: 9, color: AppColors.muted),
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
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            border: Border.all(color: AppColors.black, width: 1.5),
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: pixelText(size: 10.5)),
      ],
    );
  }
}
