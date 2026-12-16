import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'app_state.dart';

/// Musik latar 8-bit + efek suara sederhana untuk semua layar game.
/// Menghormati toggle [appSoundOn] di menu dan HUD.
class GameAudio {
  GameAudio._() {
    appSoundOn.addListener(_onSoundChanged);
  }

  static final GameAudio instance = GameAudio._();

  static const String specialMusic = 'audio/spesial_loop.wav';
  static const String warungMusic = 'audio/warung_loop.wav';

  static const String sfxTap = 'audio/sfx_tap.wav';
  static const String sfxWrong = 'audio/sfx_wrong.wav';
  static const String sfxFix = 'audio/sfx_fix.wav';
  static const String sfxWin = 'audio/sfx_win.wav';
  static const String sfxLose = 'audio/sfx_lose.wav';

  final AudioPlayer _music = AudioPlayer();
  AudioPlayer? _fx;

  String? _track;
  bool _wantMusic = false;
  bool _paused = false;
  bool _started = false;

  Future<void> _start(String asset) async {
    try {
      await _music.stop();
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.42);
      await _music.play(AssetSource(asset));
      _started = true;
    } catch (e) {
      _started = false;
      debugPrint('Audio musik gagal diputar: $e');
    }
  }

  /// Putar musik latar (loop). Panggil di initState layar game.
  Future<void> playMusic(String asset) async {
    _wantMusic = true;
    if (_track != asset) {
      _track = asset;
      _paused = false;
      _started = false;
      if (appSoundOn.value) await _start(asset);
      return;
    }
    if (appSoundOn.value && _paused) {
      _paused = false;
      if (_started) {
        try {
          await _music.resume();
        } catch (_) {
          await _start(asset);
        }
      } else {
        await _start(asset);
      }
    }
  }

  /// Hentikan musik latar saat keluar dari layar game.
  void stopMusic() {
    _wantMusic = false;
    _track = null;
    _paused = false;
    _started = false;
    try {
      _music.stop();
    } catch (_) {}
  }

  /// Efek suara sekali putar.
  Future<void> sfx(String asset) async {
    if (!appSoundOn.value) return;
    try {
      final AudioPlayer player = _fx ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource(asset), volume: 0.75);
    } catch (e) {
      debugPrint('Audio sfx gagal diputar: $e');
    }
  }

  void _onSoundChanged() {
    if (!appSoundOn.value) {
      if (_wantMusic) {
        _paused = true;
        if (_started) {
          try {
            _music.pause();
          } catch (_) {}
        }
      }
      return;
    }
    if (_wantMusic && _track != null && _paused) {
      _paused = false;
      if (_started) {
        try {
          _music.resume();
        } catch (_) {
          _start(_track!);
        }
      } else {
        _start(_track!);
      }
    }
  }
}
