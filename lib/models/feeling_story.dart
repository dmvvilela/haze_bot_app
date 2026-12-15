import '../i18n/strings.g.dart';
import 'board_word.dart';
import 'robot_config.dart';

/// Keep each line beside the picture and decision it describes, as on the board.
class StoryLine {
  const StoryLine(this.en, this.pt);
  final String en;
  final String pt;

  String text(String language) => language.startsWith('pt') ? pt : en;
}

/// A possible reading of the scene, never a guess about the player.
enum StoryFeeling {
  sad(BoardWord.sad, RobotExpression.sad),
  angry(BoardWord.angry, RobotExpression.angry),
  scared(BoardWord.scared, RobotExpression.scared),
  excited(BoardWord.excited, RobotExpression.excited),
  happy(BoardWord.happy, RobotExpression.happy),
  both(null, RobotExpression.confused),
  unsure(null, RobotExpression.confused);

  const StoryFeeling(this.picture, this.expression);
  final BoardWord? picture;
  final RobotExpression expression;

  String label(String language) => switch (this) {
    StoryFeeling.both => t.stories.both,
    StoryFeeling.unsure => t.day.unsure,
    _ => picture!.text(language).label,
  };
}

/// The choice changes both the illustration and Haze's words. No ending
/// requires Haze to cheer up, or the player to keep trying.
enum StoryAction {
  bridge(
    StoryLine('Build a bridge', 'Fazer uma ponte'),
    StoryLine(
      'Two blocks here, one across… My little car fits under the bridge!',
      'Dois blocos aqui, um por cima… Meu carrinho passa por baixo da ponte!',
    ),
    RobotExpression.happy,
  ),
  rest(
    StoryLine('Take a break', 'Fazer uma pausa'),
    StoryLine(
      'I’ll leave the blocks here. My cushion is soft. I can build later.',
      'Vou deixar os blocos aqui. Minha almofada é macia. Posso montar depois.',
    ),
    RobotExpression.sleepy,
  ),
  earmuffs(
    StoryLine('Cover my ears', 'Proteger os ouvidos'),
    StoryLine(
      'With my earmuffs on, I can hear a softer beat. Tap, tap, tap.',
      'Com meu abafador, o som fica mais baixinho. Tum, tum, tum.',
    ),
    RobotExpression.happy,
  ),
  meadow(
    StoryLine('Find a quiet spot', 'Ir para um lugar calmo'),
    StoryLine(
      'I found a quiet spot by the flowers. I can hear the leaves.',
      'Achei um cantinho tranquilo perto das flores. Dá pra ouvir as folhas.',
    ),
    RobotExpression.sleepy,
  ),
  close(
    StoryLine('Look closely', 'Olhar de perto'),
    StoryLine(
      'I stay still. The butterfly lands on my hand. Its feet tickle!',
      'Fico bem quietinho. A borboleta pousa na minha mão. Faz cócegas!',
    ),
    RobotExpression.excited,
  ),
  space(
    StoryLine('Give it space', 'Dar espaço'),
    StoryLine(
      'I take a step back. From here I can see it sipping from a flower.',
      'Dou um passo para trás. Daqui vejo a borboleta tomando néctar na flor.',
    ),
    RobotExpression.happy,
  );

  const StoryAction(this.label, this.ending, this.expression);
  final StoryLine label;
  final StoryLine ending;
  final RobotExpression expression;
}

enum FeelingStory {
  blocks(
    StoryLine('The block tower', 'A torre de blocos'),
    StoryLine(
      'I put the last block on top. Wobble, wobble… My tower fell!',
      'Coloquei o último bloco lá em cima. Balançou, balançou… A torre caiu!',
    ),
    RobotExpression.surprised,
    {
      StoryFeeling.sad: StoryLine(
        'I feel sad. I wanted to show my tower to a friend.',
        'Estou triste. Queria mostrar minha torre a um amigo.',
      ),
      StoryFeeling.angry: StoryLine(
        'My hands feel tight. I’m angry. I worked so hard on that tower!',
        'Minhas mãos estão apertadas. Estou com raiva. Deu tanto trabalho!',
      ),
      StoryFeeling.both: StoryLine(
        'I’m sad it fell and angry I have to start over. I can feel both.',
        'Estou triste porque caiu e com raiva de ter que recomeçar. Sinto as duas coisas.',
      ),
      StoryFeeling.unsure: StoryLine(
        'I don’t know yet. I can take my time and look at the blocks.',
        'Ainda não sei. Posso olhar para os blocos com calma.',
      ),
    },
    [StoryAction.bridge, StoryAction.rest],
  ),
  drum(
    StoryLine('The big drum', 'O tambor'),
    StoryLine(
      'Boom, boom! A drum starts up right beside me. It’s so loud!',
      'Tum, tum! Um tambor começou a tocar bem do meu lado. Que som alto!',
    ),
    RobotExpression.surprised,
    {
      StoryFeeling.scared: StoryLine(
        'I feel scared. The first boom made me jump.',
        'Estou com medo. Levei um susto com a primeira batida.',
      ),
      StoryFeeling.excited: StoryLine(
        'I’m excited! My feet want to dance. My ears want less noise.',
        'Estou animado! Meus pés querem dançar. Meus ouvidos querem menos barulho.',
      ),
      StoryFeeling.both: StoryLine(
        'I’m excited about the music and a bit scared of the big booms.',
        'Estou animado com a música e com um pouco de medo do barulhão.',
      ),
      StoryFeeling.unsure: StoryLine(
        'I’m not sure how I feel. I do know I want a softer sound.',
        'Não sei bem o que sinto. Só sei que quero um som mais baixinho.',
      ),
    },
    [StoryAction.earmuffs, StoryAction.meadow],
  ),
  wings(
    StoryLine('Tiny wings', 'Asinhas'),
    StoryLine(
      'A butterfly just flew over the flowers. Now it’s coming my way!',
      'Uma borboleta passou voando pelas flores. Agora vem na minha direção!',
    ),
    RobotExpression.happy,
    {
      StoryFeeling.happy: StoryLine(
        'I’m happy. I love watching those colorful wings.',
        'Estou feliz. Adoro ver essas asas coloridas.',
      ),
      StoryFeeling.scared: StoryLine(
        'I’m a little scared. I’ve never been this close to a butterfly.',
        'Estou com um pouco de medo. Nunca vi uma borboleta tão de perto.',
      ),
      StoryFeeling.both: StoryLine(
        'I’m happy to see it and a little scared it might touch me.',
        'Estou feliz de ver a borboleta e com um pouco de medo que ela encoste em mim.',
      ),
      StoryFeeling.unsure: StoryLine(
        'I don’t have a word for it yet. My tummy feels fluttery too.',
        'Ainda não sei dar um nome. Sinto um friozinho na barriga.',
      ),
    },
    [StoryAction.close, StoryAction.space],
  );

  const FeelingStory(
    this.title,
    this.opening,
    this.expression,
    this.feelings,
    this.actions,
  );

  final StoryLine title;
  final StoryLine opening;
  final RobotExpression expression;
  final Map<StoryFeeling, StoryLine> feelings;
  final List<StoryAction> actions;

  String readAloud(
    String language, {
    StoryFeeling? feeling,
    StoryAction? action,
  }) {
    if (action != null) return action.ending.text(language);
    return [
      (feelings[feeling] ?? opening).text(language),
      if (feeling == null) ...[
        t.stories.feel,
        for (final option in feelings.keys) '${option.label(language)}.',
      ] else ...[
        t.stories.tryWhat,
        for (final choice in actions) '${choice.label.text(language)}.',
      ],
    ].join(' ');
  }
}
