part of 'my_day.dart';

class _Step {
  const _Step(this.id, this.label, this.tint, this.draw);

  final String id;
  final String label;
  final Color tint;
  final Widget Function(double size) draw;
}

Map<String, _Step> _steps(DayStore store) => {
  for (final task in DayTask.values)
    task.name: _Step(
      task.name,
      task.title,
      task.tint,
      (size) => CustomPaint(size: Size.square(size), painter: DayPicture(task)),
    ),
  for (final card in store.cards.cards)
    card.id: _Step(
      card.id,
      card.label,
      card.picture.tint,
      (size) => CardArt(
        picture: card.picture,
        size: size,
        photo: card.photo == null ? null : FileImage(card.photo!),
      ),
    ),
};

/// The button next to Haze always reads Haze's exact words. A step label
/// and the child's board remain separate device-voice actions.
class _DayCaption extends StatelessWidget {
  const _DayCaption(this.line, this.style, {this.align = TextAlign.center});
  final String line;
  final TextStyle? style;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final speaking = context.select((RobotFaceCubit c) => c.state.isSpeaking);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Semantics(
            liveRegion: true,
            child: Text(line, textAlign: align, style: style),
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          color: Theme.of(context).colorScheme.primary,
          tooltip: speaking ? t.board.stopVoice : t.day.readDemo,
          onPressed: speaking
              ? robot.stopBoardSpeech
              : () => robot.readStoryText(line),
          icon: Icon(
            speaking
                ? Icons.stop_circle_outlined
                : Icons.play_circle_outline_rounded,
            size: 30,
          ),
        ),
      ],
    );
  }
}

class _DayFace extends StatelessWidget {
  const _DayFace({
    required this.state,
    required this.robot,
    required this.reply,
    required this.height,
  });
  final RobotFaceState state;
  final RobotFaceCubit robot;
  final String reply;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final face = RepaintBoundary(
      child: HazeFace(
        framed: false,
        look: robot.plus.look,
        state: state,
        voiceLevel: robot.voice.level,
        unmeteredSpeech: robot.voice.unmeteredSpeech,
      ),
    );
    final size = MediaQuery.sizeOf(context);
    if (size.height < 660 && size.width <= size.height) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Row(
          children: [
            SizedBox(width: size.width * .27, height: 70, child: face),
            const SizedBox(width: 8),
            Expanded(
              child: _DayCaption(
                reply,
                theme.textTheme.titleMedium,
                align: TextAlign.start,
              ),
            ),
          ],
        ),
      );
    }
    return Column(
      children: [
        SizedBox(height: height, width: height * 1.65, child: face),
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 2, 8, 10),
          child: _DayCaption(
            reply,
            theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _PictureButton extends StatelessWidget {
  const _PictureButton(this.step, this.size, this.onTap);
  final _Step step;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: colors.onSurface,
        backgroundColor: Color.alphaBlend(
          step.tint.withValues(alpha: .09),
          colors.surface,
        ),
        side: BorderSide(color: step.tint.withValues(alpha: .35)),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        enableFeedback: false,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          step.draw(size),
          const SizedBox(height: 6),
          Text(
            step.label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Grid extends StatelessWidget {
  const _Grid(this.items, this.columns);
  final List<Widget> items;
  final int columns;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, size) {
      final large = MediaQuery.textScalerOf(context).scale(15) > 20;
      final count = large ? math.min(2, columns) : columns;
      final width = (size.maxWidth - 10 * (count - 1)) / count;
      return Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          for (final child in items) SizedBox(width: width, child: child),
        ],
      );
    },
  );
}

class _CheckIn extends StatelessWidget {
  const _CheckIn({required this.language, required this.respond});
  final String language;
  final void Function({BoardWord? feeling, bool unsure}) respond;

