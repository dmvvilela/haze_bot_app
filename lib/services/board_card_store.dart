import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show MethodChannel;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:uuid/validation.dart';

import '../models/board_card.dart';
import '../models/board_word.dart';

/// One editor at a time. New photos get a fresh filename so a failed edit
/// leaves both the previous card and its photo intact.
class BoardCardStore {
  BoardCardStore._(this._directory);
  final Directory _directory;
  List<BoardCard> _cards = const [];
  List<BoardCard> get cards => _cards;

  File get _index => File('${_directory.path}/cards.json');
  File _photo(String id) => File('${_directory.path}/$id.png');

  static Future<Directory> privateDirectory() async {
    if (Platform.isAndroid || Platform.isIOS) {
      // Both mobile apps exclude the entire directory from device backups.
      const channel = MethodChannel('haze/cards');
      final path = await channel.invokeMethod<String>('directory');
      if (path == null || path.isEmpty) throw const FileSystemException();
      return Directory(path);
    }
    return Directory(
      '${(await getApplicationSupportDirectory()).path}/board-cards',
    );
  }

  static Future<BoardCardStore> open({Directory? directory}) async {
    final store = BoardCardStore._(directory ?? await privateDirectory());
    await store._directory.create(recursive: true);
    if (await store._index.exists()) {
      final data = jsonDecode(await store._index.readAsString()) as List;
      store._cards = List.unmodifiable(
        data.map((item) => store._decode(item as Map<String, dynamic>)),
      );
      if (data.any((row) => row['id'] == null)) {
        await store._commit(store._cards);
      }
    }
    // Only collect unreferenced thumbnails after reading a valid index.
    await store._cleanUp();
    return store;
  }

  BoardCard _decode(Map<String, dynamic> data) {
    final photoId = data['photo'] as String?;
    return BoardCard(
      id: data['id'] as String? ?? const Uuid().v4(),
      label: data['label'] as String,
      phrase: data['phrase'] as String,
      picture: BoardWord.values.byName(data['picture'] as String),
      response: CardResponse.values.byName(data['response'] as String),
      photo: photoId != null && UuidValidation.isValidUUID(fromString: photoId)
          ? _photo(photoId)
          : null,
    );
  }

  Future<void> save(
    BoardCard card, {
    int? editing,
    required int position,
    Uint8List? newPhoto,
  }) async {
    final updated = [...cards];
    final id = editing == null
        ? const Uuid().v4()
        : updated.removeAt(editing).id;
    if (card.label.trim().isEmpty || card.phrase.trim().isEmpty) {
      throw const FormatException('Empty card');
    }
    var file = card.photo;
    if (newPhoto != null) {
      file = _photo(const Uuid().v4());
      await file.writeAsBytes(newPhoto, flush: true);
    }
    updated.insert(
      position,
      BoardCard(
        id: id,
        label: card.label,
        phrase: card.phrase,
        picture: card.picture,
        response: card.response,
        photo: file,
      ),
    );
    await _commit(updated);
  }

  Future<void> delete(int index) => _commit([...cards]..removeAt(index));

  Future<void> _commit(List<BoardCard> updated) async {
    final pending = File('${_index.path}.tmp');
    try {
      await pending.writeAsString(
        jsonEncode([
          for (final card in updated)
            {
              'id': card.id,
              'label': card.label,
              'phrase': card.phrase,
              'picture': card.picture.name,
              'response': card.response.name,
              if (card.photo != null)
                'photo': card.photo!.uri.pathSegments.last.split('.').first,
            },
        ]),
        flush: true,
      );
      await pending.rename(_index.path);
      _cards = List.unmodifiable(updated);
    } finally {
      await _cleanUp();
    }
  }

  Future<void> _cleanUp() async {
    final live = {for (final card in cards) card.photo?.path};
    try {
      await for (final file in _directory.list(followLinks: false)) {
        if (file is! File || live.contains(file.path)) continue;
        final name = file.uri.pathSegments.last;
        if (name == 'cards.json.tmp' ||
            (name.endsWith('.png') &&
                UuidValidation.isValidUUID(
                  fromString: name.split('.').first,
                ))) {
          await file.delete();
        }
      }
    } on FileSystemException {
      // An interrupted cleanup is retried the next time the board opens.
    }
  }
}
