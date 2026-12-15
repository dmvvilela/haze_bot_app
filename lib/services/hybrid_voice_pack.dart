import 'dart:convert';

import 'package:flutter/services.dart';

/// Exact text includes all the choices on a page. An edit or a new locale
/// should fall back to speech, never play the old words over the new ones.
class HybridVoicePack {
  HybridVoicePack([AssetBundle? assets]) : _assets = assets ?? rootBundle;

  final AssetBundle _assets;
  final _indexes = <String, Future<Map<String, RecordedLine>>>{};

  Future<RecordedLine?> lookup(String text, String language) async {
    final locale = switch (language) {
      'en' || 'en-US' => 'en',
      'pt' || 'pt-BR' => 'pt',
      _ => null,
    };
    if (locale == null) return null;
    final index = await _indexes.putIfAbsent(locale, () => _load(locale));
    return index[text];
  }

  Future<Map<String, RecordedLine>> _load(String locale) async {
    final folder = 'assets/voices/hybrid/$locale';
    final json = await _assets.loadString('$folder/index.json');
    final entries = jsonDecode(json) as Map<String, dynamic>;
    final index = <String, RecordedLine>{};
    for (final entry in entries.entries) {
      final data = entry.value as Map<String, dynamic>;
      final text = [data['text'], ?data['prompt']].join(' ');
      index[text] = RecordedLine('$folder/${entry.key}.mp3', data['levels']);
    }
    return index;
  }
}

class RecordedLine {
  const RecordedLine(this.asset, this._levels);
  final String asset;
  final String _levels;

  /// Peak-normalized RMS per 30 ms, measured from the encoded clip.
  List<double> get levels =>
      base64Decode(_levels).map((level) => level / 255).toList(growable: false);
}
