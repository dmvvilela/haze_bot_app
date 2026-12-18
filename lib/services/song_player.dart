import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_soloud/flutter_soloud.dart';

import '../models/song.dart';
import 'robot_voice_service.dart';

/// A single route owns one compressed track. Never stop or dispose the
/// shared mixer, which also serves chat, the garden and the board.
class SongAudio {
  SongAudio(this.voice);
  final RobotVoiceService voice;
  static int _visit = 0;
  SoLoud get _engine => SoLoud.instance;
  AudioSource? _source;
  SoundHandle? _handle;
  bool _disposed = false;

  Future<void> prepare(HazeSong song) async {
    if (!await voice.playbackReady) throw StateError('Mixer unavailable');
    if (_disposed) return;
    final bytes = await rootBundle.load(song.audio);
    if (_disposed) return;
    final source = await _engine.loadMem(
      'song_${++_visit}_${song.id}.ogg',
      Uint8List.sublistView(bytes),
      mode: LoadMode.disk,
    );
    if (_disposed) {
      await _engine.disposeSource(source);
    } else {
      _source = source;
    }
  }

  bool get _valid => _handle != null && _engine.getIsValidVoiceHandle(_handle!);

  void start(int ms) {
    if (!_valid) _handle = _engine.play(_source!, paused: true, volume: .72);
    _engine.seek(_handle!, Duration(milliseconds: ms));
    _engine.setPause(_handle!, false);
  }

  int? get position =>
      _valid ? _engine.getPosition(_handle!).inMilliseconds : null;

  void pause() {
    if (_valid) _engine.setPause(_handle!, true);
  }

  Future<void> close() async {
    _disposed = true;
    final source = _source;
    _source = null;
    if (source != null) await _engine.disposeSource(source);
  }
}

/// Follow the native playhead, even after a seek or a slow frame. A one-line
/// listen always ends in silence and leaves the same phrase ready to try.
class SongPlayer extends ChangeNotifier {
  SongPlayer(this.song, this.lines, this._audio);

  final HazeSong song;
  final List<SongLine> lines;
  final SongAudio _audio;
  Future<void>? _loading;
  Timer? _clock;
  int _request = 0;
  int _ms = 0;
  SongLine? _practice;
  bool _playing = false, _failed = false, _closed = false;
  bool get playing => _playing;
  bool get failed => _failed;
  int get position => _ms;
  int get index => SongLine.indexAt(lines, _ms);
  bool get finished => _ms >= song.lengthMs;
  bool get practicing => _practice != null;

  Future<void> play({bool lineOnly = false}) async {
    if (_closed) return;
    if (lineOnly && index == lines.length) return;
    pause();
    final request = ++_request;
    if (finished) _ms = 0;
    if (lineOnly) {
      _practice = lines[index];
      _ms = _practice!.start;
    }
    _failed = false;
    _playing = true;
    notifyListeners();
    try {
      await (_loading ??= _audio.prepare(song).onError<Object>((error, stack) {
        _loading = null;
        Error.throwWithStackTrace(error, stack);
      }));
      if (_request != request || _closed) return;
      _audio.start(_ms);
      _clock = Timer.periodic(const Duration(milliseconds: 50), (_) => _tick());
    } catch (error) {
      if (!_closed && request == _request) _fail(error);
    }
  }

  void _tick() {
    try {
      final at = _audio.position;
      final line = _practice;
      if (line != null && (at == null || at >= line.end)) {
        _ms = line.start;
        pause();
      } else if (at == null || at >= song.lengthMs) {
        _ms = song.lengthMs;
        pause();
      } else {
        _ms = at;
        notifyListeners();
      }
    } catch (error) {
      _fail(error);
    }
  }

  void _fail(Object error) {
    debugPrint('Song playback unavailable: $error');
    _failed = true;
    pause();
  }

  void pause() {
    if (!_playing) return;
    _request++;
    _playing = false;
    _practice = null;
    _clock?.cancel();
    try {
      _audio.pause();
    } catch (error) {
      debugPrint('Song pause failed: $error');
      _failed = true;
    }
    notifyListeners();
  }

  void seek(int ms) {
    if (_closed) return;
    final resume = playing;
    pause();
    _ms = ms.clamp(0, song.lengthMs);
    if (resume && !finished) {
      unawaited(play());
    } else {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _closed = true;
    _clock?.cancel();
    unawaited(
      _audio.close().catchError((Object error) {
        debugPrint('Song cleanup failed: $error');
      }),
    );
    super.dispose();
  }
}
