import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/services/haze_brain.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/widgets/settings_dialog.dart';
import 'package:haze_bot_app/widgets/ai_consent_dialog.dart';

class _PreviewVoice extends RobotVoiceService {
  Completer<bool>? playback;

  @override
  Future<bool> playRecordedLine(String text, String language) {
    playback = Completer<bool>();
    return playback!.future;
  }

  @override
  Future<void> stopPlayback() async {
    playback?.complete(true);
    playback = null;
  }
}

void main() {
  test('Robot voice defaults are calm', () {
    const config = RobotConfig();

    expect(config.speechRate, 0.55);
    expect(config.speechPitch, 0.95);
    expect(config.robotVoiceEnabled, isTrue);
    expect(config.neverSleep, isFalse);
  });

  test('Robot interaction defaults are idle', () {
    const state = RobotFaceState();

    expect(state.isSpeaking, isFalse);
    expect(state.isLoadingAI, isFalse);
    expect(state.ttsVoiceOptions, isEmpty);
    expect(state.selectedTtsVoiceId, isNull);
  });

  testWidgets('Every Haze character voice ships a complete reaction pack', (
    WidgetTester tester,
  ) async {
    const clips = [
      'hello',
      'happy',
      'annoyed',
      'sleepy',
      'confused',
      'love',
      'sad',
      'scared',
    ];
    for (final voice in HazeVoice.values) {
      for (final localePath in ['', '/pt']) {
        for (final clip in clips) {
          final data = await rootBundle.load(
            'assets/voices/haze/${voice.assetId}$localePath/$clip.wav',
          );
          expect(data.lengthInBytes, greaterThan(1000));
        }
      }
    }
  });

  testWidgets('only the active voice preview changes to Stop', (tester) async {
    SharedPreferences.setMockInitialValues({});
    LocaleSettings.setLocaleSync(AppLocale.pt);
    addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (call) async => call.method == 'getVoices' ? [] : 1,
        );
    final voice = _PreviewVoice();
    final robot = RobotFaceCubit(voice: voice);
    addTearDown(robot.close);
    await tester.pump();
    robot.updateLanguage('pt-BR');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: robot, child: const SettingsDialog()),
      ),
    );
    final listen = find.text(t.ui.previewHaze);
    await tester.ensureVisible(listen);
    await tester.pump();
    await tester.tap(listen);
    await tester.pumpAndSettle();
    expect(voice.playback, isNotNull);
    expect(find.text(t.board.stopVoice), findsOneWidget);
    expect(find.text(t.ui.testDeviceVoice), findsOneWidget);
    await tester.tap(find.text(t.board.stopVoice));
    await tester.pump();
    await tester.pump();
    expect(voice.playback, isNull);
    expect(listen, findsOneWidget);
  });

  testWidgets('Haze app renders main controls', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    LocaleSettings.setLocaleSync(AppLocale.en);

    final cubit = RobotFaceCubit();
    addTearDown(cubit.close);

    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          home: BlocProvider.value(
            value: cubit,
            child: const RobotFaceScreen(),
          ),
        ),
      ),
    );

    expect(find.text(t.home.talk), findsOneWidget);
    expect(find.text(t.home.play), findsOneWidget);
    expect(find.text(t.home.lab), findsOneWidget);
    expect(find.byIcon(Icons.chat_bubble_outline), findsOneWidget);
    expect(find.byIcon(Icons.timer), findsOneWidget);

    expect(find.bySemanticsLabel('Haze face'), findsOneWidget);

    // Settings now lives in the overflow menu.
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Settings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('AI Brain'), findsOneWidget);
    expect(find.text('Haze mood'), findsOneWidget);
    expect(find.text('Voice and language'), findsOneWidget);
    expect(find.text(t.ui.previewHaze), findsOneWidget);
    expect(find.text(t.ui.testDeviceVoice), findsOneWidget);
    expect(find.text(t.ui.otherVoices), findsNothing);
    expect(find.text('Never sleep'), findsOneWidget);
    expect(find.text('Playful'), findsWidgets);
    expect(find.text('Voice style'), findsNothing);
    expect(find.text('Voice'), findsNothing);
    await tester.tap(find.text('Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    cubit.startTimer(1);
    await tester.pump();
    await tester.pump();

    expect(find.text('01:00'), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsOneWidget);
    cubit.stopTimer();
  });

  testWidgets('skipping AI consent still resolves and can ask later', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final cubit = RobotFaceCubit();
    addTearDown(cubit.close);
    var resolved = false;

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showDialog(
                context: context,
                builder: (_) => BlocProvider.value(
                  value: cubit,
                  child: AiConsentDialog(onResolved: () => resolved = true),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Not now'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(resolved, isTrue);
    expect(cubit.state.aiConsent, AiConsent.unknown);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('haze_ai_consent'), isNull);
  });

  testWidgets('old declined consent does not block future brain prompts', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'haze_ai_consent': 'declined'});

    final cubit = RobotFaceCubit();
    addTearDown(cubit.close);
    await tester.pump();

    expect(cubit.state.aiConsent, AiConsent.unknown);
  });

  testWidgets('personality selection is persisted and restored', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final firstCubit = RobotFaceCubit();
    addTearDown(firstCubit.close);
    await firstCubit.setPersonality(HazePersonality.zen);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('haze_personality'), 'zen');

    final secondCubit = RobotFaceCubit();
    addTearDown(secondCubit.close);
    await tester.pump();

    expect(secondCubit.state.personality, HazePersonality.zen);
  });

  testWidgets('never-sleep preference is persisted and restored', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final firstCubit = RobotFaceCubit();
    addTearDown(firstCubit.close);
    firstCubit.setNeverSleep(true);
    await tester.pump();

    final secondCubit = RobotFaceCubit();
    addTearDown(secondCubit.close);
    await tester.pump();

    expect(secondCubit.state.config.neverSleep, isTrue);
  });

  testWidgets('lab suspends idle sleep until it closes', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    final cubit = RobotFaceCubit();
    addTearDown(cubit.close);
    cubit.startSecretInteractions();
    cubit.enterLab();

    await tester.pump(const Duration(seconds: 46));
    expect(cubit.state.config.expression, isNot(RobotExpression.sleepy));

    cubit.leaveLab();
    await tester.pump(const Duration(seconds: 46));
    expect(cubit.state.config.expression, RobotExpression.sleepy);
  });
}
