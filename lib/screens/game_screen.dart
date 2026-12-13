import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../app_state.dart';
import '../models/mock_data.dart';
import '../theme.dart';
import '../widgets/parking_lot_canvas.dart';
import '../widgets/pixel_ui.dart';
import 'result_screen.dart';

/// Mockup layar bermain: HUD, meter warga, lapangan, dan pad kontrol.
/// Gerak motor masih bisa dicoba, tapi belum ada spawn otomatis,
/// timer kepuasan, atau suara.
class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.day});

  final DayConfig day;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<MockBike> _bikes;
  late int _arrived;
  late String _message;
  MockBike? _selected;
  int _mood = 100;
  int _fixed = 0;

  @override
  void initState() {
    super.initState();
    _bikes = mockBikesForDay(widget.day.index);
    _arrived = math.min(widget.day.bikes, 4 + widget.day.index * 2);
    _message = '${widget.day.title}: rapikan motor yang bertanda !';
  }

  void _select(MockBike? bike) {
    if (bike == null) return;
    setState(() {
      _selected = bike;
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
        _mood = math.min(100, _mood + 4);
        _message = 'Mantap! Motor ${bike.name} sudah rapi.';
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

  void _finish() {
    final bool win = _mood >= 50;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext context) => ResultScreen(
          win: win,
          dayIndex: widget.day.index,
          mood: _mood,
          fixed: _fixed,
        ),
      ),
    );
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
            height: 56,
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
          label: widget.day.title.toUpperCase(),
          color: AppColors.accent,
          textColor: AppColors.ink,
          fontSize: 11,
        ),
        const Spacer(),
        Text(
          'Datang $_arrived/${widget.day.bikes}',
          style: pixelText(size: 13, color: AppColors.fg),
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
    return SizedBox(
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
                label: 'Selesai',
                height: 48,
                fontSize: 14,
                onPressed: _finish,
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
