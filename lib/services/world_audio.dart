import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../models/haze_world.dart';
import 'robot_voice_service.dart';

/// One garden visit. The music and effect handles are independent of Haze's
/// voice, so switching songs can never cancel speech or light up the mouth.
class WorldAudio {
  WorldAudio(this.voice);

  final RobotVoiceService voice;
  static int _visits = 0;
  final _visit = ++_visits;
  final _assets = <String, Future<AudioSource?>>{};
  SoLoud get _engine => SoLoud.instance;
  SoundHandle? _song, _fading, _effect;
  String? _track;
  bool _paused = false, _effects = false, _closed = false;
  int _musicRequest = 0, _effectRequest = 0;
  static const _transition = Duration(milliseconds: 650);

  Future<AudioSource?> _source(String file) =>
      _assets.putIfAbsent(file, () async {
        try {
          if (!await voice.playbackReady || _closed) return null;
          final data = await rootBundle.load('assets/sounds/world/$file');
          if (_closed) return null;
          // A quick exit/re-entry may overlap disposal of the previous visit.
          return await _engine.loadMem(
            'garden_${_visit}_$file',
            Uint8List.sublistView(data),
          );
        } catch (e) {
          debugPrint('Garden audio unavailable ($file): $e');
          return null;
        }
      });

  bool _valid(SoundHandle? handle) =>
      handle != null && _engine.getIsValidVoiceHandle(handle);

  Future<void> _stop(SoundHandle? handle) async {
    try {
      if (_valid(handle)) await _engine.stop(handle!);
    } catch (e) {
      debugPrint('Garden audio could not stop: $e');
    }
  }

  /// Pause preserves the playhead. Mute and leaving the route stop it.
  void update({
    required bool music,
    required bool night,
    required bool effects,
    required bool paused,
  }) {
    if (_closed) return;
    final track = music ? (night ? 'moon.ogg' : 'sun.ogg') : null;
    // Start the mixer at opt-in, before the first physical contact. A music
    // request already does this while it loads the score.
    if (!_effects && effects && !paused && !music) {
      unawaited(voice.playbackReady);
    }
    if (_effects && (!effects || paused)) cancelEffect();
    _effects = effects && !paused;
    if (_paused == paused && _track == track) return;
    _paused = paused;
    _track = track;
    final request = ++_musicRequest;
    try {
      unawaited(_stop(_fading));
      _fading = null;
      if (track == null) {
        unawaited(_stop(_song));
        _song = null;
      } else if (paused) {
        if (_valid(_song)) _engine.setPause(_song!, true);
      } else {
        unawaited(_playMusic(track, request));
      }
    } catch (e) {
      debugPrint('Garden audio change failed: $e');
    }
  }

  String? _playing;
  Future<void> _playMusic(String file, int request) async {
    final source = await _source(file);
    if (_closed || request != _musicRequest) return;
    try {
      if (_valid(_song)) {
        if (_playing == file) {
          _engine.setPause(_song!, false);
          return;
        }
        if (_engine.getPause(_song!) || source == null) {
          unawaited(_stop(_song));
        } else {
          _fading = _song;
          _engine.fadeVolume(_song!, 0, _transition);
          _engine.scheduleStop(_song!, _transition);
        }
      }
      _song = null;
      if (source == null) return;
      _playing = file;
      final handle = _engine.play(source, volume: .001, looping: true);
      _song = handle;
      _engine.fadeVolume(handle, .39, _transition);
    } catch (e) {
      debugPrint('Garden music unavailable: $e');
    }
  }

  void cancelEffect() {
    _effectRequest++;
    unawaited(_stop(_effect));
    _effect = null;
  }

  Future<void> cue(WorldCue cue, double gain, double rate) async {
    if (!_effects || _closed) return;
    final request = ++_effectRequest;
    final age = Stopwatch()..start();
    final source = await _source('${cue.name}.wav');
    if (_closed || request != _effectRequest || source == null) return;
    // A very late sound would belong to the next bounce or footstep.
    if (age.elapsedMilliseconds > 200) return;
    try {
      unawaited(_stop(_effect));
      final handle = _engine.play(source, volume: .38 * gain);
      _effect = handle;
      if (rate != 1) _engine.setRelativePlaySpeed(handle, rate);
    } catch (e) {
      debugPrint('Garden effect unavailable: $e');
    }
  }

  Future<void> dispose() async {
    if (_closed) return;
    _closed = true;
    await Future.wait([_stop(_effect), _stop(_song), _stop(_fading)]);
    for (final pending in _assets.values) {
      try {
        final source = await pending;
        if (source != null) await _engine.disposeSource(source);
      } catch (e) {
        debugPrint('Garden audio cleanup failed: $e');
      }
    }
    _assets.clear();
  }
}
