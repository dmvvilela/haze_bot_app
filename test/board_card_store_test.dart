import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/board_card.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/services/board_card_store.dart';
import 'package:haze_bot_app/services/board_photo.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory directory;
  late BoardCardStore store;
  const grandma = BoardCard(
    label: 'Vovó',
    phrase: 'Quero ver a vovó.',
    picture: BoardWord.together,
    response: CardResponse.caring,
  );
  const park = BoardCard(
    label: 'Park',
    phrase: 'Let’s go to the park!',
    picture: BoardWord.outside,
    response: CardResponse.happy,
  );
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('board-cards-');
    store = await BoardCardStore.open(directory: directory);
  });
  tearDown(() => directory.delete(recursive: true));

  test(
    'custom order, words and response survive a fresh open and language change',
    () async {
      await store.save(grandma, position: 0);
      await store.save(park, position: 1);
      await store.save(park, editing: 1, position: 0);
      final cards = (await BoardCardStore.open(directory: directory)).cards;
      expect(cards.map((card) => card.label), ['Park', 'Vovó']);
      expect(cards.first.picture, park.picture);
      expect(cards.first.reaction, park.reaction);
      expect(cards.last.text('en').phrase, grandma.phrase);
      expect(cards.last.text('pt-BR').phrase, grandma.phrase);
      expect(cards.last.text('pt').reply, isNot(cards.last.text('en').reply));
    },
  );

  test(
    'thumbnail stores only resized pixels and keeps the source file',
    () async {
      final source = File('${directory.path}/original.png');
      final bytes = await File('test/goldens/board_pictures.png').readAsBytes();
      await source.writeAsBytes([...bytes, ...utf8.encode('private metadata')]);
      final thumb = await boardThumbnail(source);
      expect(latin1.decode(thumb), isNot(contains('private metadata')));
      final codec = await ui.instantiateImageCodec(thumb);
      final image = (await codec.getNextFrame()).image;
      expect(image.width, 384);
      expect(image.height, 256);
      image.dispose();
      codec.dispose();
      await store.save(grandma, position: 0, newPhoto: thumb);
      final reopened = await BoardCardStore.open(directory: directory);
      final photo = reopened.cards.single.photo!;
      expect(await photo.readAsBytes(), thumb);
      await reopened.save(park, editing: 0, position: 0, newPhoto: thumb);
      expect(await photo.exists(), isFalse);
      final replacement = reopened.cards.single.photo!;
      expect(await replacement.exists(), isTrue);
      await reopened.delete(0);
      expect(await replacement.exists(), isFalse);
      expect((await BoardCardStore.open(directory: directory)).cards, isEmpty);
      expect(await source.exists(), isTrue);
    },
  );

  test('a failed edit keeps the saved words and picture together', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    await store.save(grandma, position: 0, newPhoto: bytes);
    final original = store.cards.single;
    await Directory('${directory.path}/cards.json.tmp').create();
    await expectLater(
      store.save(park, editing: 0, position: 0, newPhoto: bytes),
      throwsA(isA<FileSystemException>()),
    );
    expect(store.cards.single, same(original));
    final reopened = await BoardCardStore.open(directory: directory);
    expect(reopened.cards.single.phrase, grandma.phrase);
    expect(await reopened.cards.single.photo!.readAsBytes(), bytes);
    expect(
      directory.listSync().where((f) => f.path.endsWith('.png')),
      hasLength(1),
    );
  });

  test('a damaged index cannot silently erase saved photos', () async {
    await store.save(grandma, position: 0, newPhoto: Uint8List(8));
    await File('${directory.path}/cards.json').writeAsString('[');
    await expectLater(
      BoardCardStore.open(directory: directory),
      throwsFormatException,
    );
    expect(await store.cards.single.photo!.exists(), isTrue);
  });
}
