import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_word.dart';
import '../models/feeling_story.dart';
import '../services/sound_service.dart';
import '../theme/haze_theme.dart';
import 'board_card_editor.dart';
import 'board_picture.dart';
import 'communication_board.dart';
import 'story_scene.dart';

/// A story only lasts for this route. Its choices belong to Haze and never
/// enter the player's check-in, Our week, conversation history or preferences.
class StoryReader extends StatefulWidget {
  const StoryReader({super.key, required this.story});
  final FeelingStory story;

  @override
  State<StoryReader> createState() => _StoryReaderState();
}

class _StoryReaderState extends State<StoryReader> with WidgetsBindingObserver {
  StoryFeeling? _feeling;
  StoryAction? _action;
  bool _resting = false;

  FeelingStory get story => widget.story;
  RobotFaceCubit get robot => context.read<RobotFaceCubit>();
  String get language => robot.state.config.language;
  bool get opening => _feeling == null;

  String get _line =>
      (_action?.ending ?? story.feelings[_feeling] ?? story.opening).text(
        language,
      );
  String get _question => opening ? t.stories.feel : t.stories.tryWhat;
  String _label(StoryFeeling feeling) => switch (feeling) {
    StoryFeeling.both => t.stories.both,
    StoryFeeling.unsure => t.day.unsure,
    _ => feeling.picture!.text(language).label,
  };

