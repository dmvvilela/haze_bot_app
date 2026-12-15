import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';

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
}
