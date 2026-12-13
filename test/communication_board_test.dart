import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/board_card.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/services/board_card_store.dart';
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
    CommunicationBoard? board,
    bool kids = false,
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
    if (kids) {
      robot.beginKidsMode();
    } else if (board != null) {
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
          home: BlocProvider.value(
            value: robot,
            child: board ?? const RobotFaceScreen(),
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
    // Async editor saves start the return transition after the first frame.
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump();
  }

  for (final empty in [true, false]) {
    testWidgets('Kids mode can use cards without editing (empty: $empty)', (
      tester,
    ) async {
      final store = _Cards();
      if (!empty) {
        store.cards.add(
          const BoardCard(
            id: 'garden',
            label: 'Garden',
            phrase: 'Water the garden.',
            picture: BoardWord.outside,
            response: CardResponse.caring,
          ),
        );
      }
      await home(
        tester,
        kids: true,
        size: const Size(1180, 820),
        board: CommunicationBoard(openCards: () async => store),
      );
      await tap(tester, find.text(t.board.mine));
      expect(find.byTooltip(t.cards.manage), findsNothing);
      expect(find.text(t.cards.add), findsNothing);
      expect(find.text(t.cards.start), findsNothing);
      if (empty) {
        expect(find.text(t.family.empty), findsOneWidget);
      } else {
        await tap(tester, find.text('Garden'));
        expect(find.text('Water the garden.'), findsOneWidget);
      }
      expect(spoken, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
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

  testWidgets('add, speak, edit, cancel and confirm card removal', (
    tester,
  ) async {
    final store = _Cards();
    final robot = await home(
      tester,
      board: CommunicationBoard(
        openCards: () async => store,
        pickPhoto: () async => null,
      ),
    );
    final stop = tester.getCenter(find.text('Stop'));
    await tap(tester, find.text(t.board.mine));
    await tap(tester, find.text(t.cards.add));
    await tap(tester, find.text(t.cards.save));
    expect(find.text(t.cards.requiredLabel), findsOneWidget);
    await tap(tester, find.text(t.cards.photo));
    expect(find.text(t.cards.photoError), findsNothing);
    await tap(tester, find.text(t.cards.picture));
    await tap(tester, find.byTooltip('Outside'));
    await tester.enterText(find.byType(TextFormField).first, ' Park ');
    await tester.enterText(
      find.byType(TextFormField).last,
      'Let’s go to the park!',
    );
    await tap(tester, find.text(t.cards.happy));
    await tap(tester, find.text(t.cards.save));
    expect(store.cards.single.picture, BoardWord.outside);
    expect(store.cards.single.response, CardResponse.happy);
    expect(find.text('Let’s go to the park!'), findsOneWidget);
    expect(tester.getCenter(find.text('Stop')), stop);
    await tap(tester, find.text('Stop'));
    await tap(tester, find.text('Park'));
    expect(spoken, isEmpty);
    final firstSlot = tester.getCenter(find.text('Park'));
    expect(
      tester.widget<HazeFace>(find.byType(HazeFace)).state.reaction,
      CardResponse.happy.reaction,
    );
    await tap(tester, find.text(t.board.say));
    expect(spoken, ['Let’s go to the park!']);
    expect(robot.state.aiConsent, AiConsent.unknown);
    expect(robot.state.aiMessage, isEmpty);
    await tap(tester, find.byTooltip(t.cards.manage));
    expect(tester.getCenter(find.text('Park')), firstSlot);
    await tap(tester, find.text('Park'));
    await tester.enterText(find.byType(TextFormField).first, 'Playground');
    await tester.enterText(find.byType(TextFormField).last, '');
    await tap(tester, find.text(t.cards.save));
    expect(store.cards.single.phrase, 'Playground');
    await tap(tester, find.byTooltip(t.cards.manage));
    await tap(tester, find.text('Playground').last);
    await tap(tester, find.text(t.cards.delete));
    await tap(tester, find.text(t.cards.cancel));
    expect(store.cards, hasLength(1));
    await tap(tester, find.text(t.cards.delete));
    await tap(tester, find.widgetWithText(FilledButton, t.cards.delete));
    expect(store.cards, isEmpty);
    expect(find.text(t.board.placeholder), findsOneWidget);
    expect(find.text(t.cards.start), findsOneWidget);
    expect(spoken, hasLength(1));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('failed reads and photo imports leave other choices available', (
    tester,
  ) async {
    var attempts = 0;
    await home(
      tester,
      portuguese: true,
      board: CommunicationBoard(
        openCards: () async {
          if (++attempts == 1) throw const FormatException();
          return _Cards();
        },
        pickPhoto: () async => throw const FormatException(),
      ),
    );
    await tap(tester, find.text(t.board.mine));
    expect(find.text(t.cards.readError), findsOneWidget);
    await tap(tester, find.text('Ajuda'));
    expect(find.text('Preciso de ajuda.'), findsOneWidget);
    await tap(tester, find.text(t.cards.retry));
    await tap(tester, find.text(t.cards.add));
    await tester.enterText(find.byType(TextFormField).first, 'Vovó');
    await tap(tester, find.text(t.cards.photo));
    expect(find.text(t.cards.photoError), findsOneWidget);
    await tap(tester, find.text(t.cards.save));
    await tap(tester, find.text(t.board.say));
    expect(spoken, ['Vovó']);
    await tester.pumpWidget(const SizedBox());
  });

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
    testWidgets('Portuguese cards and editor at $size with text scale $scale', (
      tester,
    ) async {
      final store = _Cards();
      await home(
        tester,
        size: size,
        scale: scale,
        portuguese: true,
        board: CommunicationBoard(openCards: () async => store),
      );
      await tap(tester, find.text(t.board.mine));
      await tap(tester, find.text(t.cards.add));
      await tester.enterText(
        find.byType(TextFormField).first,
        'Fones de ouvido',
      );
      await tester.enterText(
        find.byType(TextFormField).last,
        'Quero os meus fones de ouvido.',
      );
      await tap(tester, find.text(t.cards.quiet));
      await tap(tester, find.text(t.cards.save));
      expect(store.cards.single.response, CardResponse.quiet);
      expect(find.text('Pare').hitTestable(), findsOneWidget);
      await tap(tester, find.text('Pare'));
      expect(find.text('Pare, por favor.'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });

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

class _Cards implements BoardCardStore {
  @override
  final List<BoardCard> cards = [];

  @override
  Future<void> delete(int index) async {
    cards.removeAt(index);
  }

  @override
  Future<void> save(
    BoardCard card, {
    int? editing,
    required int position,
    Uint8List? newPhoto,
  }) async {
    if (editing != null) cards.removeAt(editing);
    cards.insert(position, card);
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
