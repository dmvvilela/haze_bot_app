import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/services/chat_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('each chat expression has five distinct, short, mono hums', () async {
    final paths = [
      for (final mood in [
        ...HazeReaction.values.map((r) => r.name),
        'listening',
      ])
        for (var i = 1; i <= 5; i++) 'assets/voices/chat/${mood}_$i.wav',
    ];
    final fingerprints = <int>{};
    for (final path in paths) {
      final bytes = await rootBundle.load(path);
      expect(bytes.getUint16(20, Endian.little), 1);
      expect(bytes.getUint16(22, Endian.little), 1);
      expect(bytes.getUint32(24, Endian.little), 16000);
      expect(bytes.getUint16(34, Endian.little), 16);
      expect(bytes.lengthInBytes, inInclusiveRange(8000, 45000));
      expect(
        fingerprints.add(Object.hashAll(Uint8List.sublistView(bytes))),
        isTrue,
        reason: path,
      );
    }
  });

  test(
    'all four variations of each familiar reply are bundled in both languages',
    () async {
      const inputs = {
        ChatPhrase.hello: ('hi', 'oi'),
        ChatPhrase.thanks: ('thanks', 'obrigado'),
        ChatPhrase.hug: ('hug', 'abraço'),
        ChatPhrase.love: ('I love you', 'te amo'),
        ChatPhrase.proud: ('I did it!', 'consegui'),
        ChatPhrase.happy: ('im happy', 'estou feliz'),
        ChatPhrase.laugh: ('haha', 'kkk'),
        ChatPhrase.tired: ('im tired', 'estou cansada'),
        ChatPhrase.sad: ('im sad', 'estou triste'),
        ChatPhrase.scared: ('im scared', 'estou com medo'),
        ChatPhrase.angry: ('im angry', 'estou com raiva'),
        ChatPhrase.company: ('stay with me', 'fica comigo'),
      };
      for (final phrase in ChatPhrase.values) {
        final pair = inputs[phrase]!;
        for (final (language, input) in [
          ('en-US', pair.$1),
          ('pt-BR', pair.$2),
        ]) {
          final samples = ChatSamples();
          final turn = HazeTurn.interpret(input, language);
          expect(turn.phrase, phrase, reason: input);
          for (var i = 1; i <= 4; i++) {
            final path = samples.choose(turn, language)!;
            expect(
              path,
              'assets/voices/chat/${language.substring(0, 2)}/${phrase.name}_$i.wav',
            );
            final bytes = await rootBundle.load(path);
            expect(bytes.getUint16(22, Endian.little), 1);
            expect(bytes.getUint32(24, Endian.little), 16000);
            expect(bytes.getUint16(34, Endian.little), 16);
            expect(bytes.lengthInBytes, inInclusiveRange(5000, 96044));
            for (var j = 0; j < 2; j++) {
              expect(
                samples.choose(turn, language),
                startsWith('assets/voices/chat/${turn.reaction!.name}_'),
              );
            }
          }
          expect(samples.choose(turn, language), endsWith('_1.wav'));
        }
      }
    },
  );

  test(
    'space is silent, generated turns only hum, and words never crowd each other',
    () {
      final samples = ChatSamples();
      String? reply(String text) =>
          samples.choose(HazeTurn.interpret(text, 'en-US'), 'en-US');
      expect(reply('hello'), endsWith('en/hello_1.wav'));
      expect(reply('quiet'), isNull);
      expect(reply('preciso de espaço'), isNull);
      expect(reply('hi'), endsWith('welcome_1.wav'));
      expect(reply('thanks'), endsWith('thankful_1.wav'));
      expect(reply('hi, why is snow white?'), endsWith('curious_1.wav'));
      expect(
        reply('I won, what now?'),
        matches(RegExp(r'^assets/voices/chat/[a-z]+_\d.wav$')),
      );
      expect(reply('👏'), endsWith('listening_1.wav'));
      expect(reply('hi'), endsWith('en/hello_2.wav'));
      expect(
        samples.choose(HazeTurn.interpret('hi', 'es'), 'es'),
        endsWith('welcome_2.wav'),
      );
    },
  );
}
