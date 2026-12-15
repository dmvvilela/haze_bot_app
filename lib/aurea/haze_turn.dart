import 'aurea_companion.dart';

/// A short performance on top of Aurea's continuing mood. These describe
/// Haze's response, never the person on the other side of the screen.
enum HazeReaction {
  welcome('Haze says hi', 'Haze diz oi'),
  thankful('Haze is grateful', 'Haze agradece'),
  hug('A hug from Haze', 'Um abraço do Haze'),
  proud('Haze is cheering', 'Haze está comemorando'),
  caring('Haze is here with you', 'Haze está com você'),
  peaceful('A quiet moment', 'Um momento de calma'),
  playful('Haze is giggling', 'Haze está rindo'),
  curious('Haze is curious', 'Haze está curioso');

  const HazeReaction(this.english, this.portuguese);
  final String english;
  final String portuguese;

  String label(String language) =>
      language.startsWith('pt') ? portuguese : english;
}

/// Only a whole, recognized message can authorize a short spoken response.
/// The broader reaction used by the face is also safe for a wordless sound.
enum ChatPhrase {
  hello,
  thanks,
  hug,
  love,
  proud,
  happy,
  laugh,
  tired,
  sad,
  scared,
  angry,
  company,
}

class HazeTurn {
  static const comfortEn = 'I’m here. You can tell me about it if you want.';
  static const comfortPt = 'Estou aqui. Se quiser, pode me contar.';

  final AureaAppraisal appraisal;
  final HazeReaction? reaction;
  final ChatPhrase? phrase;
  final String? localReply;
  final bool silent;

  const HazeTurn(
    this.appraisal,
    this.reaction, {
    this.phrase,
    this.localReply,
    this.silent = false,
  });

