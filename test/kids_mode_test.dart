import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'adult_helper.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/widgets/kids_mode.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final wake = <Uint8List>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    wake.clear();
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
          'dev.flutter.pigeon.wakelock_plus_platform_interface.WakelockPlusApi.toggle',
          (message) async {
            wake.add(Uint8List.sublistView(message!));
            return const StandardMessageCodec().encodeMessage(<Object?>[null]);
          },
        );
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> tap(WidgetTester tester, Finder target) async {
    await tester.ensureVisible(target);
    await tester.pump();
    await tester.tap(target);
    await settle(tester);
  }

  Future<RobotFaceCubit> setup(
    WidgetTester tester,
    Size size, {
    double scale = 1,
    bool pt = false,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final robot = RobotFaceCubit();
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
            child: const RobotFaceScreen(),
          ),
        ),
      ),
    );
    await settle(tester);
    await tap(tester, find.byIcon(Icons.child_care_rounded));
    return robot;
  }

  testWidgets(
    'songs are offered for one handoff and never exposed through a quiet play shelf',
    (tester) async {
      final robot = await setup(tester, const Size(820, 1180));
      await tap(tester, find.text(t.songs.allow));
      await tap(tester, find.text(t.family.start));
      expect(robot.offerSongs, isTrue);
      await tap(tester, find.text(t.songs.title));
      expect(find.text('Silent Night'), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      await tester.longPress(find.byIcon(Icons.lock_outline_rounded));
      await settle(tester);
      await solveGate(tester);
      await tap(tester, find.text(t.family.exit));
      await tap(tester, find.byIcon(Icons.child_care_rounded));
      await tap(tester, find.text(t.family.start));
      expect(robot.offerSongs, isFalse);
      expect(find.text(t.songs.title), findsNothing);
      await tap(tester, find.text(t.stories.title));
      expect(find.text(t.songs.title), findsNothing);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'a running timer is flagged before handoff and Cancel leaves it alone',
    (tester) async {
      final robot = await setup(tester, const Size(820, 1180));
      expect(find.text(t.family.silentTimer), findsNothing);
      await tap(tester, find.text(t.cards.cancel));
      robot.startTimer(10);
      await settle(tester);
      await tap(tester, find.byIcon(Icons.child_care_rounded));
      expect(find.text(t.family.silentTimer), findsOneWidget);
      await tap(tester, find.text(t.cards.cancel));
      expect(robot.inKidsMode, isFalse);
      expect(robot.state.isTimerRunning, isTrue);
      expect(wake, isEmpty);
      robot.stopTimer();
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'wake follows the foreground, back is contained and exit takes two actions',
    (tester) async {
      final robot = await setup(tester, const Size(820, 1180));
      expect(robot.inKidsMode, isFalse);
      expect(find.text(t.family.touch), findsNothing);
      expect(wake, isEmpty);
      await tap(tester, find.text(t.family.start));
      expect(robot.inKidsMode, isTrue);
      expect(find.byType(KidsHome), findsOneWidget);
      expect(wake, hasLength(1));
      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(find.byType(KidsHome), findsOneWidget);
      await tap(tester, find.text(t.family.teddy));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(wake, hasLength(3));
      expect(wake[0], isNot(orderedEquals(wake[1])));
      expect(wake[2], orderedEquals(wake[0]));
      tester.view.physicalSize = const Size(1180, 820);
      await settle(tester);
      await tap(tester, find.text(t.family.hug));
      await tap(tester, find.byTooltip(t.board.open));
      await tap(tester, find.text('Stop'));
      await tester.pageBack();
      await settle(tester);
      expect(find.text(t.family.together), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      await tap(tester, find.text(t.stories.title));
      expect(find.text(t.game.play), findsNothing);
      await tester.pageBack();
      await settle(tester);
      await tap(tester, find.text(t.family.adults));
      expect(find.text(t.family.leave), findsNothing);
      for (final leave in [false, true]) {
        await tester.longPress(find.byIcon(Icons.lock_outline_rounded));
        await settle(tester);
        if (leave) await solveGate(tester);
        await tap(tester, find.text(leave ? t.family.exit : t.family.stay));
        expect(robot.inKidsMode, !leave);
      }
      expect(wake, hasLength(4));
      expect(wake.last, orderedEquals(wake[1]));
      expect(find.text(t.home.talk), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final (size, scale) in [
    (const Size(320, 568), 1.0),
    (const Size(390, 844), 2.0),
    (const Size(507, 1024), 1.5),
    (const Size(768, 1024), 1.0),
    (const Size(1194, 834), 1.0),
    (const Size(1366, 1024), 2.0),
  ]) {
    testWidgets('Portuguese handoff and quiet company at $size × $scale', (
      tester,
    ) async {
      final robot = await setup(tester, size, scale: scale, pt: true);
      await tap(tester, find.text(t.family.awake));
      await tap(tester, find.text(t.family.start));
      expect(wake, isEmpty);
      expect(robot.inKidsMode, isTrue);
      for (final label in [
        t.board.open,
        t.day.title,
        t.stories.title,
        t.family.teddy,
      ]) {
        expect(find.text(label), findsOneWidget);
        if (size.shortestSide >= 700 && scale == 1) {
          expect(find.text(label).hitTestable(), findsOneWidget);
        }
      }
      await tap(tester, find.text(t.family.teddy));
      await tap(tester, find.text(t.family.quiet));
      expect(find.text(t.family.together), findsOneWidget);
      await tester.pageBack();
      await settle(tester);
      await tester.longPress(find.byIcon(Icons.lock_outline_rounded));
      await settle(tester);
      await solveGate(tester);
      await tap(tester, find.text(t.family.exit));
      expect(wake, isEmpty);
      await tester.pumpWidget(const SizedBox());
    });
  }
}
