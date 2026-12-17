import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/haze_world.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/widgets/haze_world.dart';
import 'package:haze_bot_app/widgets/kids_mode.dart';
import 'package:haze_bot_app/widgets/world_friends.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Voice extends RobotVoiceService {
  final hums = <String>[];
  int audioLoads = 0;
  @override
  Future<bool> get playbackReady async {
    audioLoads++;
    return false;
  }

  @override
  Future<void> playChatSample(String asset) async => hums.add(asset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => call.method == 'getVoices' ? [] : 1,
        );
  });
  Future<RobotFaceCubit> setup(
    WidgetTester tester,
    Size size, {
    bool kids = false,
    bool reduced = false,
    bool gentle = false,
    _Voice? voice,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    final robot = RobotFaceCubit(voice: voice);
    addTearDown(robot.close);
    await tester.pump();
    LocaleSettings.setLocaleSync(kids ? AppLocale.pt : AppLocale.en);
    if (kids) {
      robot.updateLanguage('pt-BR');
      robot.beginKidsMode();
    }
    if (gentle) robot.setGentleMotion(true);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              disableAnimations: reduced,
              textScaler: TextScaler.linear(kids ? 2 : 1),
            ),
            child: child!,
          ),
          home: BlocProvider.value(
            value: robot,
            child: kids ? const KidsHome() : const RobotFaceScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    return robot;
  }

  Future<void> enter(WidgetTester tester) async {
    final entry = find.byIcon(Icons.landscape_rounded);
    await tester.ensureVisible(entry);
    await tester.tap(entry);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(WorldScreen), findsOneWidget);
  }

  WorldLife life(WidgetTester tester) =>
      tester.widget<WorldFriends>(find.byType(WorldFriends)).life;

  testWidgets(
    'home is the face, the ball follows a drag, pause and background freeze it',
    (tester) async {
      final voice = _Voice();
      final robot = await setup(tester, const Size(390, 844), voice: voice);
      expect(find.byType(WorldScreen), findsNothing);
      robot.setPlaySounds(true);
      await enter(tester);
      final state = life(tester);
      for (var i = 0; i < 35; i++) {
        await tester.pump(const Duration(milliseconds: 90));
      }
      expect(state.moment, WorldMoment.fetch);
      expect(voice.hums, isEmpty);
      final ball = find.bySemanticsLabel(t.world.toss);
      final drag = await tester.startGesture(tester.getCenter(ball));
      await drag.moveBy(const Offset(0, -30));
      await tester.pump();
      await drag.moveBy(const Offset(-40, -90));
      await tester.pump();
      expect(state.held, isTrue);
      expect(state.ball.dy, lessThan(state.layout.floor - 90));
      await drag.up();
      await tester.pump();
      expect(state.held, isFalse);
      await tester.tap(find.byTooltip(t.world.pause));
      await tester.pump();
      final at = state.time;
      await tester.pump(const Duration(minutes: 2));
      expect(state.time, at);
      expect(find.bySemanticsLabel(t.world.toss), findsNothing);
      await tester.tap(find.byTooltip(t.world.resume));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(state.time, greaterThan(at));
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      final before = state.time;
      await tester.pump(const Duration(seconds: 60));
      expect(state.time, before);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.tap(find.bySemanticsLabel(t.family.hug));
      await tester.pump();
      expect(state.moment, WorldMoment.hug);
      expect(voice.hums, hasLength(1));
      tester.view.physicalSize = const Size(844, 390);
      await tester.pump();
      await tester.tapAt(state.layout.face * state.layout.scale);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(WorldScreen), findsNothing);
      expect(find.text(t.home.talk), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );

  for (final (size, reduced) in [
    (const Size(320, 568), true),
    (const Size(1194, 834), false),
  ]) {
    testWidgets(
      'Kids mode in Portuguese at $size keeps a quiet still garden and contains Back',
      (tester) async {
        final voice = _Voice();
        final robot = await setup(
          tester,
          size,
          kids: true,
          reduced: reduced,
          gentle: !reduced,
          voice: voice,
        );
        await enter(tester);
        final state = life(tester);
        expect(state.still, isTrue);
        expect(find.byTooltip(t.world.pause), findsNothing);
        expect(find.byTooltip(t.world.kids), findsOneWidget);
        expect(find.byTooltip(t.world.playMusic), findsNothing);
        expect(find.byTooltip(t.world.playEffects), findsNothing);
        for (final (label, moment) in [
          (t.world.pingo, WorldMoment.fetch),
          (t.world.butterfly, WorldMoment.butterfly),
          (t.world.duck, WorldMoment.duck),
          (t.world.nap, WorldMoment.nap),
          (t.world.fish, WorldMoment.fishing),
          (t.world.blocks, WorldMoment.blocks),
          (t.family.hug, WorldMoment.hug),
        ]) {
          await tester.tap(find.bySemanticsLabel(label));
          await tester.pump();
          expect(state.moment, moment);
        }
        final initial = find
            .bySemanticsLabel(t.world.night)
            .evaluate()
            .isNotEmpty;
        await tester.tap(
          find.bySemanticsLabel(initial ? t.world.night : t.world.day),
        );
        await tester.pump();
        expect(
          find.bySemanticsLabel(initial ? t.world.day : t.world.night),
          findsOneWidget,
        );
        await tester.pump(const Duration(minutes: 3));
        expect(state.time, 0);
        expect(voice.hums, isEmpty);
        expect(voice.audioLoads, 0);
        await tester.binding.handlePopRoute();
        await tester.pump();
        expect(robot.inKidsMode, isTrue);
        expect(find.byType(KidsHome), findsOneWidget);
        expect(find.text(t.home.talk), findsNothing);
        await tester.pumpWidget(const SizedBox());
      },
    );
  }

  for (final (size, reduced) in [
    (const Size(320, 568), false),
    (const Size(1194, 834), false),
    (const Size(834, 1194), true),
  ]) {
    testWidgets('Teddy follows the finger between friends at $size', (
      tester,
    ) async {
      await setup(tester, size, kids: true, reduced: reduced);
      await enter(tester);
      final state = life(tester);
      final l = state.layout;
      final teddy = find.bySemanticsLabel(t.family.hug);
      Future<TestGesture> carryTo(Offset destination) async {
        final drag = await tester.startGesture(tester.getCenter(teddy));
        await drag.moveTo(destination * l.scale);
        await tester.pump();
        expect(state.carrying, isTrue);
        expect((state.bear - destination).distance, lessThan(.01));
        return drag;
      }

      for (final (destination, choice) in [
        (l.swing, WorldMoment.ride),
        (l.dog - const Offset(0, 35), WorldMoment.chase),
        (l.face, WorldMoment.hug),
      ]) {
        final drag = await carryTo(destination);
        expect(state.destination, choice);
        await drag.up();
        await tester.pump();
        expect(state.carrying, isFalse);
        expect(state.moment, choice);
        for (int i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 90));
        }
      }
      final drag = await carryTo(l.swing);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(state.carrying, isFalse);
      await drag.up();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(state.moment, WorldMoment.watch);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('Teddy offers both drag destinations as screen reader actions', (
    tester,
  ) async {
    await setup(tester, const Size(834, 1194), kids: true, gentle: true);
    await enter(tester);
    final state = life(tester);
    for (final (label, choice) in [
      (t.world.swing, WorldMoment.ride),
      (t.world.shareTeddy, WorldMoment.chase),
    ]) {
      final node = tester.getSemantics(find.bySemanticsLabel(t.family.hug));
      final action = CustomSemanticsAction.getIdentifier(
        CustomSemanticsAction(label: label),
      );
      node.owner!.performAction(node.id, SemanticsAction.customAction, action);
      await tester.pump();
      expect(state.moment, choice);
      expect(state.carrying, isFalse);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('music and effects can be tried separately and reset on exit', (
    tester,
  ) async {
    final voice = _Voice();
    final robot = await setup(tester, const Size(320, 568), voice: voice);
    await enter(tester);
    Future<void> press(String tooltip) async {
      await tester.tap(find.byTooltip(tooltip));
      await tester.pump();
    }

    expect(voice.audioLoads, 0);
    await press(t.world.playMusic);
    expect(voice.audioLoads, 1);
    await tester.tap(find.bySemanticsLabel(t.family.hug));
    await tester.pump();
    expect(voice.hums, isEmpty);
    await press(t.world.playEffects);
    expect(voice.hums, hasLength(1));
    expect(find.byTooltip(t.world.muteMusic), findsOneWidget);
    expect(robot.state.config.worldMusic, isFalse);
    expect(robot.state.config.playSounds, isFalse);
    await press(t.world.muteEffects);
    await press(t.world.home);
    await tester.pump(const Duration(seconds: 1));
    await enter(tester);
    expect(find.byTooltip(t.world.playMusic), findsOneWidget);
    expect(find.byTooltip(t.world.playEffects), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'the handoff can allow only music and master mute takes priority',
    (tester) async {
      final voice = _Voice();
      final robot = await setup(
        tester,
        const Size(844, 390),
        voice: voice,
        kids: true,
        gentle: true,
      );
      robot.setWorldMusic(true);
      await enter(tester);
      expect(voice.audioLoads, 1);
      expect(find.byTooltip(t.world.muteMusic), findsOneWidget);
      expect(find.byTooltip(t.world.playEffects), findsNothing);
      await tester.tap(find.byTooltip(t.world.muteMusic));
      await tester.pump();
      expect(robot.state.config.worldMusic, isTrue);
      robot.toggleSound();
      await tester.pump();
      await tester.pump();
      expect(find.byTooltip(t.world.playMusic), findsNothing);
      expect(find.byTooltip(t.world.muteMusic), findsNothing);
      await tester.tap(find.bySemanticsLabel(t.family.hug));
      await tester.pump();
      expect(voice.hums, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('a running timer or an open chat keeps the home controls', (
    tester,
  ) async {
    final robot = await setup(tester, const Size(390, 844));
    robot.startTimer(10);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(WorldButton), findsNothing);
    robot.stopTimer();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(WorldButton), findsOneWidget);
    robot.toggleChatComposer();
    await tester.pump();
    expect(find.byType(WorldButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });
}
