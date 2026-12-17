import 'package:flutter_soloud/flutter_soloud.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:haze_bot_app/models/haze_world.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/services/world_audio.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('loop, pause, swap, simultaneous garden effects and clean exit', (
    tester,
  ) async {
    final voice = RobotVoiceService();
    addTearDown(voice.dispose);
    final garden = WorldAudio(voice);
    addTearDown(garden.dispose);
    expect(await voice.playbackReady, isTrue);
    final engine = SoLoud.instance;
    void visit({bool night = false, bool paused = false, bool music = true}) =>
        garden.update(
          music: music,
          night: night,
          effects: true,
          paused: paused,
        );
    List<SoundHandle> active() => engine.activeSounds
        .expand((s) => s.handles)
        .where(engine.getIsValidVoiceHandle)
        .toList();
    Future<void> waitForSong() async {
      for (int i = 0; i < 100 && active().isEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await Future<void>.delayed(const Duration(milliseconds: 920));
    }

    visit();
    await waitForSong();
    final sun = active().single;
    expect(engine.getLooping(sun), isTrue);
    expect(engine.getVolume(sun), closeTo(.39, .02));
    final length = engine.getLength(engine.activeSounds.single);
    expect(length.inSeconds, 65);
    engine.seek(sun, length - const Duration(milliseconds: 250));
    await Future<void>.delayed(const Duration(milliseconds: 700));
    expect(engine.getPosition(sun).inMilliseconds, inInclusiveRange(100, 1500));
    visit(paused: true);
    expect(engine.getPause(sun), isTrue);
    final at = engine.getPosition(sun);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(engine.getPosition(sun), at);
    visit();
    await Future<void>.delayed(const Duration(milliseconds: 320));
    expect(engine.getPosition(sun), greaterThan(at));
    visit(night: true);
    await Future<void>.delayed(const Duration(seconds: 2));
    final moon = active().single;
    expect(moon, isNot(sun));
    expect(engine.getLooping(moon), isTrue);
    for (final cue in WorldCue.values) {
      await garden.cue(cue, 1, 1);
      expect(active(), hasLength(2), reason: cue.name);
      await Future<void>.delayed(const Duration(milliseconds: 470));
    }
    await voice.playChatSample('assets/voices/chat/hug_1.wav');
    expect(active().single, moon);
    visit(music: false);
    await Future<void>.delayed(const Duration(milliseconds: 250));
    expect(active(), isEmpty);
    visit();
    visit(night: true);
    await garden.dispose();
    expect(engine.activeSounds, isEmpty);
  });
}
