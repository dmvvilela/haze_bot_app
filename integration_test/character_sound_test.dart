import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:haze_bot_app/services/sound_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'character clips finish, stop, and replace one another on device',
    (tester) async {
      final player = AudioPlayer();
      final sounds = SoundService(cuePlayer: player);
      addTearDown(sounds.dispose);
      for (final sound in [
        HazeSound.greet,
        HazeSound.ponder,
        HazeSound.aha,
        HazeSound.giggle,
        HazeSound.hum,
      ]) {
        final complete = player.onPlayerComplete.first.timeout(
          const Duration(seconds: 6),
        );
        await sounds.cue(sound);
        await complete;
      }
      await sounds.cue(HazeSound.hum);
      await sounds.stopCue();
      expect(player.state, isNot(PlayerState.playing));
      await sounds.cue(HazeSound.giggle);
      await sounds.cue(HazeSound.ponder);
      await player.onPlayerComplete.first.timeout(const Duration(seconds: 6));
      sounds.enabled = false;
      await sounds.cue(HazeSound.greet);
      expect(player.state, isNot(PlayerState.playing));
    },
  );
}