  @override
  Widget build(BuildContext context) {
    final small = MediaQuery.sizeOf(context).shortestSide < 360;
    final choicesFirst =
        small || MediaQuery.textScalerOf(context).scale(15) > 20;
    final alternatives = Wrap(
      alignment: WrapAlignment.spaceEvenly,
      spacing: 8,
      children: [
        OutlinedButton.icon(
          onPressed: () => respond(unsure: true),
          icon: const Icon(Icons.question_mark_rounded),
          label: Text(t.day.unsure),
        ),
        TextButton.icon(
          onPressed: () => respond(),
          icon: const Icon(Icons.skip_next_rounded),
          label: Text(t.day.skip),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (choicesFirst) ...[alternatives, const SizedBox(height: 10)],
        _Grid([
          for (final word in BoardWord.values.where(
            (w) => w.group == BoardGroup.feelings,
          ))
            _PictureButton(
              _Step(
                word.name,
                word.text(language).label,
                word.tint,
                (size) => CardArt(picture: word, size: size),
              ),
              small
                  ? 42
                  : MediaQuery.sizeOf(context).shortestSide >= 700
                  ? 86
                  : 60,
              () => respond(feeling: word),
            ),
        ], 3),
        if (!choicesFirst) ...[const SizedBox(height: 16), alternatives],
      ],
    );
  }
}

class _Choices extends StatelessWidget {
  const _Choices({required this.pending, required this.start});
  final List<_Step> pending;
  final ValueChanged<String> start;

  @override
  Widget build(BuildContext context) {
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 700;
    final size = pending.length > 2
        ? (tablet ? 88.0 : 64.0)
        : (tablet ? 132.0 : 96.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.day.choose,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        _Grid([
          for (final step in pending)
            _PictureButton(step, size, () => start(step.id)),
        ], math.min(2, pending.length)),
        const SizedBox(height: 10),
      ],
    );
  }
}

class _CompanionScene extends StatelessWidget {
  final DayGesture? gesture;
  const _CompanionScene({
    required this.gesture,
    required this.task,
    required this.beat,
    required this.reply,
    required this.face,
    required this.maxWidth,
  });

  final DayTask? task;
  final DemoBeat beat;
  final String reply;
  final RobotFaceState face;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final compact = MediaQuery.sizeOf(context).height < 660;
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 700;
    final robot = context.read<RobotFaceCubit>();
    final style = theme.textTheme.titleMedium?.copyWith(
      fontSize: compact
          ? 16
          : tablet
          ? 22
          : 18,
      height: 1.25,
    );
    return Column(
      children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: DayScene(
            task: task,
            gesture: gesture,
            beat: beat,
            face: face,
            look: robot.plus.look,
            voiceLevel: robot.voice.level,
            unmeteredSpeech: robot.voice.unmeteredSpeech,
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: 6,
            vertical: compact ? 6 : 12,
          ),
          child: task == null && gesture == null
              ? Semantics(
                  liveRegion: true,
                  child: Text(reply, textAlign: TextAlign.center, style: style),
                )
              : _DayCaption(reply, style),
        ),
      ],
    );
  }
}

class _Doing extends StatelessWidget {
  const _Doing({
    required this.beat,
    required this.caption,
    required this.demonstrate,
    required this.current,
    required this.next,
    required this.done,
    required this.change,
  });
  final DemoBeat beat;
  final String? caption;
  final VoidCallback? demonstrate;
  final _Step current;
  final _Step? next;
  final VoidCallback done;
  final VoidCallback change;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = MediaQuery.sizeOf(context).shortestSide < 360;
    final robot = context.read<RobotFaceCubit>();

