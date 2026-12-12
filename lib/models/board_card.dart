import 'dart:io';

import '../aurea/haze_turn.dart';
import 'board_word.dart';

/// Haze acknowledges the speaker without inferring anything from a photo
/// or claiming to have acted on the request.
enum CardResponse {
  caring(HazeReaction.caring, 'I’m here with you.', 'Estou aqui com você.'),
  happy(
    HazeReaction.playful,
    'I’m smiling with you!',
    'Estou sorrindo com você!',
  ),
  quiet(HazeReaction.peaceful, 'We can go slowly.', 'Podemos ir devagar.');

  const CardResponse(this.reaction, this.english, this.portuguese);
  final HazeReaction reaction;
  final String english;
  final String portuguese;

  String reply(String language) =>
      language.startsWith('pt') ? portuguese : english;
}

/// Only the interface and Haze's response follow the app language. A family's
/// chosen name and exact words must survive a language switch.
class BoardCard implements BoardChoice {
  const BoardCard({
    this.id = '',
    required this.label,
    required this.phrase,
    required this.picture,
    required this.response,
    this.photo,
  });

  /// Assigned by the store. A routine references the ID, never the photo
  /// path, title or grid position. Unsaved choices have an empty ID.
  final String id;
  final String label;
  final String phrase;
  @override
  final BoardWord picture;
  final CardResponse response;
  final File? photo;

  @override
  HazeReaction get reaction => response.reaction;

  @override
  BoardText text(String language) =>
      BoardText(label, phrase, response.reply(language));
}