  String get _narration => [
    _line,
    if (_action == null) ...[
      _question,
      if (opening)
        for (final feeling in story.feelings.keys) '${_label(feeling)}.'
      else
        for (final choice in story.actions) '${choice.label.text(language)}.',
    ],
  ].join(' ');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      robot.stopBoardSpeech();
    }
  }

  void _change({StoryFeeling? feeling, StoryAction? action}) {
    robot.stopBoardSpeech();
    if (action != null) robot.playCue(HazeSound.turn);
    setState(() {
      _feeling = feeling;
      _action = action;
    });
  }

  void _back() {
    if (_resting || opening) {
      Navigator.pop(context);
    } else if (_action != null) {
      _change(feeling: _feeling);
    } else {
      _change();
    }
  }

  Future<void> _board() async {
    var pause = false;
    await openCommunicationBoard(context, onPause: () => pause = true);
    if (pause && mounted) setState(() => _resting = true);
  }

  @override
  Widget build(BuildContext context) {
    final config = context.select((RobotFaceCubit r) => r.state.config);
    final speaking = context.select((RobotFaceCubit r) => r.state.isSpeaking);
    return Theme(
      data: HazeTheme.of(config.isDarkTheme),
      child: PopScope<void>(
        canPop: opening || _resting,
        onPopInvokedWithResult: (popped, _) {
          if (!popped) _back();
        },
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              tooltip: t.stories.previous,
              onPressed: _back,
              icon: const BackButtonIcon(),
            ),
            centerTitle: true,
            title: Text(story.title.text(language)),
            actions: [
              IconButton(
                tooltip: t.board.open,
                onPressed: _board,
                icon: const Icon(Icons.grid_view_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, size) {
                final wide =
                    (size.maxWidth > 640 && size.maxHeight < 520) ||
                    (size.maxWidth >= 700 && size.maxWidth > size.maxHeight);
                final face = RobotFaceState(
                  config: config.copyWith(
                    expression:
                        _action?.expression ??
                        _feeling?.expression ??
                        story.expression,
                  ),
                  isSpeaking:
                      speaking && ModalRoute.of(context)?.isCurrent == true,
                );
                final scene = StoryScene(
                  story: story,
                  face: face,
                  feeling: _feeling,
                  action: _action,
                );
                final contents = _resting
                    ? _rest(context)
                    : _page(context, wide ? null : scene);
                final controls = _controls(context, speaking);
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: wide ? 1220 : 740),
                    child: wide && !_resting
                        ? Row(
                            children: [
                              Expanded(
                                child: Column(
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(12),
                                          child: scene,
                                        ),
                                      ),
                                    ),
                                    controls,
                                  ],
                                ),
                              ),
                              Expanded(child: Center(child: contents)),
                            ],
                          )
                        : Column(
                            children: [
                              Expanded(child: contents),
                              controls,
                            ],
                          ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _rest(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          const CardArt(picture: BoardWord.pause, size: 72),
          const SizedBox(height: 12),
          Text(
            t.day.quiet,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () => setState(() => _resting = false),
            icon: const Icon(Icons.play_arrow_rounded),
            label: Text(t.day.resume),
          ),
        ],
      ),
    ),
  );

  Widget _page(BuildContext context, Widget? scene) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final pictureFeelings = story.feelings.keys.where((f) => f.picture != null);
    final height = MediaQuery.sizeOf(context).height;
    final small = height < 640 && scene != null;
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final (gap, sceneWidth, pictureSize) = switch (height) {
      _ when MediaQuery.sizeOf(context).shortestSide >= 700 => (
        20.0,
        680.0,
        78.0,
      ),
      _ when small => (7.0, 210.0, 38.0),
      < 720 => (10.0, 300.0, 44.0),
      _ => (16.0, 460.0, 56.0),
    };
    final ending = _action != null;
    return SingleChildScrollView(
      key: ValueKey((opening, ending)),
      padding: EdgeInsets.fromLTRB(16, 6, 16, gap),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (scene != null) ...[
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: sceneWidth),
                child: scene,
              ),
            ),
            SizedBox(height: gap),
          ],
          Semantics(
            liveRegion: true,
            child: Text(
              _line,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: small ? 16 : 18,
                height: 1.32,
              ),
            ),
          ),
          SizedBox(height: gap + 4),
          if (!ending) ...[
            Text(
              _question,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontSize: small ? 18 : 20,
                color: colors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: gap),
          ],
          if (opening) ...[
            _Pair([
              for (final f in pictureFeelings)
                _Choice(
                  label: _label(f),
                  tint: f.picture!.tint,
                  onTap: () => _change(feeling: f),
                  picture: CardArt(picture: f.picture!, size: pictureSize),
                ),
            ]),
            const SizedBox(height: 10),
            _Pair([
              for (final f in [StoryFeeling.both, StoryFeeling.unsure])
                _Choice(
                  label: _label(f),
                  onTap: () => _change(feeling: f),
                  horizontal: !large,
                  picture: f == StoryFeeling.both
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            for (final item in pictureFeelings)
                              CardArt(
                                picture: item.picture!,
                                size: small ? 21 : 24,
                              ),
                          ],
                        )
                      : const Icon(Icons.question_mark_rounded),
                ),
            ]),
          ] else if (!ending) ...[
            _Pair([
              for (final choice in story.actions)
                _Choice(
                  label: choice.label.text(language),
                  onTap: () => _change(feeling: _feeling, action: choice),
                  picture: StoryScene(
                    story: story,
                    action: choice,
                    thumbnail: true,
                    face: RobotFaceState(
                      config: robot.state.config.copyWith(
                        expression: choice.expression,
                      ),
                    ),
                  ),
                ),
            ]),
          ] else ...[
            FilledButton.icon(
              onPressed: () => _change(feeling: _feeling),
              icon: const Icon(Icons.alt_route_rounded),
              label: Text(t.stories.different, textAlign: TextAlign.center),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => _change(),
              icon: const Icon(Icons.replay_rounded),
              label: Text(t.stories.again, textAlign: TextAlign.center),
            ),
          ],
        ],
      ),
    );
  }

  Widget _controls(BuildContext context, bool speaking) {
    final colors = Theme.of(context).colorScheme;
    final end = _action != null && !_resting;
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
      child: Row(
        children: [
          if (!_resting) ...[
            Expanded(
              child: _Control(
                label: speaking ? t.board.stopVoice : t.stories.listen,
                icon: speaking
                    ? Icons.stop_circle_outlined
                    : Icons.volume_up_rounded,
                color: colors.primary,
                onTap: speaking
                    ? robot.stopBoardSpeech
                    : () => robot.readBoardText(_narration),
              ),
            ),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: _Control(
              label: end
                  ? t.stories.library
                  : BoardWord.stop.text(language).label,
              icon: end
                  ? Icons.auto_stories_rounded
                  : Icons.stop_circle_rounded,
              color: end ? colors.primary : colors.error,
              onTap: () => Navigator.pop(context),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: children.first),
        const SizedBox(width: 10),
        Expanded(child: children.last),
      ],
    ),
  );
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.picture,
    required this.onTap,
    this.tint,
    this.horizontal = false,
  });
  final String label;
  final Widget picture;
  final VoidCallback onTap;
  final Color? tint;
  final bool horizontal;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final text = Text(
      label,
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        enableFeedback: false,
        foregroundColor: colors.onSurface,
        backgroundColor: tint == null
            ? colors.surface
            : Color.alphaBlend(tint!.withValues(alpha: .1), colors.surface),
        side: BorderSide(
          color: tint?.withValues(alpha: .4) ?? colors.outlineVariant,
        ),
        padding: const EdgeInsets.all(9),
      ),
      child: horizontal
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                picture,
                const SizedBox(width: 6),
                Flexible(child: text),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [picture, const SizedBox(height: 6), text],
            ),
    );
  }
}

class _Control extends StatelessWidget {
  const _Control({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onTap,
    style: OutlinedButton.styleFrom(
      enableFeedback: false,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 23),
        const SizedBox(width: 6),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    ),
  );
}
