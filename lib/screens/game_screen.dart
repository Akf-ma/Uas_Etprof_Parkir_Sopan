import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../audio_service.dart';
import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/parking_lot_canvas.dart';
import '../widgets/pixel_ui.dart';
import 'result_screen.dart';

/// Layar bermain warung. Motor datang sendiri tiap `gap` detik, ada batas
/// waktu, dan meter kepuasan warga turun selama masih ada motor berantakan.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.day});

  final DayConfig day;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  static const double _dt = 0.1;

  final math.Random _rnd = math.Random();
  final List<MockBike> _bikes = <MockBike>[];

  Timer? _ticker;
  MockBike? _selected;
  late double _timeLeft;
  double _mood = 100;
  double _spawnClock = 0;
  int _spawned = 0;
  int _fixed = 0;
  bool _ended = false;
  String _message = '';

  double get _timeLimit => widget.day.timeLimit;

  @override
  void initState() {
    super.initState();
    _timeLeft = _timeLimit;
    _spawnClock = widget.day.gap - 1.2;
    _message = '${widget.day.title} (${widget.day.scene}): motor datang '
        'sendiri. Rapikan yang bertanda !';
    GameAudio.instance.playMusic(GameAudio.warungMusic);
    _ticker = Timer.periodic(const Duration(milliseconds: 100), _tick);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    GameAudio.instance.stopMusic();
    super.dispose();
  }

  /// Posisi parkir yang sah: tiga baris, tegak, tidak menutup pintu.
  List<List<int>> _legalSpots() {
    final List<List<int>> spots = <List<int>>[];
    for (final int y in LotRules.slotRows) {
      for (int x = 1; x < LotRules.width; x++) {
        if (y == 3 && (x == 4 || x == 5)) continue;
        spots.add(<int>[x, y, 1]);
      }
    }
    return spots;
  }

  /// Posisi yang bikin masalah: melintang, di lorong, di trotoar, atau
  /// menutup pintu warung.
  List<List<int>> _badSpots() {
    final List<List<int>> spots = <List<int>>[];
    for (final int y in LotRules.slotRows) {
      for (int x = 1; x < LotRules.width - 1; x++) {
        spots.add(<int>[x, y, 0]);
      }
    }
    for (final int y in <int>[5, 6, 10, 11, 12]) {
      for (int x = 0; x < LotRules.width; x++) {
        spots.add(<int>[x, y, 1]);
      }
    }
    for (int x = 0; x < LotRules.width; x++) {
      spots.add(<int>[x, 2, 1]);
    }
    spots.add(<int>[4, 3, 1]);
    spots.add(<int>[5, 3, 1]);
    spots.add(<int>[1, 6, 0]);
    spots.add(<int>[5, 5, 0]);
    return spots;
  }

  void _spawn() {
    final bool wantBad = _rnd.nextDouble() < widget.day.badRate;
    List<List<int>> spots = wantBad ? _badSpots() : _legalSpots();
    spots.shuffle(_rnd);
    List<int>? pick;
    for (final List<int> spot in spots) {
      if (LotRules.canPlace(spot[0], spot[1], spot[2] == 1, _bikes)) {
        pick = spot;
        break;
      }
    }
    if (pick == null) {
      if (wantBad) {
        spots = _legalSpots()..shuffle(_rnd);
        for (final List<int> spot in spots) {
          if (LotRules.canPlace(spot[0], spot[1], true, _bikes)) {
            pick = spot;
            break;
          }
        }
      }
      if (pick == null) {
        _spawned++;
        return;
      }
    }

    final int i = _spawned;
    final MockBike bike = MockBike(
      id: 'bike-$i',
      name: kNames[i % kNames.length],
      color: kBikeColors[i % kBikeColors.length],
      x: pick[0],
      y: LotRules.height - 1,
      vertical: pick[2] == 1,
    );
    bike.driveToY = pick[1];
    if (bike.driveToY == bike.y) bike.driveToY = null;
    _bikes.add(bike);
    _spawned++;
  }

  void _tick(Timer timer) {
    if (!mounted || _ended) return;

    setState(() {
      _timeLeft = math.max(0, _timeLeft - _dt);
      _spawnClock += _dt;
      if (_spawned < widget.day.bikes && _spawnClock >= widget.day.gap) {
        _spawnClock = 0;
        _spawn();
      }

      for (final MockBike bike in _bikes) {
        if (bike.talk > 0) bike.talk = math.max(0, bike.talk - _dt);
        final int? target = bike.driveToY;
        if (target == null) continue;
        bike.y -= 1;
        if (bike.y <= target) {
          bike.y = target;
          bike.driveToY = null;
          _onArrive(bike);
        }
      }

      final int messy = _bikes
          .where(
            (MockBike b) =>
                !b.driving && !LotRules.isLegal(b.x, b.y, b.vertical),
          )
          .length;
      if (messy > 0) _mood = math.max(0, _mood - _dt);
    });

    _checkEnd();
  }

  void _onArrive(MockBike bike) {
    if (LotRules.isLegal(bike.x, bike.y, bike.vertical)) return;
    final String quote =
        kBadParkingQuotes[_rnd.nextInt(kBadParkingQuotes.length)];
    bike.talk = 3.2;
    _message = '"$quote"\nMotor ${bike.name} parkir asal, ketuk motornya.';
    GameAudio.instance.sfx(GameAudio.sfxWrong);
  }

  void _checkEnd() {
    if (_ended) return;
    final bool allCame =
        _spawned >= widget.day.bikes && _bikes.every((MockBike b) => !b.driving);
    final bool allLegal =
        _bikes.every((MockBike b) => LotRules.isLegal(b.x, b.y, b.vertical));
    if (allCame && allLegal) {
      _finish(true);
      return;
    }
    if (_mood <= 0) {
      _finish(false);
      return;
    }
    if (_timeLeft <= 0) _finish(_mood >= 50);
  }

  void _finish(bool win) {
    if (_ended || !mounted) return;
    _ended = true;
    _ticker?.cancel();
    GameAudio.instance.sfx(win ? GameAudio.sfxWin : GameAudio.sfxLose);
    GameAudio.instance.stopMusic();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ResultScreen(
          win: win,
          dayIndex: widget.day.index,
          mood: _mood.round(),
          fixed: _fixed,
        ),
      ),
    );
  }

  void _select(MockBike? bike) {
    if (bike == null) return;
    GameAudio.instance.sfx(GameAudio.sfxTap);
    setState(() {
      _selected = bike;
      if (bike.driving) {
        _message = 'Motor ${bike.name} masih jalan ke tempat parkir.';
        return;
      }
      _message = LotRules.isLegal(bike.x, bike.y, bike.vertical)
          ? 'Motor ${bike.name} sudah rapi.'
          : LotRules.why(bike);
    });
  }

  void _afterMove(MockBike bike, bool wasLegal) {
    final bool nowLegal = LotRules.isLegal(bike.x, bike.y, bike.vertical);
    setState(() {
      if (nowLegal && !wasLegal) {
        _fixed++;
        bike.talk = 0;
        _mood = math.min(100, _mood + 4);
        _message = 'Mantap! Motor ${bike.name} sudah rapi.';
        GameAudio.instance.sfx(GameAudio.sfxFix);
      } else {
        _message = nowLegal
            ? 'Motor ${bike.name} sudah rapi.'
            : LotRules.why(bike);
      }
    });
  }

  void _nudge(int dx, int dy) {
    final MockBike? bike = _selected;
    if (bike == null) {
      setState(() => _message = 'Ketuk dulu motornya, baru geser.');
      return;
    }
    if (bike.driving) {
      setState(() => _message = 'Tunggu motornya berhenti dulu.');
      return;
    }
    final int nx = bike.x + dx;
    final int ny = bike.y + dy;
    if (!LotRules.canPlace(nx, ny, bike.vertical, _bikes, ignoreId: bike.id)) {
      setState(
        () => _message =
            'Tak bisa, terhalang. Coba arah lain atau geser motor di sebelahnya.',
      );
      return;
    }
    final bool wasLegal = LotRules.isLegal(bike.x, bike.y, bike.vertical);
    setState(() {
      bike.x = nx;
      bike.y = ny;
    });
    _afterMove(bike, wasLegal);
  }

  void _rotate() {
    final MockBike? bike = _selected;
    if (bike == null) {
      setState(() => _message = 'Ketuk dulu motornya, baru diputar.');
      return;
    }
    if (bike.driving) {
      setState(() => _message = 'Tunggu motornya berhenti dulu.');
      return;
    }
    final bool wasLegal = LotRules.isLegal(bike.x, bike.y, bike.vertical);
    final List<List<int>> candidates = <List<int>>[
      <int>[bike.x, bike.y],
      <int>[bike.x - 1, bike.y],
      <int>[bike.x, bike.y - 1],
      <int>[bike.x - 1, bike.y - 1],
      <int>[bike.x + 1, bike.y],
      <int>[bike.x, bike.y + 1],
    ];
    for (final List<int> spot in candidates) {
      if (LotRules.canPlace(
        spot[0],
        spot[1],
        !bike.vertical,
        _bikes,
        ignoreId: bike.id,
      )) {
        setState(() {
          bike.x = spot[0];
          bike.y = spot[1];
          bike.vertical = !bike.vertical;
        });
        _afterMove(bike, wasLegal);
        return;
      }
    }
    setState(() => _message = 'Tak ada ruang untuk memutar. Geser dulu.');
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
            height: 52,
            child: Center(
              child: Text(
                _message,
                textAlign: TextAlign.center,
                style: pixelText(size: 14, height: 1.3),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: PixelFrame(
                padding: EdgeInsets.zero,
                shadowOffset: const Offset(4, 4),
                child: AspectRatio(
                  aspectRatio: kArtW / kArtH,
                  child: ParkingLotCanvas(
                    bikes: _bikes,
                    selectedId: _selected?.id,
                    onSelect: _select,
                    dayIndex: widget.day.index,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 250),
              child: _pad(context),
            ),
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
          label: '${widget.day.title.toUpperCase()} · ${widget.day.scene}',
          color: widget.day.color,
          textColor: widget.day.index == 2 ? Colors.white : AppColors.ink,
          fontSize: 11,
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
          '$_spawned/${widget.day.bikes}',
          style: pixelText(size: 11.5, color: AppColors.muted),
        ),
      ],
    );
  }

  Widget _pad(BuildContext context) {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              flex: 4,
              child: PixelButton(
                label: 'Putar',
                primary: true,
                height: 48,
                fontSize: 14,
                onPressed: _rotate,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 3,
              child: PixelButton(
                label: '\u25B2',
                height: 48,
                fontSize: 15,
                onPressed: () => _nudge(0, -1),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              flex: 4,
              child: PixelButton(
                label: 'Sudahi',
                height: 48,
                fontSize: 14,
                onPressed: () => _finish(_mood >= 50),
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Row(
          children: <Widget>[
            Expanded(
              child: PixelButton(
                label: '\u25C0',
                height: 48,
                fontSize: 15,
                onPressed: () => _nudge(-1, 0),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: PixelButton(
                label: '\u25BC',
                height: 48,
                fontSize: 15,
                onPressed: () => _nudge(0, 1),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: PixelButton(
                label: '\u25B6',
                height: 48,
                fontSize: 15,
                onPressed: () => _nudge(1, 0),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
