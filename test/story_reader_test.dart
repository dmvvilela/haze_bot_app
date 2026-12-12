import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/feeling_story.dart';
import 'package:haze_bot_app/widgets/feelings_game_screen.dart';
import 'package:haze_bot_app/widgets/play_screen.dart';
import 'package:haze_bot_app/widgets/story_reader.dart';
import 'package:haze_bot_app/widgets/story_scene.dart';

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<void> tap(WidgetTester tester, String label) async {
  final finder = find.text(label);
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
  expect(tester.takeException(), isNull);
}

void main() {
  late RobotFaceCubit robot;
  final speech = <String>[];
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    speech.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
          call,
        ) async {
          if (call.method == 'getVoices') return [];
          if (call.method == 'speak') {
            final data = call.arguments;
            speech.add(data is String ? data : data['text'] as String);
          }
          return 1;
        });
  });

  Future<void> start(
    WidgetTester tester, {
    bool pt = false,
    bool home = false,
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    robot = RobotFaceCubit()..sounds.enabled = false;
    addTearDown(robot.close);
    await tester.pump();
    LocaleSettings.setLocaleSync(pt ? AppLocale.pt : AppLocale.en);
    if (pt) {
      robot.updateLanguage('pt-BR');
      robot.toggleTheme();
      robot.setGentleMotion(true);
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
          home: BlocProvider.value(
            value: robot,
            child: home ? const RobotFaceScreen() : const PlayScreen(),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  testWidgets('Home opens the shelf and keeps the classic game separate', (
    tester,
  ) async {
    await start(tester, home: true);
    await tap(tester, t.home.play);
    expect(find.text(t.stories.title), findsOneWidget);
    expect(robot.mood.pinned, isFalse);
    expect(find.byType(FeelingsGameScreen), findsNothing);
    await tap(tester, t.game.play);
    expect(find.byType(FeelingsGameScreen), findsOneWidget);
    expect(robot.mood.pinned, isTrue);
    await tester.pageBack();
    await settle(tester);
    expect(robot.mood.pinned, isFalse);
    await tap(tester, FeelingStory.blocks.title.en);
    await tap(tester, 'Stop');
    expect(find.byType(StoryReader), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final story in FeelingStory.values) {
    testWidgets(
      '${story.name} accepts every feeling and both endings without scoring',
      (tester) async {
        await start(tester);
        final original = robot.state.config.expression;
        await tap(tester, story.title.en);
        for (final entry in story.feelings.entries) {
          expect(find.text(story.opening.en), findsOneWidget);
          final pick = entry.key;
          final label =
              pick.picture?.text('en').label ??
              (pick == StoryFeeling.both ? t.stories.both : t.day.unsure);
          await tap(tester, label);
          expect(find.text(entry.value.en), findsOneWidget);
          expect(
            tester
                .widgetList<StoryScene>(find.byType(StoryScene))
                .singleWhere((s) => !s.thumbnail)
                .face
                .config
                .expression,
            pick.expression,
          );
          for (final action in story.actions) {
            await tap(tester, action.label.en);
            expect(find.text(action.ending.en), findsOneWidget);
            expect(
              tester.widget<StoryScene>(find.byType(StoryScene)).action,
              action,
            );
            if (action == story.actions.first) {
              await tap(tester, t.stories.different);
              expect(find.text(entry.value.en), findsOneWidget);
            } else {
              await tap(tester, t.stories.again);
            }
          }
        }
        expect(speech, isEmpty);
        expect(robot.state.config.expression, original);
        expect(robot.state.aiMessage, isEmpty);
        expect(robot.mood.pinned, isFalse);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets(
    'read-aloud is opt-in and a board break keeps the chosen feeling',
    (tester) async {
      await start(tester);
      const story = FeelingStory.drum;
      await tap(tester, story.title.en);
      expect(speech, isEmpty);
      await tap(tester, t.stories.listen);
      expect(speech.single, startsWith(story.opening.en));
      expect(speech.single, contains('Scared. Excited. Both. Not sure.'));
      await tap(tester, t.stories.both);
      expect(speech, hasLength(1));
      await tester.tap(find.byTooltip(t.board.open));
      await settle(tester);
      await tap(tester, 'No');
      await tester.pageBack();
      await settle(tester);
      expect(find.text(t.day.quiet), findsOneWidget);
      await tap(tester, t.day.resume);
      expect(find.text(story.feelings[StoryFeeling.both]!.en), findsOneWidget);
      await tap(tester, t.stories.listen);
      expect(speech.last, contains(StoryAction.meadow.label.en));
      await tap(tester, StoryAction.meadow.label.en);
      await tap(tester, t.stories.listen);
      expect(speech.last, StoryAction.meadow.ending.en);
      await tap(tester, t.stories.library);
      expect(find.byType(PlayScreen), findsOneWidget);
      await tap(tester, story.title.en);
      expect(find.text(story.opening.en), findsOneWidget);
      expect(speech, hasLength(3));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('system Back retraces a choice and Stop exits directly', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, FeelingStory.wings.title.en);
    await tap(tester, 'Happy');
    await tap(tester, StoryAction.close.label.en);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(t.stories.tryWhat), findsOneWidget);
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text(t.stories.feel), findsOneWidget);
    await tap(tester, t.day.unsure);
    await tap(tester, 'Stop');
    expect(find.byType(StoryReader), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  group('Small phone layout', () {
    // The default square test glyphs turn "Not sure" into two lines.
    // Measure button visibility with Flutter's bundled Android font.
    setUpAll(() async {
      final sdk = Platform.environment['FLUTTER_ROOT']!;
      final roboto = FontLoader('Roboto');
      for (final weight in ['Regular', 'Medium', 'Bold']) {
        final font = File(
          '$sdk/bin/cache/artifacts/material_fonts/Roboto-$weight.ttf',
        );
        roboto.addFont(
          font.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
      }
      await roboto.load();
    });

    for (final pt in [false, true]) {
      testWidgets(
        'four whole feeling buttons above the controls on a small phone (pt: $pt)',
        (tester) async {
          tester.view.padding = FakeViewPadding(top: 24, bottom: 24);
          await start(tester, pt: pt, size: const Size(320, 568));
          final language = robot.state.config.language;
          for (final story in FeelingStory.values) {
            await tap(tester, story.title.text(language));
            final viewport = tester.getRect(find.byType(SingleChildScrollView));
            for (final label in [
              for (final f in story.feelings.keys)
                if (f.picture != null) f.picture!.text(language).label,
              t.day.unsure,
              t.stories.both,
            ]) {
              final button = find.widgetWithText(OutlinedButton, label);
              final rect = tester.getRect(button);
              expect(rect.top, greaterThanOrEqualTo(viewport.top));
              expect(
                rect.bottom,
                lessThanOrEqualTo(viewport.bottom),
                reason: '${story.name} • $label',
              );
              expect(button.hitTestable(), findsOneWidget);
            }
            await tap(tester, pt ? 'Pare' : 'Stop');
          }
          await tester.pumpWidget(const SizedBox());
        },
      );
    }
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(320, 568), 2.0),
    (const Size(740, 360), 1.4),
    (const Size(768, 1024), 1.0),
  ]) {
    testWidgets('Portuguese light theme at $size × $scale', (tester) async {
      await start(tester, pt: true, size: size, scale: scale);
      const story = FeelingStory.drum;
      await tap(tester, story.title.pt);
      expect(find.text('Pare').hitTestable(), findsOneWidget);
      await tap(tester, t.day.unsure);
      await tap(tester, t.stories.listen);
      expect(speech.single, contains(StoryAction.earmuffs.label.pt));
      await tap(tester, StoryAction.earmuffs.label.pt);
      expect(find.text(StoryAction.earmuffs.ending.pt), findsOneWidget);
      await tap(tester, t.stories.library);
      expect(find.byType(StoryReader), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
