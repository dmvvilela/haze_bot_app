import '../services/sound_service.dart';
import 'feeling_story.dart';

/// A short conversation through movement. Only an explicit invitation
/// offers the ball again. Both friends can stop without finishing a game.
enum PingoChoice {
  roll(StoryLine('Roll it', 'Rolar a bola')),
  watch(StoryLine('Watch', 'Observar')),
  pause(StoryLine('I need a break', 'Quero uma pausa')),
  again(StoryLine('Roll again', 'Rolar de novo')),
  wait(StoryLine('Wait', 'Esperar')),
  space(StoryLine('Give him space', 'Dar espaço')),
  sit(StoryLine('Sit quietly', 'Ficar em silêncio')),
  ready(StoryLine('I’m ready', 'Já quero voltar')),
  done(StoryLine('All done', 'Terminei')),
  restart(StoryLine('Play again', 'Recomeçar'));

  const PingoChoice(this.label);
  final StoryLine label;

  PingoPage get next => switch (this) {
    roll => PingoPage.toss,
    watch => PingoPage.invite,
    pause => PingoPage.pause,
    again || wait => PingoPage.turn,
    space => PingoPage.room,
    sit => PingoPage.still,
    ready => PingoPage.theirTurn,
    done => PingoPage.end,
    restart => PingoPage.meeting,
  };
}

enum PingoPose { bow, turn, rest }

enum PingoPage {
  meeting(
    StoryLine('Pingo bows by the ball.', 'Pingo se abaixa perto da bola.'),
    StoryLine(
      'Front paws down, bottom up. Maybe he wants to play?',
      'Patas da frente no chão, bumbum pro alto. Será que ele quer brincar?',
    ),
    PingoPose.bow,
    HazeSound.greet,
    [PingoChoice.roll, PingoChoice.watch, PingoChoice.pause],
  ),
  invite(
    StoryLine('A little nudge!', 'Um empurrãozinho!'),
    StoryLine(
      'Pingo rolls the ball toward Haze.',
      'Pingo rola a bola para o Haze.',
    ),
    PingoPose.bow,
    HazeSound.aha,
    [PingoChoice.roll, PingoChoice.wait, PingoChoice.pause],
  ),
  toss(
    StoryLine('Back to Haze!', 'Voltou pro Haze!'),
    StoryLine(
      'Pingo nudges the ball back and bows again.',
      'Pingo devolve a bola e se abaixa de novo.',
    ),
    PingoPose.bow,
    HazeSound.giggle,
    [PingoChoice.again, PingoChoice.wait, PingoChoice.pause],
  ),
  turn(
    StoryLine('Pingo turns away.', 'Pingo virou de lado.'),
    StoryLine(
      'The ball is still. Maybe Pingo needs a break.',
      'A bola parou. Talvez o Pingo queira uma pausa.',
    ),
    PingoPose.turn,
    HazeSound.ponder,
    [PingoChoice.space, PingoChoice.sit, PingoChoice.pause],
  ),
  pause(
    StoryLine('You asked for a break.', 'Você pediu uma pausa.'),
    StoryLine(
      'Haze stops. You can stay here as long as you like.',
      'O Haze parou. Você pode ficar aqui o tempo que quiser.',
    ),
    PingoPose.rest,
    null,
    [PingoChoice.ready, PingoChoice.done],
  ),
  theirTurn(
    StoryLine('You’re ready. Is Pingo?', 'Você já quer voltar. E o Pingo?'),
    StoryLine('He looks away from the ball.', 'Ele desviou o olhar da bola.'),
    PingoPose.turn,
    HazeSound.ponder,
    [PingoChoice.space, PingoChoice.sit, PingoChoice.done],
  ),
  room(
    StoryLine('A little more room.', 'Um pouco mais de espaço.'),
    StoryLine(
      'Haze moves back. Pingo settles in the shade.',
      'O Haze se afasta. Pingo descansa na sombra.',
    ),
    PingoPose.rest,
    HazeSound.hum,
    [PingoChoice.done, PingoChoice.restart],
  ),
  still(
    StoryLine('A quiet moment.', 'Um momento de calma.'),
    StoryLine(
      'Haze stays still. Pingo rests under the tree.',
      'O Haze fica quietinho. Pingo descansa embaixo da árvore.',
    ),
    PingoPose.rest,
    HazeSound.hum,
    [PingoChoice.done, PingoChoice.restart],
  ),
  end(
    StoryLine('All done.', 'Acabou.'),
    StoryLine('The ball can wait.', 'A bola pode esperar.'),
    PingoPose.rest,
    null,
    [PingoChoice.restart],
  );

  const PingoPage(this.title, this.line, this.pose, this.sound, this.choices);
  final StoryLine title;
  final StoryLine line;
  final PingoPose pose;
  final HazeSound? sound;
  final List<PingoChoice> choices;

  String readAloud(String language) => [
    title.text(language),
    line.text(language),
    for (final choice in choices) '${choice.label.text(language)}.',
  ].join(' ');
}
