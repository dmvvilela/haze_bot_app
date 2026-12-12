import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/board_card.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/models/day_plan.dart';
import 'package:haze_bot_app/services/day_store.dart';

void main() {
  final today = DateTime(2026, 12, 12, 8);
  late Directory root;
  Future<DayStore> open([DateTime? day]) =>
      DayStore.open(directory: root, now: day ?? today);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('haze-day');
  });
  tearDown(() => root.delete(recursive: true));

  test(
    'a child can choose either step, take a break, come back and undo',
    () async {
      final store = await open();
      expect(store.plan.stage, DayStage.checkIn);
      final plan = store.plan.choose().start('bag');
      expect(plan.current, 'bag');
      expect(plan.next, 'shoes');
      await store.save(plan.pause());
      final paused = (await open()).plan;
      expect(paused.stage, DayStage.resting);
      expect(paused.finishStep().done, isEmpty);
      final one = paused.resume().finishStep();
      expect(one.done, ['bag']);
      expect(one.start('bag').current, isNull);
      final all = one.start('shoes').finishStep();
      expect(all.stage, DayStage.finished);
      expect(all.undo().current, 'shoes');
      await store.save(all);
      expect((await open()).plan.stage, DayStage.finished);
      final tomorrow = (await open(DateTime(2026, 12, 13))).plan;
      expect(tomorrow.steps, plan.steps);
      expect(tomorrow.done, isEmpty);
      expect(tomorrow.stage, DayStage.checkIn);
      expect(tomorrow.notes, isEmpty);
    },
  );

  test(
    'only explicitly saved notes survive, and expire after seven local dates',
    () async {
      final store = await open();
      final day = dayKey(today);
      expect(() => DayNote(feeling: BoardWord.no), throwsFormatException);
      await store.save(
        store.plan.note(
          day,
          DayNote(feeling: BoardWord.sad, helped: Support.time),
        ),
      );
      final next = await open(DateTime(2026, 12, 18, 23, 59));
      expect(next.plan.notes[day]!.feeling, BoardWord.sad);
      expect(next.plan.notes[day]!.helped, Support.time);
      await next.save(
        next.plan.note(next.plan.date, DayNote(helped: Support.quiet)),
      );
      final week = await open(DateTime(2026, 12, 19));
      expect(week.plan.notes.keys, [next.plan.date]);
      expect(week.plan.notes.values.single.feeling, isNull);
      await week.save(week.plan.note(next.plan.date, null));
      expect((await open(DateTime(2026, 12, 19))).plan.notes, isEmpty);
      expect(
        await File('${root.path}/day.json').readAsString(),
        isNot(contains('sad')),
      );
    },
  );

  test(
    'legacy cards get stable references through edits, reordering and deletion',
    () async {
      await File('${root.path}/cards.json').writeAsString(
        '[{"label":"Book","phrase":"Read with me","picture":"read","response":"happy"}]',
      );
      final store = await open();
      final id = store.cards.cards.single.id;
      expect(id, isNotEmpty);
      await store.save(store.plan.plan([id, 'bag']).start(id));
      const newCard = BoardCard(
        label: 'My story',
        phrase: 'Let’s read!',
        picture: BoardWord.read,
        response: CardResponse.quiet,
      );
      await store.cards.save(newCard, position: 0);
      await store.cards.save(newCard, editing: 1, position: 0);
      final reopened = await open();
      expect(reopened.cards.cards.first.id, id);
      expect(reopened.plan.current, id);
      expect(
        await File('${root.path}/day.json').readAsString(),
        isNot(contains('My story')),
      );
      await reopened.cards.delete(0);
      await reopened.refresh(today);
      expect(reopened.plan.current, isNull);
      expect(reopened.plan.pending, ['bag']);
      expect((await open()).plan.steps, ['bag']);
    },
  );

  test(
    'an interrupted update and a damaged file never replace prior data',
    () async {
      final store = await open();
      await store.save(store.plan.start('shoes'));
      final path = '${root.path}/day.json';
      await Directory('$path.tmp').create();
      await expectLater(
        store.save(store.plan.finishStep()),
        throwsA(isA<FileSystemException>()),
      );
      expect(store.plan.done, isEmpty);
      expect((await open()).plan.current, 'shoes');
      await File(path).writeAsString('[');
      await expectLater(open(), throwsFormatException);
      expect(await File(path).readAsString(), '[');
    },
  );
}
