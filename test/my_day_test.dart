import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/models/board_card.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/models/day_plan.dart';
import 'package:haze_bot_app/services/board_card_store.dart';
import 'package:haze_bot_app/services/day_store.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/widgets/communication_board.dart';
import 'package:haze_bot_app/widgets/day_picture.dart';
import 'package:haze_bot_app/widgets/day_scene.dart';
import 'package:haze_bot_app/widgets/haze_face.dart';
import 'package:haze_bot_app/widgets/my_day.dart';

class _DayVoice extends RobotVoiceService {
  final words = <(String, String)>[];
  final samples = <String>[];
  bool available = true;
  bool hold = false;
  Completer<bool>? playback;

  @override
  Future<bool> playRecordedLine(String text, String language) async {
    words.add((text, language));
    if (!hold) return available;
    playback = Completer<bool>();
    return playback!.future;
  }

  @override
  Future<void> playChatSample(String asset) async {
    samples.add(asset);
  }

  @override
  Future<void> stopPlayback() async {
    playback?.complete(true);
    playback = null;
  }
}

class _Cards implements BoardCardStore {
  @override
  final List<BoardCard> cards = [
    const BoardCard(
      id: 'garden',
      label: 'Garden',
      phrase: 'Let’s water the garden.',
      picture: BoardWord.outside,
      response: CardResponse.caring,
    ),
  ];

  @override
  Future<void> delete(int index) async => cards.removeAt(index);
  @override
  Future<void> save(
    BoardCard card, {
    int? editing,
    required int position,
    Uint8List? newPhoto,
  }) async => throw UnimplementedError();
}

class _Day implements DayStore {
  @override
  final cards = _Cards();
  @override
  DayPlan plan = DayPlan.initial(DateTime.now());
  bool fail = false;
  @override
  Future<void> refresh(DateTime now) async {
    final ids = {
      for (final t in DayTask.values) t.name,
      for (final c in cards.cards) c.id,
    };
    plan = plan.forDay(now).plan(plan.steps.where(ids.contains));
  }

