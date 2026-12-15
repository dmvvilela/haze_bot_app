import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/services/robot_voice_service.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/models/pingo_story.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/services/haze_brain.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';

class _PlatformVoice extends RobotVoiceService {
  final samples = <String>[];

  @override
  Future<void> playChatSample(String asset) async {
    samples.add(asset);
  }

  final attempts = <(String, String)>[];
  bool available = false;
  Completer<bool>? loading;

  @override
  Future<bool> playRecordedLine(String text, String language) async {
    attempts.add((text, language));
    return loading?.future ?? available;
  }

  @override
  bool get isTtsCaptureSupported => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('flutter_tts');
  late List<(String, String?)> spoken;
  String? selected;
  Completer<int>? pending;
  var holdSpeech = false;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    spoken = [];
    selected = null;
    pending = null;
    holdSpeech = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          switch (call.method) {
            case 'getVoices':
              return [
                {
                  'name': 'Samantha',
                  'locale': 'en-US',
                  'identifier': 'samantha',
                  'quality': 'enhanced',
                },
                {
                  'name': 'Luciana',
                  'locale': 'pt-BR',
                  'identifier': 'luciana',
                  'quality': 'enhanced',
                },
              ];
            case 'setLanguage':
              selected = null; // Matches the iOS plugin's behavior.
            case 'setVoice':
              selected = (call.arguments as Map)['identifier'] as String;
            case 'stop':
              if (pending != null && !pending!.isCompleted) {
                pending!.complete(1);
              }
            case 'speak':
              final arguments = call.arguments;
              final text = arguments is String
                  ? arguments
                  : (arguments as Map)['text'] as String;
              spoken.add((text, selected));
              if (holdSpeech) {
                pending = Completer<int>();
                return pending!.future;
              }
          }
          return 1;
        });
  });

  Future<void> until(bool Function() condition) async {
    for (var i = 0; i < 100 && !condition(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(condition(), isTrue);
  }

  test(
    'the board only speaks the chosen phrase and can stop or repeat it',
    () async {
      final robot = RobotFaceCubit(voice: _PlatformVoice());
      addTearDown(robot.close);
      robot.enterBoard();
      expect(spoken, isEmpty);
      await robot.sayBoardWord(BoardWord.help);
      await robot.sayBoardWord(BoardWord.help);
      expect(spoken, [
        ('I need help.', 'samantha'),
        ('I need help.', 'samantha'),
      ]);
      robot.updateLanguage('pt-BR');
      holdSpeech = true;
      final saying = robot.sayBoardWord(BoardWord.water);
      await until(() => spoken.length == 3);
      expect(spoken.last, ('Quero água.', 'luciana'));
      robot.stopBoardSpeech();
      await saying;
      expect(robot.state.isSpeaking, isFalse);
      expect(robot.state.aiMessage, isEmpty);
      expect(robot.state.aiConsent, AiConsent.unknown);
      expect(robot.state.brainStatus, BrainStatus.idle);
      robot.leaveBoard();
      await robot.sayBoardWord(BoardWord.yes);
      expect(spoken, hasLength(3));
    },
  );

  test(
    'the board preempts chat without leaking a choice to the next prompt',
    () async {
      final answer = Completer<String>();
      final prompts = <String>[];
      final robot = RobotFaceCubit(
        voice: _PlatformVoice(),
        brain: HazeBrain(
          generate: (prompt) {
            prompts.add(prompt);
            return prompts.length == 1
                ? answer.future
                : Future.value('Purple!');
          },
        ),
      );
      addTearDown(robot.close);
      await until(() => selected != null);
      await robot.grantAiConsent();
      final pendingChat = robot.talkToHaze('What color is the sky?');
      await until(() => prompts.isNotEmpty);
      robot.enterBoard();
      await robot.sayBoardWord(BoardWord.scared);
      robot.onShake();
      answer.complete('Blue!');
      await pendingChat;
      expect(spoken, [('I feel scared.', 'samantha')]);
      expect(robot.state.isLoadingAI, isFalse);
      expect(robot.state.aiMessage, isEmpty);
      expect(prompts, hasLength(1));
      robot.leaveBoard();
      await robot.talkToHaze('What color is a grape?');
      expect(prompts.last, isNot(contains('scared')));
      expect(prompts.last, isNot(contains('Blue!')));
      expect(robot.state.aiMessage, 'Purple!');
    },
  );

  test('speaking preview uses the selected voice on every utterance', () async {
    final robot = RobotFaceCubit(voice: _PlatformVoice());
    robot.sounds.enabled = false;
    addTearDown(robot.close);
    await robot.previewVoice(); // Works even with automatic speech disabled.
    await robot.previewVoice();
    expect(spoken.length, 2);
    expect(spoken.map((line) => line.$2), everyElement('samantha'));
    expect(spoken.first.$1, contains('I saved you a little spot'));
  });

  test('Portuguese preview uses Portuguese words and local voice', () async {
    final robot = RobotFaceCubit(voice: _PlatformVoice());
    robot.sounds.enabled = false;
    addTearDown(robot.close);
    await robot.previewVoice();
    robot.updateLanguage('pt-BR');
    await robot.previewVoice();
    expect(spoken.last.$1, startsWith('Ah! Você chegou.'));
    expect(spoken.last.$2, 'luciana');
  });

  test(
    'Haze preview is bilingual, interruptible and independent of chat',
    () async {
      final voice = _PlatformVoice()..available = true;
      final robot = RobotFaceCubit(voice: voice);
      addTearDown(robot.close);
      await robot.previewHazeVoice();
      expect(voice.attempts.single, (
        'I’m here. You can tell me about it if you want.',
        'en-US',
      ));
      robot.updateLanguage('pt-BR');
      voice.loading = Completer<bool>();
      final preview = robot.previewHazeVoice();
      await until(() => voice.attempts.length == 2);
      expect(voice.attempts.last, (
        'Estou aqui. Se quiser, pode me contar.',
        'pt-BR',
      ));
      robot.stopSpeaking();
      voice.loading!.complete(false);
      await preview;
      expect(robot.state.isSpeaking, isFalse);
      expect(spoken, isEmpty);
      expect(robot.state.aiMessage, isEmpty);
      expect(robot.state.config.speechEnabled, isFalse);
      expect(robot.state.brainStatus, BrainStatus.idle);
    },
  );

  test(
    'story readings use a recording, identical card words use device TTS',
    () async {
      final voice = _PlatformVoice()..available = true;
      final robot = RobotFaceCubit(voice: voice);
      addTearDown(robot.close);
      final line = PingoPage.pause.readAloud('en');
      await robot.readStoryText(line);
      expect(voice.attempts, isEmpty);
      robot.enterBoard();
      await robot.readStoryText(line);
      expect(voice.attempts.single, (line, 'en-US'));
      expect(spoken, isEmpty);
      await robot.readBoardText(line);
      expect(spoken.single, (line, 'samantha'));
      robot.toggleRobotVoice();
      await robot.readStoryText(line);
      expect(spoken, hasLength(2));
      expect(voice.attempts, hasLength(1));
      robot.leaveBoard();
    },
  );

  test('leaving during a recording lookup cancels its TTS fallback', () async {
    final voice = _PlatformVoice()..loading = Completer<bool>();
    final robot = RobotFaceCubit(voice: voice);
    addTearDown(robot.close);
    robot.enterBoard();
    final reading = robot.readStoryText(PingoPage.turn.readAloud('en'));
    await until(() => voice.attempts.isNotEmpty);
    expect(robot.state.isSpeaking, isTrue);
    robot.leaveBoard();
    voice.loading!.complete(false);
    await reading;
    expect(spoken, isEmpty);
    expect(robot.state.isSpeaking, isFalse);
  });

  test(
    'local reactions follow the chat and face controls independently',
    () async {
      final voice = _PlatformVoice()..available = true;
      final robot = RobotFaceCubit(voice: voice);
      addTearDown(robot.close);
      robot.sounds.enabled = false;
      await robot.talkToHaze('im sad');
      expect(voice.samples.single, endsWith('en/sad_1.wav'));
      expect(voice.attempts, isEmpty);
      await robot.readReply();
      expect(voice.attempts.single, (robot.state.aiMessage, 'en-US'));
      robot.updateLanguage('pt-BR');
      LocaleSettings.setLocaleSync(AppLocale.pt);
      addTearDown(() => LocaleSettings.setLocaleSync(AppLocale.en));
      await robot.talkToHaze('estou triste');
      expect(voice.samples.last, endsWith('caring_1.wav'));
      await robot.readReply();
      expect(voice.attempts.last, (
        'Estou aqui. Se quiser, pode me contar.',
        'pt-BR',
      ));
      await robot.talkToHaze('quiet');
      await robot.talkToHaze('preciso de espaço');
      expect(robot.state.replyAudio, ReplyAudio.none);
      await robot.readReply();
      robot.toggleChatVoice();
      await robot.talkToHaze('estou com medo');
      expect(voice.samples, hasLength(2));
      expect(voice.attempts, hasLength(2));
      robot.toggleSpeech();
      robot.updateExpression(RobotExpression.happy);
      await until(() => voice.attempts.length == 3);
      expect(voice.attempts.last, (t.expressions.happy, 'pt-BR'));
      expect(spoken, isEmpty);
    },
  );

  test(
    'generated replies hum until a child requests the entire answer',
    () async {
      final voice = _PlatformVoice();
      final robot = RobotFaceCubit(
        voice: voice,
        brain: HazeBrain(generate: (_) async => 'Purple!'),
      );
      addTearDown(robot.close);
      await until(() => selected != null);
      await robot.grantAiConsent();
      await robot.talkToHaze('What color is a grape?');
      expect(voice.samples.single, endsWith('curious_1.wav'));
      expect(robot.state.replyAudio, ReplyAudio.device);
      expect(spoken, isEmpty);
      holdSpeech = true;
      final reading = robot.readReply();
      await until(() => spoken.isNotEmpty);
      expect(spoken.single, ('Purple!', 'samantha'));
      expect(robot.state.readingReply, isTrue);
      await robot.talkToHaze('quiet');
      await reading;
      expect(robot.state.readingReply, isFalse);
      expect(robot.state.replyAudio, ReplyAudio.none);
      expect(voice.samples, hasLength(1));
      expect(voice.attempts, isEmpty);
    },
  );

  test(
    'muted sound still allows a deliberate read and the board clears it',
    () async {
      final voice = _PlatformVoice()..available = true;
      final robot = RobotFaceCubit(voice: voice);
      addTearDown(robot.close);
      robot.toggleSound();
      await robot.talkToHaze('hi');
      expect(voice.samples, isEmpty);
      expect(voice.attempts, isEmpty);
      await robot.readReply();
      expect(voice.attempts.single.$1, robot.state.aiMessage);
      robot.enterBoard();
      await robot.readReply();
      expect(voice.attempts, hasLength(1));
      expect(robot.state.replyAudio, ReplyAudio.none);
    },
  );

  test(
    'unavailable reaction recordings fall back to the conversation voice',
    () async {
      final robot = RobotFaceCubit(voice: _PlatformVoice());
      robot.sounds.enabled = false;
      addTearDown(robot.close);
      await robot.previewVoice();
      robot.toggleSpeech();
      robot.updateExpression(RobotExpression.happy);
      await until(() => spoken.length == 2);
      expect(spoken.last.$1, t.expressions.happy);
      expect(spoken.last.$2, spoken.first.$2);
    },
  );

  test(
    'an interrupted utterance cannot clear a newer speaking state',
    () async {
      final robot = RobotFaceCubit(voice: _PlatformVoice());
      robot.sounds.enabled = false;
      addTearDown(robot.close);
      holdSpeech = true;
      final first = robot.previewVoice();
      await until(() => spoken.length == 1);
      expect(robot.voice.unmeteredSpeech.value, isTrue);
      final second = robot.previewVoice();
      await until(() => spoken.length == 2);
      await first;
      expect(robot.state.isSpeaking, isTrue);
      expect(robot.voice.unmeteredSpeech.value, isTrue);
      pending!.complete(1);
      await second;
      expect(robot.state.isSpeaking, isFalse);
      expect(robot.voice.unmeteredSpeech.value, isFalse);
    },
  );
}
