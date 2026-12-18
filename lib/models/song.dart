import 'dart:convert';

import 'package:flutter/services.dart';

/// One entry per recording. Translations can share art, but never word timings.
enum HazeSong {
  street('rua', 'Se Essa Rua Fosse Minha', 'pt-BR', 88839, 'rua', 11),
  noite('noite', 'Noite Feliz', 'pt-BR', 156559, 'night', 0),
  silent('silent', 'Silent Night', 'en-US', 156559, 'night', 1);

  const HazeSong(
    this.id,
    this.title,
    this.language,
    this.lengthMs,
    this.art,
    this.coverIndex,
  );

  final String id, title, language, art;
  final int lengthMs, coverIndex;

  String get audio => 'assets/songs/$id.ogg';
  String get durationLabel => songTime(lengthMs + 500);
  String get cover => picture(coverIndex);
  String picture(int index) =>
      'assets/songs/${art}_${index.toString().padLeft(2, '0')}.webp';

  static Iterable<HazeSong> forLanguage(String locale) sync* {
    for (final preferred in [true, false]) {
      for (final song in values) {
        if (song.language.startsWith(locale.split('-').first) == preferred) {
          yield song;
        }
      }
    }
  }

  Future<List<SongLine>> lyrics() async {
    final data = await rootBundle.loadString('assets/songs/$id.json');
    return (jsonDecode(data) as List)
        .map((row) => SongLine.fromFilm(row as List))
        .toList(growable: false);
  }
}

/// The film's first three fields give the line in seconds. Word offsets are
/// relative to its first syllable. Keep the app's playhead in milliseconds.
class SongLine {
  SongLine.fromFilm(List<dynamic> row)
    : start = _ms(row[0]),
      end = _ms(row[1]),
      words = (row[2] as String).split(' '),
      offsets = (row[3] as List).cast<num>().map(_ms).toList();

  static int _ms(num seconds) => (seconds * 1000).round();
  final int start, end;
  final List<String> words;
  final List<int> offsets;

  int wordAt(int ms) =>
      ms >= end ? -1 : offsets.lastIndexWhere((offset) => start + offset <= ms);

  /// Show the first line through the intro and give a short cue before each
  /// phrase. Leave the final illustration on screen for the instrumental tail.
  static int indexAt(List<SongLine> lines, int ms) {
    final index = lines.indexWhere((line) => line.end > ms);
    return index < 0 ? lines.length : index;
  }
}

String songTime(int ms) {
  final seconds = ms ~/ 1000;
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
