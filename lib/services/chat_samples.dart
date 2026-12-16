import '../aurea/haze_turn.dart';

/// One selection per audible chat turn. Remember only the next variation
/// for each sound, never the message or a history of the child's feelings.
class ChatSamples {
  final _next = <String, int>{};
  int _wordlessTurnsLeft = 0;

  String _take(String name, int count) {
    final index = _next[name] ?? 0;
    _next[name] = (index + 1) % count;
    return 'assets/voices/chat/${name}_${index + 1}.wav';
  }

  String hum(HazeReaction? reaction) => _take(reaction?.name ?? 'listening', 5);

  String? choose(HazeTurn turn, String language) {
    if (turn.silent) return null;
    final phrase = turn.phrase;
    final locale = switch (language) {
      'pt-BR' || 'pt' => 'pt',
      'en-US' || 'en' => 'en',
      _ => null,
    };

    // A greeting can include words. After any words, leave at least two
    // replies to the robot sounds. A generated answer never picks a phrase.
    if (_wordlessTurnsLeft == 0 && phrase != null && locale != null) {
      _wordlessTurnsLeft = 2;
      return _take('$locale/${phrase.name}', 4);
    }
    if (_wordlessTurnsLeft > 0) _wordlessTurnsLeft--;
    return hum(turn.reaction);
  }
}
