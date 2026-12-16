import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/pingo_story.dart';
import 'package:haze_bot_app/services/chat_samples.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'play, interrupt and replace metered recordings in both languages',
    (tester) async {
      final voice = RobotVoiceService();
      addTearDown(voice.dispose);
      const timeout = Duration(seconds: 10);

      for (final language in ['en-US', 'pt-BR']) {
        final started = Completer<void>();
        var changes = 0;
        void onLevel() {
          if (voice.level.value > 0.05) {
            changes++;
            if (!started.isCompleted) started.complete();
          }
        }

        voice.level.addListener(onLevel);
        final story = voice.playRecordedLine(
          PingoPage.theirTurn.readAloud(language),
          language,
        );
        await started.future.timeout(timeout);
        await voice.stopPlayback();
        expect(await story.timeout(timeout), isTrue);
        expect(voice.level.value, 0);
        changes = 0;
        final comfort = HazeTurn.interpret('im sad', language).localReply!;
        expect(
          await voice.playRecordedLine(comfort, language).timeout(timeout),
          isTrue,
        );
        expect(changes, greaterThan(10));
        expect(voice.level.value, 0);
        changes = 0;
        final locale = language == 'pt-BR' ? AppLocale.pt : AppLocale.en;
        final demo = locale.translations.day.teethTry;
        expect(
          await voice.playRecordedLine(demo, language).timeout(timeout),
          isTrue,
        );
        expect(changes, greaterThan(10));
        expect(voice.level.value, 0);
        final samples = ChatSamples();
        for (final text in ['hi', 'What is that?']) {
          changes = 0;
          final turn = HazeTurn.interpret(text, language);
          await voice
              .playChatSample(samples.choose(turn, language)!)
              .timeout(timeout);
          expect(changes, greaterThan(2));
          expect(voice.level.value, 0);
        }
        voice.level.removeListener(onLevel);
        expect(
          await voice.playRecordedLine('No recording for this.', language),
          isFalse,
        );
      }
    },
  );
}
