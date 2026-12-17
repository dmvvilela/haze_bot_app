import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/services/sound_service.dart';

class _Sounds extends SoundService {
  final notes = <HazeSound>[];
  int stops = 0;
  @override
  Future<void> stopCue() async => stops++;
  @override
  Future<void> cue(HazeSound sound) async {
    notes.add(sound);
  }
}

void main() {
  final messenger =
      TestWidgetsFlutterBinding.ensureInitialized().defaultBinaryMessenger;
  test('older preferences keep the family cues opt-in', () {
    final config = RobotConfig.fromJson({'soundEnabled': true});
    expect(config.playSounds, isFalse);
    expect(config.worldMusic, isFalse);
    expect(
      RobotConfig.fromJson(
        config.copyWith(worldMusic: true).toJson(),
      ).worldMusic,
      isTrue,
    );
    expect(config.touchFeedback, isFalse);
    expect(
      RobotConfig.fromJson(
        config.copyWith(playSounds: true, touchFeedback: true).toJson(),
      ).touchFeedback,
      isTrue,
    );
  });
  for (final hardware in [false, true]) {
    testWidgets('sound and touch are independent, haptic hardware $hardware', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final sounds = _Sounds();
      var taps = 0;
      messenger.setMockMethodCallHandler(
        const MethodChannel('haze/feedback'),
        (call) async => hardware,
      );
      messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'HapticFeedback.vibrate') taps++;
        return null;
      });
      final robot = RobotFaceCubit(sounds: sounds);
      addTearDown(robot.close);
      await tester.pump();
      robot.playCue(HazeSound.snuggle);
      await tester.pump();
      expect(taps, 0);
      expect(sounds.notes, isEmpty);
      robot.setTouchFeedback(true);
      robot.playCue(HazeSound.snuggle);
      await tester.pump();
      expect(taps, hardware ? 1 : 0);
      expect(sounds.notes, isEmpty);
      robot.setTouchFeedback(false);
      robot.setPlaySounds(true);
      robot.playCue(HazeSound.turn);
      robot.toggleSound();
      robot.playCue(HazeSound.softWin);
      await tester.pump();
      expect(sounds.notes, [HazeSound.turn]);
      expect(taps, hardware ? 1 : 0);
    });
  }
  testWidgets(
    'face gestures have one wordless voice and give way to the board',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final sounds = _Sounds();
      final robot = RobotFaceCubit(sounds: sounds);
      addTearDown(robot.close);
      await tester.pump();
      robot.onTap();
      robot.updateExpression(RobotExpression.confused);
      robot.updateExpression(RobotExpression.excited);
      robot.cuddle();
      expect(sounds.notes, [
        HazeSound.aha,
        HazeSound.ponder,
        HazeSound.giggle,
        HazeSound.hum,
      ]);
      robot.enterBoard();
      expect(sounds.stops, greaterThan(0));
      robot.updateExpression(RobotExpression.happy);
      robot.leaveBoard();
      robot.toggleSound();
      robot.updateExpression(RobotExpression.happy);
      expect(sounds.notes, hasLength(4));
      robot.toggleSound();
      robot.updateExpression(RobotExpression.happy);
      expect(sounds.notes.last, HazeSound.greet);
      await tester.pump(const Duration(seconds: 1));
    },
  );

  test('family sounds are short, mono PCM assets', () async {
    for (final cue in [
      HazeSound.turn,
      HazeSound.softWin,
      HazeSound.snuggle,
      HazeSound.greet,
      HazeSound.ponder,
      HazeSound.aha,
      HazeSound.giggle,
      HazeSound.hum,
    ]) {
      final bytes = await rootBundle.load('assets/sounds/${cue.name}.wav');
      expect(bytes.getUint16(20, Endian.little), 1);
      expect(bytes.getUint16(22, Endian.little), 1);
      expect(bytes.getUint16(34, Endian.little), 16);
      expect(bytes.lengthInBytes, inInclusiveRange(8000, 62000));
    }
  });
}