  @override
  Future<void> save(DayPlan updated) async {
    if (fail) throw StateError('storage');
    plan = updated;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Day day;
  late RobotFaceCubit robot;
  final spoken = <String>[];
  setUp(() {
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    day = _Day();
    spoken.clear();
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          call,
        ) async {
          if (call.method == 'getVoices') return [];
          if (call.method == 'speak') {
            final data = call.arguments;
            spoken.add(data is String ? data : data['text'] as String);
          }
          return 1;
        });
  });

  Future<void> start(
    WidgetTester tester, {
    bool pt = false,
    double scale = 1,
    Size size = const Size(390, 844),
    bool failRead = false,
    bool kids = false,
    _DayVoice? voice,
    bool cues = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    robot = RobotFaceCubit(voice: voice ?? (_DayVoice()..available = false))
      ..startSecretInteractions();
    addTearDown(robot.close);
    await tester.pump();
    LocaleSettings.setLocaleSync(pt ? AppLocale.pt : AppLocale.en);
    if (pt) {
      robot.updateLanguage('pt-BR');
      robot.toggleTheme();
      robot.setGentleMotion(true);
    }
    robot.setPlaySounds(cues);
    if (kids) {
      robot.beginKidsMode();
    } else {
      robot.enterBoard();
    }
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.push<void>(
                context,
                MaterialPageRoute(
                  builder: (_) => BlocProvider.value(
                    value: robot,
                    child: MyDay(
                      openStore: () async {
                        if (failRead) {
                          failRead = false;
                          throw const FormatException();
                        }
                        return day;
                      },
                    ),
                  ),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tap(tester, find.text('Open'));
  }

  testWidgets(
    'play reads the exact Haze caption, separate from a step or a card',
    (tester) async {
      final voice = _DayVoice();
      await start(tester, pt: true, voice: voice);
      final copy = t.day;
      await tap(tester, find.byTooltip(copy.readDemo));
      await tap(tester, find.text('Sono'));
      await tap(tester, find.byTooltip(copy.readDemo));
      await tap(tester, find.text(copy.shoes));
      await tap(tester, find.byTooltip(copy.readStep));
      await tap(tester, find.text(copy.watch));
      expect(voice.samples, isEmpty);
      expect(voice.words, [(copy.prompt, 'pt-BR'), (copy.restOffer, 'pt-BR')]);
      expect(spoken, [copy.shoes]);
      await tap(tester, find.byTooltip(copy.readDemo));
      expect(voice.words.last, (copy.shoesTry, 'pt-BR'));
      await tap(tester, find.text('Pausa'));
      expect(find.byTooltip(copy.readDemo), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('opted-in reactions only follow choices and successful saves', (
    tester,
  ) async {
    final voice = _DayVoice();
    await start(tester, voice: voice, cues: true);
    expect(voice.samples, isEmpty);
    await tap(tester, find.text('Sad'));
    expect(voice.samples.single, endsWith('caring_1.wav'));
    await tap(tester, find.text(t.day.shoes));
    await tap(tester, find.text(t.day.watch));
    expect(voice.words.single, (t.day.shoesTry, 'en-US'));
    await tap(tester, find.text(t.day.continueDemo));
    expect(voice.words.last, (t.day.shoesEnd, 'en-US'));
    await tap(tester, find.text(t.day.done));
    expect(voice.samples.last, endsWith('proud_1.wav'));
    await tap(tester, find.text(t.day.bag));
    day.fail = true;
    await tap(tester, find.text(t.day.done));
    expect(voice.words, hasLength(2));
    day.fail = false;
    await tester.pump(const Duration(seconds: 6));
    await tap(tester, find.text(t.day.done));
    await tester.pump(const Duration(seconds: 8));
    expect(voice.words, hasLength(3));
    expect(voice.words.last, (t.day.bagWin, 'en-US'));
    expect(voice.samples, hasLength(2));
    expect(spoken, isEmpty);
    expect(robot.state.aiMessage, isEmpty);
    expect(day.plan.notes, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'skip, break, muted and missing cues never trigger fallback speech',
    (tester) async {
      final voice = _DayVoice()..available = false;
      await start(tester, voice: voice, cues: true);
      await tap(tester, find.text(t.day.skip));
      await tap(tester, find.text(t.day.shoes));
      await tap(tester, find.text(t.day.watch));
      expect(voice.words, hasLength(1));
      expect(spoken, isEmpty);
      robot.toggleSound();
      await tap(tester, find.text(t.day.continueDemo));
      await tap(tester, find.text('Break'));
      await tester.pump(const Duration(seconds: 30));
      expect(voice.samples, isEmpty);
      expect(voice.words, hasLength(1));
      expect(spoken, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a playing demo yields to stop, mute, a break and the board', (
    tester,
  ) async {
    final voice = _DayVoice()..hold = true;
    day.plan = day.plan.plan(['teeth']).start('teeth');
    await start(tester, voice: voice, cues: true);
    await tap(tester, find.text(t.day.watch));
    expect(voice.playback, isNotNull);
    await tap(tester, find.byTooltip(t.board.stopVoice));
    expect(voice.playback, isNull);
    await tap(tester, find.text(t.day.continueDemo));
    expect(voice.playback, isNotNull);
    robot.setPlaySounds(false);
    await settle(tester);
    expect(voice.playback, isNull);
    await tap(tester, find.byTooltip(t.day.readDemo));
    expect(voice.playback, isNotNull);
    await tap(tester, find.text('Break'));
    expect(voice.playback, isNull);
    await tap(tester, find.text(t.day.resume));
    await tap(tester, find.byTooltip(t.day.readDemo));
    expect(voice.playback, isNotNull);
    await tap(tester, find.text('Help'));
    expect(voice.playback, isNull);
    expect(spoken, isEmpty);
    await tap(tester, find.text(t.board.say));
    expect(spoken, [t.day.teethHelp]);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('a visit can have sound without changing family preferences', (
    tester,
  ) async {
    final voice = _DayVoice();
    await start(tester, voice: voice);
    await tap(tester, find.byTooltip(t.day.unmute));
    await tap(tester, find.text(t.day.unsure));
    expect(voice.samples.single, endsWith('curious_1.wav'));
    expect(robot.state.config.playSounds, isFalse);
    await tap(tester, find.byTooltip(t.day.mute));
    await tap(tester, find.text(t.day.shoes));
    await tap(tester, find.text(t.day.watch));
    expect(voice.words, isEmpty);
    expect(voice.samples, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('Kids mode keeps the family plan and journal private', (
    tester,
  ) async {
    await start(tester, kids: true, size: const Size(1180, 820));
    expect(find.byTooltip(t.day.family), findsNothing);
    expect(find.byTooltip(t.day.unmute), findsNothing);
    await tap(tester, find.text('Sad'));
    expect(find.text(t.day.share), findsNothing);
    await tap(tester, find.text(t.day.shoes));
    await tap(tester, find.text(t.day.watch));
    expect(find.text(t.day.continueDemo), findsOneWidget);
    expect(day.plan.notes, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'skipping, declining and leaving never complete a task or share feelings',
    (tester) async {
      await start(tester);
      await tap(tester, find.text(t.day.skip));
      await tap(tester, find.text(t.day.bag));
      expect(day.plan.current, 'bag');
      await tap(tester, find.text(t.day.switchStep));
      await tap(tester, find.text(t.day.shoes));
      await tap(tester, find.text('Help'));
      expect(find.text(t.day.shoesHelp), findsOneWidget);
      expect(spoken, isEmpty);
      await tap(tester, find.text(t.board.say));
      expect(spoken, [t.day.shoesHelp]);
      await tap(tester, find.text('No'));
      await tester.pageBack();
      await settle(tester);
      expect(day.plan.stage, DayStage.resting);
      expect(day.plan.done, isEmpty);
      expect(find.text(t.day.quiet), findsOneWidget);
      await tap(tester, find.text(t.day.resume));
      expect(day.plan.current, 'shoes');
      await tap(tester, find.text('Help'));
      await tap(tester, find.text(t.board.say));
      expect(spoken, [t.day.shoesHelp, t.day.shoesHelp]);
      await tester.pageBack();
      await settle(tester);
      await tap(tester, find.text('Stop'));
      expect(find.byType(MyDay), findsNothing);
      expect(day.plan.done, isEmpty);
      expect(day.plan.notes, isEmpty);
      expect(robot.state.aiMessage, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('check-ins stay private until confirmed and can be deleted', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Sad'));
    expect(
      tester.widget<HazeFace>(find.byType(HazeFace)).state.reaction,
      HazeReaction.caring,
    );
    expect(day.plan.notes, isEmpty);
    await tap(tester, find.text(t.day.share));
    expect(find.text(t.day.privateNote), findsOneWidget);
    await tap(tester, find.text(t.cards.cancel));
    expect(day.plan.notes, isEmpty);
    await tap(tester, find.text(t.day.share));
    await tap(tester, find.text(t.day.save));
    expect(day.plan.notes.values.single.feeling, BoardWord.sad);
    await tap(tester, find.text(t.day.bag));
    await tap(tester, find.text(t.day.done));
    expect(find.text(t.day.bagWin), findsOneWidget);
    await tap(tester, find.text(t.day.shoes));
    await tap(tester, find.text(t.day.done));
    expect(day.plan.stage, DayStage.finished);
    await tap(tester, find.text(t.day.time));
    expect(day.plan.notes.values.single.helped, isNull);
    await tap(tester, find.text(t.day.share));
    expect(find.text(t.day.replace), findsOneWidget);
    await tap(tester, find.text(t.day.save));
    expect(day.plan.notes.values.single.helped, Support.time);
    await tap(tester, find.byTooltip(t.day.family));
    await tap(tester, find.text(t.day.week));
    expect(find.text('I feel sad.'), findsOneWidget);
    await tap(tester, find.byTooltip(t.day.remove));
    await tap(tester, find.text(t.day.remove));
    expect(day.plan.notes, isEmpty);
    expect(find.text(t.day.noNotes), findsOneWidget);
    expect(spoken, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a family can edit a routine and use its own card without changing the board',
    (tester) async {
      await start(tester);
      await tap(tester, find.byTooltip(t.day.family));
      await tap(tester, find.text(t.day.edit));
      await tap(tester, find.text(t.day.bag));
      await tap(tester, find.text('Garden'));
      await tap(tester, find.text(t.day.savePlan));
      expect(day.plan.steps, ['shoes', 'garden']);
      await tap(tester, find.text(t.day.unsure));
      expect(find.text(t.day.unsureReply), findsOneWidget);
      await tap(tester, find.text('Garden'));
      expect(find.byType(DayScene), findsNothing);
      expect(find.text(t.day.watch), findsNothing);
      await tap(tester, find.text(t.day.done));
      expect(day.plan.done, ['garden']);
      expect(day.plan.notes, isEmpty);
      await tap(tester, find.text(t.day.undo));
      expect(day.plan.current, 'garden');
      expect(day.cards.cards.single.label, 'Garden');
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a step is read only on request, with no conversation or note', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, find.text('Sleepy'));
    expect(find.text(t.day.restOffer), findsOneWidget);
    await tap(tester, find.text(t.day.shoes));
    expect(spoken, isEmpty);
    await tap(tester, find.byTooltip(t.day.readStep));
    expect(spoken, [t.day.shoes]);
    await tap(tester, find.text('Break'));
    await tap(tester, find.text(t.day.resume));
    expect(spoken, hasLength(1));
    expect(robot.state.aiMessage, isEmpty);
    expect(day.plan.notes, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'deleting the active photo card on the board removes the step on return',
    (tester) async {
      day.plan = day.plan.plan(['garden', 'bag']).start('garden');
      await start(tester);
      expect(find.text('Garden'), findsOneWidget);
      await tap(tester, find.byTooltip(t.board.open));
      await tap(tester, find.text(t.board.mine));
      await tap(tester, find.byTooltip(t.cards.manage));
      await tap(tester, find.text('Garden'));
      await tap(tester, find.text(t.cards.delete));
      await tap(tester, find.widgetWithText(FilledButton, t.cards.delete));
      await tester.pageBack();
      await settle(tester);
      expect(tester.takeException(), isNull);
      expect(find.text('Garden'), findsNothing);
      expect(day.plan.steps, ['bag']);
      expect(day.plan.done, isEmpty);
      expect(find.text(t.day.bag), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a mid-step check-in acknowledges the child and keeps their place',
    (tester) async {
      day.plan = day.plan.start('shoes');
      await start(tester);
      await tap(tester, find.text(t.day.check));
      await tap(tester, find.text('Angry'));
      expect(find.text(BoardWord.angry.text('en').reply), findsOneWidget);
      expect(day.plan.current, 'shoes');
      expect(day.plan.notes, isEmpty);
      await tap(tester, find.text('Break'));
      await tap(tester, find.text(t.day.resume));
      expect(find.text(t.day.sideBySide), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final task in DayTask.values) {
    testWidgets(
      '${task.name} is optional, waits for taps and replays without recording a task',
      (tester) async {
        day.plan = day.plan.plan([task.name]).start(task.name);
        await start(tester);
        final copy = t.day;
        final scene = find.byType(DayScene);
        expect(tester.widget<DayScene>(scene).task, task);
        final before = day.plan;
        await tap(tester, find.text(copy.watch));
        await tester.pump(const Duration(seconds: 10));
        expect(find.text(task.demonstration(DemoBeat.trying)), findsOneWidget);
        expect(tester.widget<DayScene>(scene).beat, DemoBeat.trying);
        await tap(tester, find.text(copy.continueDemo));
        await tester.pump(const Duration(seconds: 10));
        expect(find.text(task.demonstration(DemoBeat.finish)), findsOneWidget);
        await tap(tester, find.text(copy.replayDemo));
        expect(find.text(task.demonstration(DemoBeat.trying)), findsOneWidget);
        expect(day.plan, same(before));
        expect(day.plan.done, isEmpty);
        expect(day.plan.notes, isEmpty);
        expect(robot.state.aiMessage, isEmpty);
        expect(spoken, isEmpty);
        await tap(tester, find.text(copy.done));
        expect(day.plan.done, [task.name]);
        await tap(tester, find.text(copy.undo));
        expect(day.plan.done, isEmpty);
        expect(find.text(copy.watch), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('Haze can ask for help without speaking for the child', (
    tester,
  ) async {
    day.plan = day.plan.start('shoes');
    await start(tester);
    final copy = t.day;
    await tap(tester, find.text(copy.watch));
    expect(spoken, isEmpty);
    await tap(tester, find.byTooltip(copy.readDemo));
    expect(spoken, [copy.shoesTry]);
    await tap(tester, find.text('Help'));
    expect(find.text(copy.shoesHelp), findsOneWidget);
    expect(spoken, [copy.shoesTry]);
    await tap(tester, find.text(t.board.say));
    expect(spoken, [copy.shoesTry, copy.shoesHelp]);
    await tester.pageBack();
    await settle(tester);
    expect(find.text(copy.continueDemo), findsOneWidget);
    await tap(tester, find.text('Break'));
    expect(tester.widget<DayScene>(find.byType(DayScene)).task, isNull);
    await tester.pump(const Duration(seconds: 30));
    expect(find.text(copy.quiet), findsOneWidget);
    expect(day.plan.current, 'shoes');
    expect(day.plan.paused, isTrue);
    await tap(tester, find.text(copy.resume));
    expect(find.text(copy.watch), findsOneWidget);
    await tap(tester, find.text(copy.watch));
    await tap(tester, find.text(copy.switchStep));
    await tap(tester, find.text(copy.bag));
    expect(find.text(copy.watch), findsOneWidget);
    expect(find.text(copy.shoesTry), findsNothing);
    expect(day.plan.done, isEmpty);
    expect(spoken, hasLength(2));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'a check-in replaces the demonstration and a stop never marks it done',
    (tester) async {
      day.plan = day.plan.start('bag');
      await start(tester);
      final copy = t.day;
      await tap(tester, find.text(copy.watch));
      await tap(tester, find.text(copy.check));
      await tap(tester, find.text('Sad'));
      expect(find.text(BoardWord.sad.text('en').reply), findsOneWidget);
      expect(find.text(copy.watch), findsOneWidget);
      await tap(tester, find.text(copy.watch));
      await tap(tester, find.text('Stop'));
      expect(find.byType(MyDay), findsNothing);
      expect(day.plan.current, 'bag');
      expect(day.plan.done, isEmpty);
      expect(day.plan.notes, isEmpty);
      expect(spoken, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('storage errors allow retry without inventing progress', (
    tester,
  ) async {
    await start(tester, failRead: true);
    expect(find.text(t.day.readError), findsOneWidget);
    await tap(tester, find.text(t.cards.retry));
    await tap(tester, find.text(t.day.skip));
    await tap(tester, find.text(t.day.bag));
    day.fail = true;
    await tap(tester, find.text(t.day.done));
    expect(day.plan.done, isEmpty);
    expect(find.text(t.day.writeError), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(844, 390), 1.0),
    (const Size(390, 844), 2.0),
    (const Size(768, 1024), 1.0),
  ]) {
    testWidgets(
      'Portuguese check-in, task, pause and board at $size × $scale',
      (tester) async {
        await start(tester, pt: true, size: size, scale: scale);
        expect(find.text(t.day.skip).hitTestable(), findsOneWidget);
        expect(find.text(t.day.unsure).hitTestable(), findsOneWidget);
        await tap(tester, find.text('Feliz'));
        await tap(tester, find.text(t.day.shoes));
        expect(find.text('Pare').hitTestable(), findsOneWidget);
        await tap(tester, find.text(t.day.watch));
        expect(find.text(t.day.shoesTry), findsOneWidget);
        expect(find.text('Pare').hitTestable(), findsOneWidget);
        await tap(tester, find.text(t.day.continueDemo));
        expect(find.text(t.day.shoesEnd), findsOneWidget);
        expect(day.plan.done, isEmpty);
        await tap(tester, find.text('Pausa'));
        expect(day.plan.stage, DayStage.resting);
        await tap(tester, find.text(t.day.resume));
        await tap(tester, find.byTooltip(t.board.open));
        expect(find.byType(CommunicationBoard), findsOneWidget);
        await tester.pageBack();
        await settle(tester);
        expect(day.plan.current, 'shoes');
        expect(spoken, isEmpty);
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}
