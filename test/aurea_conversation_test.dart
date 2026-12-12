import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/services/haze_brain.dart';
import 'package:haze_bot_app/widgets/haze_face.dart';
import 'package:haze_bot_app/widgets/robot_face_widget.dart';

void main() {
  test(
    'familiar replies match entire messages and respect requests for space',
    () {
      for (final (message, locale) in [
        ('I am tired. Can you stay with me for a bit?', 'en-US'),
        ('Tô cansado, fica comigo um pouco?', 'pt-BR'),
      ]) {
        final turn = HazeTurn.interpret(message, locale);
        expect(turn.localReply, isNotEmpty);
        expect(turn.reaction, HazeReaction.caring);
        expect(turn.appraisal['connection'], greaterThan(.5));
        expect(turn.appraisal['threat'], 0);
      }
      for (final question in [
        'Hi Haze, why is the sky blue?',
        'Não quero um abraço.',
        "I don't want a hug.",
      ]) {
        final turn = HazeTurn.interpret(question, 'en-US');
        expect(turn.localReply, isNull);
        expect(turn.appraisal['connection'], 0);
      }
      expect(HazeTurn.interpret('Silêncio', 'pt-BR').silent, isTrue);
      expect(HazeTurn.interpret('Quiet', 'en-US').silent, isTrue);
      expect(HazeTurn.interpret('👏', 'en-US').reaction, isNull);
    },
  );

  testWidgets(
    'local before consent, one generation for an unfamiliar question, then local again',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      final sent = <String>[];
      final result = Completer<String>();
      final robot = RobotFaceCubit(
        brain: HazeBrain(
          generate: (prompt) {
            sent.add(prompt);
            return result.future;
          },
        ),
      );
      await tester.pump();
      robot.toggleChatVoice();
      await tester.runAsync(() => robot.talkToHaze('Hi, Haze!'));
      expect(robot.state.reaction, HazeReaction.welcome);
      expect(robot.state.aiMessage, contains('Hi'));
      expect(robot.state.brainStatus, BrainStatus.idle);
      expect(robot.state.aiConsent, AiConsent.unknown);
      expect(sent, isEmpty);
      await tester.runAsync(robot.grantAiConsent);
      await tester.runAsync(() => robot.talkToHaze('I did it!'));
      expect(robot.state.reaction, HazeReaction.proud);
      expect(sent, isEmpty);
      final pending = robot.talkToHaze('How do I draw a dragon?');
      await tester.pump();
      expect(robot.state.isLoadingAI, isTrue);
      expect(robot.state.aiMessage, isEmpty);
      expect(sent, hasLength(1));
      expect(sent.single, contains('I did it!'));
      result.complete('Start with two little wings.');
      await pending;
      expect(robot.state.isLoadingAI, isFalse);
      expect(robot.state.reaction, HazeReaction.curious);
      expect(robot.state.aiMessage, contains('wings'));
      await robot.talkToHaze('Hug');
      expect(robot.state.reaction, HazeReaction.hug);
      expect(sent, hasLength(1));
      await tester.pump(const Duration(seconds: 8));
      expect(robot.state.reaction, isNull);
      await tester.runAsync(robot.close);
    },
  );

  testWidgets('Quiet interrupts thinking, including the next turn’s context', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final prompts = <String>[];
    final slow = Completer<String>();
    final robot = RobotFaceCubit(
      brain: HazeBrain(
        generate: (prompt) {
          prompts.add(prompt);
          return prompts.length == 1 ? slow.future : Future.value('A kitten.');
        },
      ),
    );
    await tester.pump();
    await tester.runAsync(robot.grantAiConsent);
    await tester.runAsync(() => robot.talkToHaze('Quiet'));
    final first = robot.talkToHaze('What is a dragon?');
    await tester.pump();
    expect(robot.state.isLoadingAI, isTrue);
    expect(prompts, hasLength(1));
    await robot.talkToHaze('Quiet');
    expect(robot.state.isLoadingAI, isFalse);
    expect(robot.state.isSpeaking, isFalse);
    expect(robot.state.reaction, HazeReaction.peaceful);
    expect(robot.state.aiMessage, contains('quiet'));
    robot.toggleChatVoice();
    final second = robot.talkToHaze('What do you call a baby cat?');
    await tester.pump();
    expect(prompts, hasLength(1));
    slow.complete('A dragon has wings.');
    await first;
    await second;
    expect(prompts, hasLength(2));
    expect(prompts.last, contains('We can be quiet together.'));
    expect(prompts.last, isNot(contains('dragon')));
    expect(robot.state.aiMessage, 'A kitten.');
    await tester.runAsync(robot.close);
  });

  test('chat voice and gentle motion survive a settings round trip', () {
    final defaults = RobotConfig.fromJson({});
    expect(defaults.chatVoiceEnabled, isTrue);
    expect(defaults.gentleMotion, isFalse);
    final quiet = defaults.copyWith(
      chatVoiceEnabled: false,
      gentleMotion: true,
    );
    final restored = RobotConfig.fromJson(quiet.toJson());
    expect(restored.chatVoiceEnabled, isFalse);
    expect(restored.gentleMotion, isTrue);
  });

  testWidgets('conversation connects the Aurea state to the only face', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'haze_ai_consent': 'declined'});
    var generations = 0;
    final robot = RobotFaceCubit(
      brain: HazeBrain(
        generate: (_) async {
          generations++;
          return generations.isOdd
              ? '{"loss":0.8}'
              : '{"say":"I’m here with you."}';
        },
      ),
    );
    robot.sounds.enabled = false;
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: robot, child: const RobotFaceWidget()),
      ),
    );
    await tester.runAsync(robot.grantAiConsent);
    await tester.runAsync(robot.getAIResponse);
    await tester.pump();
    expect(generations, 2);
    expect(robot.state.aiMessage, 'I’m here with you.');
    expect(robot.state.isLoadingAI, isFalse);
    expect(robot.companion!.expression.sorrow, greaterThan(.4));
    expect(
      tester.widget<HazeFace>(find.byType(HazeFace)).companion,
      same(robot.companion),
    );
    expect(robot.state.chemistryReaction, isEmpty);
    // Explicit game expressions continue to have ownership of the face.
    robot.mood.pinned = true;
    expect(robot.mood.moodDriven, isFalse);
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(robot.close);
  });
}
