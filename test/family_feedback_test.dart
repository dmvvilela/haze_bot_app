import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/services/sound_service.dart';

class _Sounds extends SoundService {
  final notes = <HazeSound>[];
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
  test('family sounds are short, mono PCM assets', () async {
    for (final cue in [HazeSound.turn, HazeSound.softWin, HazeSound.snuggle]) {
      final bytes = await rootBundle.load('assets/sounds/${cue.name}.wav');
      expect(bytes.getUint16(22, Endian.little), 1);
      expect(bytes.lengthInBytes, inInclusiveRange(8000, 62000));
    }
  });
}