    final copy = t.day;
    final read = IconButton(
      onPressed: () => robot.readBoardText(current.label),
      tooltip: copy.readStep,
      icon: const Icon(Icons.volume_up_outlined),
    );
    final label = Text(
      current.label,
      textAlign: TextAlign.center,
      style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
    );
    final now = Text(
      copy.now,
      style: theme.textTheme.titleMedium?.copyWith(
        color: theme.colorScheme.primary,
      ),
    );
    final complete = FilledButton.icon(
      onPressed: done,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      icon: const Icon(Icons.check_circle_outline),
      label: Text(copy.done, textAlign: TextAlign.center),
    );
    final show = OutlinedButton.icon(
      onPressed: demonstrate,
      style: OutlinedButton.styleFrom(
        enableFeedback: false,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      ),
      icon: Icon(switch (beat) {
        DemoBeat.ready => Icons.play_circle_outline_rounded,
        DemoBeat.trying => Icons.arrow_forward_rounded,
        DemoBeat.finish => Icons.replay_rounded,
      }),
      label: Text(switch (beat) {
        DemoBeat.ready => copy.watch,
        DemoBeat.trying => copy.continueDemo,
        DemoBeat.finish => copy.replayDemo,
      }, textAlign: TextAlign.center),
    );
    final large = MediaQuery.textScalerOf(context).scale(16) > 21;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        HazePanel(
          padding: EdgeInsets.all(small ? 10 : 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (demonstrate != null) ...[
                Row(
                  children: [
                    current.draw(small ? 42 : 54),
                    const SizedBox(width: 6),
                    Expanded(child: Column(children: [now, label])),
                    if (caption == null) read,
                  ],
                ),
                SizedBox(height: small ? 8 : 14),
                if (large) ...[
                  show,
                  const SizedBox(height: 8),
                  complete,
                ] else
                  Row(
                    children: [
                      Expanded(child: show),
                      const SizedBox(width: 8),
                      Expanded(child: complete),
                    ],
                  ),
              ] else ...[
                Stack(
                  alignment: Alignment.topCenter,
                  children: [
                    Column(
                      children: [
                        now,
                        const SizedBox(height: 6),
                        current.draw(small ? 86 : 116),
                      ],
                    ),
                    Positioned(top: 0, right: 0, child: read),
                  ],
                ),
                const SizedBox(height: 8),
                label,
                const SizedBox(height: 18),
                complete,
              ],
            ],
          ),
        ),
        if (next case final step?)
          Padding(
            padding: EdgeInsets.fromLTRB(10, small ? 6 : 12, 10, 4),
            child: Row(
              children: [
                Text(t.day.next, style: theme.textTheme.titleMedium),
                const SizedBox(width: 12),
                step.draw(small ? 34 : 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(step.label, style: theme.textTheme.titleMedium),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: change,
          icon: const Icon(Icons.swap_horiz_rounded),
          label: Text(t.day.switchStep),
        ),
      ],
    );
  }
}

class _DoneSteps extends StatelessWidget {
  const _DoneSteps({required this.done, required this.undo});
  final List<_Step> done;
  final VoidCallback undo;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        for (final step in done)
          Semantics(
            label: step.label,
            checked: true,
            child: Stack(
              children: [
                Padding(padding: const EdgeInsets.all(5), child: step.draw(40)),
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xff39be92),
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        TextButton.icon(
          onPressed: undo,
          icon: const Icon(Icons.undo_rounded),
          label: Text(t.day.undo),
        ),
      ],
    ),
  );
}

class _Reflection extends StatelessWidget {
  const _Reflection({required this.selected, required this.choose});
  final Support? selected;
  final ValueChanged<Support> choose;

  @override
  Widget build(BuildContext context) => HazePanel(
    child: Column(
      children: [
        Text(t.day.helped, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final help in Support.values)
              ChoiceChip(
                label: Text(help.title),
                avatar: Icon(help.icon, size: 20),
                selected: selected == help,
                onSelected: (_) => choose(help),
              ),
          ],
        ),
      ],
    ),
  );
}

extension _SupportText on Support {
  String get title => switch (this) {
    Support.together => t.day.together,
    Support.time => t.day.time,
    Support.quiet => t.day.silence,
  };
  IconData get icon => switch (this) {
    Support.together => Icons.people_alt_outlined,
    Support.time => Icons.timer_outlined,
    Support.quiet => Icons.volume_off_outlined,
  };
}

class _Boundaries extends StatelessWidget {
  const _Boundaries({
    required this.onHelp,
    required this.onBreak,
    required this.onStop,
  });
  final VoidCallback onHelp;
  final VoidCallback? onBreak;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final language = context.read<RobotFaceCubit>().state.config.language;
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 700;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: Row(
        children: [
          for (final (word, action) in [
            (BoardWord.help, onHelp),
            if (onBreak != null) (BoardWord.pause, onBreak!),
            (BoardWord.stop, onStop),
          ])
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 2,
                      vertical: 7,
                    ),
                    foregroundColor: Theme.of(context).colorScheme.onSurface,
                  ),
                  onPressed: action,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CardArt(picture: word, size: tablet ? 44 : 32),
                      Text(
                        word.text(language).label,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
