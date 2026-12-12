import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/models/feeling_story.dart';

void main() {
  for (final story in FeelingStory.values) {
    test('${story.name} has two illustrated feelings, both and unsure', () {
      final pictures = story.feelings.keys.map((f) => f.picture).nonNulls;
      expect(pictures.toSet(), hasLength(2));
      expect(pictures.map((p) => p.group), everyElement(BoardGroup.feelings));
      expect(
        story.feelings.keys,
        containsAll([StoryFeeling.both, StoryFeeling.unsure]),
      );
      expect(story.actions.toSet(), hasLength(2));
    });

    for (final locale in ['en-US', 'pt-BR']) {
      test('${story.name} has distinct lines for every branch in $locale', () {
        final lines = [
          story.title,
          story.opening,
          ...story.feelings.values,
          for (final action in story.actions) ...[action.label, action.ending],
        ];
        final translated = lines
            .map((line) => line.text(locale).trim())
            .toSet();
        expect(translated, hasLength(lines.length));
        expect(translated, isNot(contains('')));
        for (final line in lines) {
          expect(line.en, isNot(line.pt));
        }
      });
    }
  }
}
