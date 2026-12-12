import '../aurea/haze_turn.dart';

enum BoardGroup { feelings, needs, activities, core, mine }

abstract interface class BoardChoice {
  BoardWord get picture;
  HazeReaction get reaction;
  BoardText text(String language);
}

/// The short caption, the speaker's exact words and Haze's visual response.
/// Keeping each translation with its picture makes a language change preserve
/// every position. Only the middle value goes to the speech engine.
class BoardText {
  const BoardText(this.label, this.phrase, this.reply);
  final String label;
  final String phrase;
  final String reply;
}

enum BoardWord implements BoardChoice {
  happy(
    BoardGroup.feelings,
    HazeReaction.playful,
    BoardText('Happy', 'I feel happy.', 'I’m smiling with you!'),
    BoardText('Feliz', 'Estou feliz.', 'Estou sorrindo com você!'),
  ),
  sad(
    BoardGroup.feelings,
    HazeReaction.caring,
    BoardText('Sad', 'I feel sad.', 'I’m here with you.'),
    BoardText('Triste', 'Estou triste.', 'Estou aqui com você.'),
  ),
  angry(
    BoardGroup.feelings,
    HazeReaction.caring,
    BoardText('Angry', 'I feel angry.', 'It’s okay to feel angry.'),
    BoardText('Raiva', 'Estou com raiva.', 'Tudo bem sentir raiva.'),
  ),
  scared(
    BoardGroup.feelings,
    HazeReaction.caring,
    BoardText('Scared', 'I feel scared.', 'We can go slowly.'),
    BoardText('Medo', 'Estou com medo.', 'Podemos ir devagar.'),
  ),
  sleepy(
    BoardGroup.feelings,
    HazeReaction.peaceful,
    BoardText('Sleepy', 'I feel sleepy.', 'Time to rest a little.'),
    BoardText('Sono', 'Estou com sono.', 'Hora de descansar um pouco.'),
  ),
  excited(
    BoardGroup.feelings,
    HazeReaction.proud,
    BoardText('Excited', 'I feel excited!', 'Look at my starry eyes!'),
    BoardText('Animação', 'Que animação!', 'Meus olhos até brilharam!'),
  ),

  water(
    BoardGroup.needs,
    HazeReaction.caring,
    BoardText('Water', 'I want water.', 'You’d like some water.'),
    BoardText('Água', 'Quero água.', 'Você quer água.'),
  ),
  food(
    BoardGroup.needs,
    HazeReaction.caring,
    BoardText('Food', 'I’m hungry.', 'You’d like something to eat.'),
    BoardText('Comida', 'Estou com fome.', 'Você quer comer algo.'),
  ),
  bathroom(
    BoardGroup.needs,
    HazeReaction.caring,
    BoardText('Toilet', 'I need the toilet.', 'You need a bathroom.'),
    BoardText(
      'Banheiro',
      'Preciso ir ao banheiro.',
      'Você precisa ir ao banheiro.',
    ),
  ),
  pause(
    BoardGroup.needs,
    HazeReaction.peaceful,
    BoardText('Break', 'I need a break.', 'We can take a break.'),
    BoardText('Pausa', 'Preciso de uma pausa.', 'Podemos fazer uma pausa.'),
  ),
  quiet(
    BoardGroup.needs,
    HazeReaction.peaceful,
    BoardText('Quiet', 'I need quiet.', 'I’ll be quiet.'),
    BoardText('Silêncio', 'Preciso de silêncio.', 'Vou ficar em silêncio.'),
  ),
  hug(
    BoardGroup.needs,
    HazeReaction.hug,
    BoardText('Hug', 'I want a hug.', 'A soft robot hug for you.'),
    BoardText('Abraço', 'Quero um abraço.', 'Um abraço de robô pra você.'),
  ),

  play(
    BoardGroup.activities,
    HazeReaction.playful,
    BoardText('Play', 'I want to play.', 'What shall we play?'),
    BoardText('Brincar', 'Quero brincar.', 'Do que vamos brincar?'),
  ),
  draw(
    BoardGroup.activities,
    HazeReaction.curious,
    BoardText('Draw', 'I want to draw.', 'Which color first?'),
    BoardText('Desenhar', 'Quero desenhar.', 'Qual cor primeiro?'),
  ),
  music(
    BoardGroup.activities,
    HazeReaction.playful,
    BoardText('Music', 'I want music.', 'Which song do you like?'),
    BoardText('Música', 'Quero ouvir música.', 'De qual música você gosta?'),
  ),
  read(
    BoardGroup.activities,
    HazeReaction.curious,
    BoardText('Read', 'I want to read.', 'Which book would you like?'),
    BoardText('Ler', 'Quero ler.', 'Qual livro você quer?'),
  ),
  outside(
    BoardGroup.activities,
    HazeReaction.welcome,
    BoardText('Outside', 'I want to go outside.', 'You want to go outside.'),
    BoardText('Sair', 'Quero ir lá fora.', 'Você quer ir lá fora.'),
  ),
  together(
    BoardGroup.activities,
    HazeReaction.caring,
    BoardText('Together', 'Please stay with me.', 'I’m here with you.'),
    BoardText('Juntos', 'Fica comigo, por favor.', 'Estou aqui com você.'),
  ),

  yes(
    BoardGroup.core,
    HazeReaction.thankful,
    BoardText('Yes', 'Yes.', 'Okay, yes!'),
    BoardText('Sim', 'Sim.', 'Entendi, sim!'),
  ),
  no(
    BoardGroup.core,
    HazeReaction.caring,
    BoardText('No', 'No.', 'I hear your no.'),
    BoardText('Não', 'Não.', 'Entendi. Você disse não.'),
  ),
  help(
    BoardGroup.core,
    HazeReaction.caring,
    BoardText('Help', 'I need help.', 'Show this to someone nearby.'),
    BoardText('Ajuda', 'Preciso de ajuda.', 'Mostre a alguém por perto.'),
  ),
  stop(
    BoardGroup.core,
    HazeReaction.peaceful,
    BoardText('Stop', 'Please stop.', 'Okay. I’ll stop.'),
    BoardText('Pare', 'Pare, por favor.', 'Tudo bem. Vou parar.'),
  );

  const BoardWord(this.group, this.reaction, this._english, this._portuguese);
  final BoardGroup group;
  @override
  BoardWord get picture => this;
  @override
  final HazeReaction reaction;
  final BoardText _english;
  final BoardText _portuguese;

  @override
  BoardText text(String language) =>
      language.startsWith('pt') ? _portuguese : _english;
}
