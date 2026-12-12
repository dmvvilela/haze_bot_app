import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/services/haze_brain.dart';
import 'package:haze_bot_app/widgets/board_picture.dart';
import 'package:haze_bot_app/widgets/communication_board.dart';
import 'package:haze_bot_app/widgets/haze_face.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final spoken = <String>[];
  setUp(() {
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

  Future<RobotFaceCubit> home(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    bool portuguese = false,
    double scale = 1,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final robot = RobotFaceCubit()..startSecretInteractions();
    addTearDown(robot.close);
    await tester.pump();
    LocaleSettings.setLocaleSync(portuguese ? AppLocale.pt : AppLocale.en);
    if (portuguese) {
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
            child: const RobotFaceScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    return robot;
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pump();
    await tester.tap(finder);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('the board pictures stay recognizable without text', (
    tester,
  ) async {
    const key = Key('pictures');
    await tester.pumpWidget(
      const MaterialApp(
        home: Center(child: _PictureSheet(key: key)),
      ),
    );
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('goldens/board_pictures.png'),
    );
  });

  for (final pt in [false, true]) {
    testWidgets(
      'all board choices are silent, illustrated and local in ${pt ? "Portuguese" : "English"}',
      (tester) async {
        final robot = await home(tester, portuguese: pt);
        await tap(tester, find.text(t.board.open));
        final language = robot.state.config.language;
        expect(find.byType(CommunicationBoard), findsOneWidget);
        expect(find.text(t.board.placeholder), findsOneWidget);
        expect(find.byType(TextField), findsNothing);
        final core = BoardWord.values.where(
          (word) => word.group == BoardGroup.core,
        );
        final positions = {
          for (final word in core)
            word: tester.getCenter(find.text(word.text(language).label)),
        };
        for (final (group, name) in [
          (BoardGroup.feelings, t.board.feelings),
          (BoardGroup.needs, t.board.needs),
          (BoardGroup.activities, t.board.activities),
          (BoardGroup.core, t.board.activities),
        ]) {
          await tap(tester, find.text(name));
          for (final word in core) {
            final center = tester.getCenter(
              find.text(word.text(language).label),
            );
            // The route transition can leave a fractional pixel offset.
            expect((center - positions[word]!).distance, lessThan(1));
          }
          for (final word in BoardWord.values.where((w) => w.group == group)) {
            final copy = word.text(language);
            await tap(tester, find.text(copy.label));
            expect(find.text(copy.phrase), findsOneWidget);
            expect(find.text(copy.reply), findsOneWidget);
            final face = tester.widget<HazeFace>(find.byType(HazeFace));
            expect(face.state.reaction, word.reaction);
            expect(face.state.config.gentleMotion, pt);
            expect(tester.takeException(), isNull);
          }
        }
        await tester.pump(const Duration(seconds: 50));
        final phrase = BoardWord.stop.text(language).phrase;
        expect(find.text(phrase), findsOneWidget);
        expect(spoken, isEmpty);
        expect(robot.state.aiMessage, isEmpty);
        expect(robot.state.aiConsent, AiConsent.unknown);
        expect(robot.state.brainStatus, BrainStatus.idle);
        await tap(tester, find.text(t.board.say));
        expect(spoken, [phrase]);
        await tap(tester, find.byTooltip(t.board.clear));
        expect(find.text(phrase), findsNothing);
        expect(find.text(t.board.placeholder), findsOneWidget);
        await tester.pageBack();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump();
        expect(find.byType(CommunicationBoard), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  testWidgets('Talk keeps a draft and board selections clear when closed', (
    tester,
  ) async {
    await home(tester);
    await tap(tester, find.text(t.home.talk));
    await tester.enterText(find.byType(TextField), 'Unsent draft');
    await tap(tester, find.byTooltip(t.board.open));
    await tap(tester, find.text('Help'));
    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Unsent draft'), findsOneWidget);
    await tap(tester, find.byTooltip(t.board.open));
    expect(find.text(t.board.placeholder), findsOneWidget);
    expect(find.text('I need help.'), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(844, 390), 1.0),
    (const Size(390, 844), 2.0),
    (const Size(768, 1024), 1.0),
  ]) {
    testWidgets('Portuguese board at $size with text scale $scale', (
      tester,
    ) async {
      await home(tester, size: size, scale: scale, portuguese: true);
      await tap(tester, find.text(t.board.open));
      await tap(tester, find.text(t.board.needs));
      await tap(tester, find.text('Banheiro'));
      expect(
        find.text('Preciso ir ao banheiro.').hitTestable(),
        findsOneWidget,
      );
      expect(find.text('Pare').hitTestable(), findsOneWidget);
      await tap(tester, find.text('Pare'));
      expect(find.text('Pare, por favor.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }
}

class _PictureSheet extends StatelessWidget {
  const _PictureSheet({super.key});

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: ColoredBox(
      color: const Color(0xff17212c),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final group in BoardGroup.values)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final word in BoardWord.values.where(
                  (word) => word.group == group,
                ))
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: CustomPaint(
                      size: const Size.square(90),
                      painter: BoardPicture(word),
                    ),
                  ),
              ],
            ),
        ],
      ),
    ),
  );
}
