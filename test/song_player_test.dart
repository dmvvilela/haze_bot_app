import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/song.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/services/song_player.dart';

class _Audio extends SongAudio {
  _Audio() : super(RobotVoiceService());

  final starts = <int>[];
  late final loading = Completer<void>();
  bool closed = false, paused = true;
  bool fail = false;

  @override
  int? position;

  @override
  Future<void> prepare(HazeSong song) async {
    if (fail) throw StateError('unavailable');
    await loading.future;
  }

  @override
  void start(int ms) {
    starts.add(ms);
    paused = false;
    position = ms;
  }

  @override
  void pause() => paused = true;

  @override
  Future<void> close() async => closed = true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final song in HazeSong.values) {
    test('${song.title} has a complete local score and artwork', () async {
      final lines = await song.lyrics();
      expect(lines, hasLength(song == HazeSong.street ? 12 : 18));
      expect(File(song.audio).readAsBytesSync().take(4), 'OggS'.codeUnits);
      expect(File(song.cover).existsSync(), isTrue);
      expect(File(song.picture(lines.length)).existsSync(), isTrue);
      var end = 0;
      for (final (i, line) in lines.indexed) {
        expect(File(song.picture(i)).lengthSync(), greaterThan(1000));
        expect(line.start, greaterThanOrEqualTo(end));
        expect(line.end, inInclusiveRange(line.start + 1, song.lengthMs));
        expect(line.words.length, line.offsets.length);
        expect(line.wordAt(line.start - 1), -1);
        expect(line.wordAt(line.end), -1);
        for (final (j, offset) in line.offsets.indexed) {
          expect(line.wordAt(line.start + offset), j);
          expect(SongLine.indexAt(lines, line.start + offset), i);
        }
        end = line.end;
      }
      expect(SongLine.indexAt(lines, 0), 0);
      expect(SongLine.indexAt(lines, end), lines.length);
    });
  }

  final lines = [
    SongLine.fromFilm([
      1,
      3.7,
      'First line',
      [0, .8],
    ]),
    SongLine.fromFilm([
      4,
      7,
      'Second line',
      [0, 1.2],
    ]),
  ];
  late _Audio audio;
  late SongPlayer player;
  setUp(() {
    audio = _Audio();
    player = SongPlayer(HazeSong.street, lines, audio);
  });
  tearDown(() {
    if (!audio.closed) player.dispose();
  });

  test('a delayed load cannot start after pause or leaving', () async {
    final first = player.play();
    player.pause();
    final second = player.play(lineOnly: true);
    player.dispose();
    audio.loading.complete();
    await Future.wait([first, second]);
    expect(audio.closed, isTrue);
    expect(audio.starts, isEmpty);
  });

  testWidgets(
    'only the most recent seek may play, practice stops at the line boundary',
    (tester) async {
      final first = player.play();
      player.seek(4300);
      audio.loading.complete();
      await first;
      await tester.pump();
      expect(audio.starts, [4300]);
      await player.play(lineOnly: true);
      expect(audio.starts, [4300, 4000]);
      expect(player.practicing, isTrue);
      audio.position = 7001;
      await tester.pump(const Duration(milliseconds: 90));
      expect(player.position, 4000);
      expect(audio.paused, isTrue);
      expect(player.playing, isFalse);
      player.seek(1234);
      expect(audio.paused, isTrue);
      expect(player.position, 1234);
    },
  );

  testWidgets('a load failure can retry and the outro does not auto-play', (
    tester,
  ) async {
    audio.fail = true;
    await player.play();
    expect(player.failed, isTrue);
    audio.fail = false;
    audio.loading.complete();
    await player.play();
    expect(player.failed, isFalse);
    audio.position = null;
    await tester.pump(const Duration(milliseconds: 100));
    expect(player.finished, isTrue);
    expect(player.playing, isFalse);
    await player.play();
    expect(audio.starts, [0, 0]);
    player.pause();
  });
}
