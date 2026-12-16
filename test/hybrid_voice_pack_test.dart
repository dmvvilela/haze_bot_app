import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/models/day_plan.dart';
import 'package:haze_bot_app/models/feeling_story.dart';
import 'package:haze_bot_app/models/pingo_story.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/services/hybrid_voice_pack.dart';
import 'package:haze_bot_app/widgets/day_picture.dart';
import 'package:haze_bot_app/widgets/day_scene.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final pack = HybridVoicePack();

  for (final language in ['en-US', 'pt-BR']) {
    test('$language covers every page, reply and spoken expression', () async {
      LocaleSettings.setLocaleSync(
        language == 'pt-BR' ? AppLocale.pt : AppLocale.en,
      );
      final lines = {
        for (final page in PingoPage.values) page.readAloud(language),
        for (final story in FeelingStory.values) ...{
          story.readAloud(language),
          for (final feeling in story.feelings.keys)
            story.readAloud(language, feeling: feeling),
          for (final action in story.actions)
            story.readAloud(language, action: action),
        },
        for (final phrase in [
          'hello',
          'thank you',
          'hug',
          'i love you',
          'i did it',
          'im happy',
          'haha',
          'im tired',
          'im sad',
          'im scared',
          'im angry',
          'stay with me',
        ])
          HazeTurn.interpret(phrase, language).localReply!,
        for (final face in RobotExpression.values)
          t['expressions.${face.name}'] as String,
      };
      // The happy check-in and the corresponding chat reply share a take.
      final day = t.day;
      lines.addAll({
        day.prompt,
        day.pick,
        day.pickNext,
        day.unsureReply,
        day.restOffer,
        day.sideBySide,
        day.win,
        day.finish,
        for (final word in BoardWord.values)
          if (word.group == BoardGroup.feelings && word != BoardWord.sleepy)
            word.text(language).reply,
        for (final task in DayTask.values) ...{
          task.demonstration(DemoBeat.trying),
          task.demonstration(DemoBeat.finish),
          task.praise,
        },
      });
      expect(await pack.lookup(day.quiet, language), isNull);
      final files = <String>{};
      for (final line in lines) {
        final clip = await pack.lookup(line, language);
        expect(clip, isNotNull, reason: line);
        expect(files.add(clip!.asset), isTrue);
        final bytes = await rootBundle.load(clip.asset);
        expect(bytes.lengthInBytes, greaterThan(3000));
        final levels = clip.levels;
        expect(levels, contains(1.0));
        // At 64 kb/s, each 30 ms window accounts for about 240 bytes.
        expect(bytes.lengthInBytes, closeTo(levels.length * 240, 1400));
      }
      expect(files, hasLength(82));
      for (final phrase in ['quiet', 'i need space']) {
        final turn = HazeTurn.interpret(phrase, language);
        expect(turn.silent, isTrue);
        expect(await pack.lookup(turn.localReply!, language), isNull);
      }
    });
  }

  test(
    'other languages, shortened pages and revised text miss the pack',
    () async {
      final line = PingoPage.turn.readAloud('en');
      expect(await pack.lookup(line, 'pt-BR'), isNull);
      expect(await pack.lookup(line, 'fr-FR'), isNull);
      expect(
        await pack.lookup(line.replaceFirst('Pingo', 'Teddy'), 'en'),
        isNull,
      );
      expect(await pack.lookup(PingoPage.turn.line.en, 'en'), isNull);
    },
  );
}