  /// Only whole, familiar utterances can bypass the model. For example,
  /// "hi, why is the moon round?" still needs a real answer.
  factory HazeTurn.interpret(String input, String language) {
    final text = input
        .toLowerCase()
        .replaceAll(RegExp("[’']"), '')
        .replaceAll(RegExp(r'[.,!?…:;¡¿\s]+'), ' ')
        .trim()
        .replaceFirst(RegExp(r'^haze +'), '')
        .replaceFirst(RegExp(r' +haze$'), '');
    final pt = language.startsWith('pt');
    HazeTurn local(
      HazeReaction reaction,
      String en,
      String br, {
      ChatPhrase? phrase,
      double connection = 0,
      double benefit = 0,
      bool silent = false,
    }) {
      final cues = AureaAppraisal.offline(text);
      return HazeTurn(
        AureaAppraisal.fromJson({
          ...cues.values,
          if (connection > 0) 'connection': connection,
          if (benefit > 0) 'benefit': benefit,
        }),
        reaction,
        phrase: phrase,
        localReply: pt ? br : en,
        silent: silent,
      );
    }

    switch (text) {
      case 'hello' ||
          'hi' ||
          'hey' ||
          'good morning' ||
          'good afternoon' ||
          'olá' ||
          'ola' ||
          'oi' ||
          'oii' ||
          'bom dia' ||
          'boa tarde' ||
          '👋':
        return local(
          HazeReaction.welcome,
          'Hi! I’m happy to see you.',
          'Oi! Que bom te ver.',
          phrase: ChatPhrase.hello,
          connection: .55,
        );
      case 'thank you' ||
          'thanks' ||
          'thank you so much' ||
          'obrigado' ||
          'obrigada' ||
          'muito obrigado' ||
          'muito obrigada' ||
          'valeu':
        return local(
          HazeReaction.thankful,
          'You’re welcome! I’m glad I could help.',
          'De nada! Fico feliz em ajudar.',
          phrase: ChatPhrase.thanks,
          connection: .7,
        );
      case 'hug' ||
          'hugs' ||
          'hug me' ||
          'i need a hug' ||
          'can i have a hug' ||
          'abraço' ||
          'abraco' ||
          'me abraça' ||
          'quero um abraço' ||
          '🤗' ||
          '🫂':
        return local(
          HazeReaction.hug,
          'One soft robot hug for you.',
          'Um abraço bem macio de robô pra você.',
          phrase: ChatPhrase.hug,
          connection: 1,
        );
      case 'i love you' ||
          'love you' ||
          'te amo' ||
          'eu te amo' ||
          'gosto de você' ||
          '❤️' ||
          '❤' ||
          '💗':
        return local(
          HazeReaction.hug,
          'That makes my little robot heart glow!',
          'Meu coração de robô até brilhou!',
          phrase: ChatPhrase.love,
          connection: 1,
        );
      case 'i did it' ||
          'i won' ||
          'i made it' ||
          'consegui' ||
          'eu consegui' ||
          'ganhei' ||
          'eu ganhei' ||
          '🎉' ||
          '🏆':
        return local(
          HazeReaction.proud,
          'You did it! Let’s celebrate.',
          'Você conseguiu! Vamos comemorar.',
          phrase: ChatPhrase.proud,
          benefit: 1,
        );
      case 'im happy' ||
          'i am happy' ||
          'im excited' ||
          'i feel happy' ||
          'estou feliz' ||
          'tô feliz' ||
          'to feliz' ||
          '😊':
        return local(
          HazeReaction.playful,
          'I’m smiling with you!',
          'Estou sorrindo com você!',
          phrase: ChatPhrase.happy,
          benefit: .85,
        );
      case 'haha' || 'hahaha' || 'hehe' || 'kkk' || 'kkkk' || '😂' || '😄':
        return local(
          HazeReaction.playful,
          'Hee hee! My cheeks are glowing.',
          'Hihi! Minhas bochechas estão brilhando.',
          phrase: ChatPhrase.laugh,
          benefit: .8,
        );
      case 'quiet' ||
          'quiet please' ||
          'i need quiet' ||
          'i need a break' ||
          'silêncio' ||
          'silencio' ||
          'quero silêncio' ||
          'preciso de uma pausa' ||
          '🤫' ||
          'too loud' ||
          'its too loud' ||
          'muito barulho' ||
          'muito alto':
        return local(
          HazeReaction.peaceful,
          'We can be quiet together.',
          'Vamos ficar em silêncio juntos.',
          silent: true,
        );
      case 'i need space' ||
          'i want to be alone' ||
          'leave me alone' ||
          'preciso de espaço' ||
          'quero ficar sozinho' ||
          'quero ficar sozinha':
        return local(
          HazeReaction.peaceful,
          'Okay. I’ll give you space.',
          'Tudo bem. Vou dar um espaço pra você.',
          silent: true,
        );
      case 'im tired' ||
          'i am tired' ||
          'good night' ||
          'goodnight' ||
          'tô cansado' ||
          'tô cansada' ||
          'estou cansado' ||
          'estou cansada' ||
          'boa noite' ||
          '😴':
        return local(
          HazeReaction.peaceful,
          'Let’s rest for a little while.',
          'Vamos descansar um pouquinho.',
          phrase: ChatPhrase.tired,
        );
      case 'im sad' ||
          'i am sad' ||
          'i feel sad' ||
          'im lonely' ||
          'i feel lonely' ||
          'estou triste' ||
          'tô triste' ||
          'to triste' ||
          'me sinto triste' ||
          '😢':
        return local(
          HazeReaction.caring,
          comfortEn,
          comfortPt,
          phrase: ChatPhrase.sad,
        );
      case 'im scared' ||
          'i am scared' ||
          'i feel scared' ||
          'estou com medo' ||
          'tô com medo' ||
          'to com medo':
        return local(
          HazeReaction.caring,
          'I’m here. We can go slowly.',
          'Estou aqui. Podemos ir devagar.',
          phrase: ChatPhrase.scared,
        );
      case 'im frustrated' ||
          'im angry' ||
          'i am angry' ||
          'im mad' ||
          'estou com raiva' ||
          'tô com raiva' ||
          'to com raiva' ||
          '😠':
        return local(
          HazeReaction.caring,
          'It’s okay to feel angry. Want a pause?',
          'Tudo bem sentir raiva. Quer uma pausa?',
          phrase: ChatPhrase.angry,
        );
    }
    if (_company.hasMatch(text)) {
      return local(
        HazeReaction.caring,
        'Of course. I’ll sit here with you.',
        'Claro. Vou ficar aqui com você.',
        phrase: ChatPhrase.company,
        connection: .9,
      );
    }

    final cues = AureaAppraisal.offline(input);
    final reaction = switch (cues) {
      _ when cues['loss'] > 0 || cues['threat'] > 0 => HazeReaction.caring,
      _ when cues['benefit'] > 0 => HazeReaction.proud,
      _ when cues['connection'] > 0 => HazeReaction.caring,
      _ when cues['uncertainty'] > 0 || input.trimRight().endsWith('?') =>
        HazeReaction.curious,
      _ => null,
    };
    return HazeTurn(cues, reaction);
  }

  static final _company = RegExp(
    r'^(?:(?:i am|im) tired )?(?:(?:can|could|will) you )?stay with me(?: for a bit| for a while)?$'
    r'|^(?:(?:tô|to|estou) cansad[oa] )?(?:fica|fique|pode ficar) comigo(?: um pouco| um pouquinho)?$',
  );
}
