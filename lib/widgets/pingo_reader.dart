import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/feeling_story.dart';
import '../models/pingo_story.dart';
import '../theme/haze_theme.dart';
import 'communication_board.dart';
import 'pingo_scene.dart';
import 'story_controls.dart';

/// One play session. A choice never leaves the reader or changes Haze's mood.
class PingoReader extends StatefulWidget {
  const PingoReader({super.key});
  static const title = 'Haze Bot & Pingo';

  @override
  State<PingoReader> createState() => _PingoReaderState();
}

class _PingoReaderState extends State<PingoReader>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _path = [const PingoBeat()];
  late final AnimationController _motion = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1280),
    value: 1,
  );
  late final RobotFaceCubit _robot;
  late bool _sounds;
  PingoBeat get _beat => _path.last;
  PingoPage get _page => _beat.page;
  bool get _gentle =>
      _robot.state.config.gentleMotion ||
      MediaQuery.disableAnimationsOf(context);
  bool get _canExit =>
      _path.length == 1 || _page == PingoPage.end || _page == PingoPage.pause;

  // A tap outside Kids mode can opt in for just this story. Neither the
  // global mute nor the handoff settings can be overridden by a child.
  bool get _canPlay {
    final config = _robot.state.config;
    return config.soundEnabled && (!_robot.inKidsMode || config.playSounds);
  }

  @override
  void initState() {
    super.initState();
    _robot = context.read<RobotFaceCubit>();
    _sounds = _robot.state.config.playSounds;
    WidgetsBinding.instance.addObserver(this);
    _sound();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _motion.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      _robot.stopBoardSpeech();
      _motion.stop();
    }
  }

  void _sound() {
    final cue = _page.sound;
    if (cue != null && _sounds && _canPlay && !_robot.state.isSpeaking) {
      _robot.sounds.cue(cue);
    }
  }

  void _toggleSound() {
    setState(() => _sounds = !_sounds);
    if (_sounds) {
      _sound();
    } else {
      _robot.sounds.stopCue();
    }
  }

  void _choose(PingoChoice choice) {
    _robot.stopBoardSpeech();
    final x = _beat.ballX(_gentle ? 1 : _motion.value);
    final quiet = choice == PingoChoice.pause || choice == PingoChoice.done;
    setState(() {
      if (quiet) _path.clear();
      if (choice == PingoChoice.restart) {
        _path
          ..clear()
          ..add(const PingoBeat());
      } else {
        _path.add(PingoBeat(choice, x));
      }
    });
    if (quiet || _gentle) {
      _motion.value = 1;
    } else {
      _motion.forward(from: 0);
    }
    if (!quiet) {
      _sound();
      _robot.touch();
    }
  }

  void _back() {
    if (_canExit) {
      Navigator.pop(context);
    } else {
      _robot.stopBoardSpeech();
      _motion.value = 1;
      setState(_path.removeLast);
    }
  }

  Future<void> _board() async {
    _motion.stop();
    var pause = false;
    await openCommunicationBoard(context, onPause: () => pause = true);
    if (!mounted) return;
    if (pause) {
      if (_page != PingoPage.pause && _page != PingoPage.end) {
        _choose(PingoChoice.pause);
      }
    } else if (!_gentle && !_motion.isCompleted) {
      _motion.forward();
    }
  }

  @override
  Widget build(BuildContext context) {
    final config = context.select((RobotFaceCubit c) => c.state.config);
    final language = config.language;
    final gentle = _gentle;
    final soundLabel = _sounds
        ? const StoryLine('Mute Haze sounds', 'Silenciar os sons do Haze')
        : const StoryLine('Turn on Haze sounds', 'Ativar os sons do Haze');
    final scene = AnimatedBuilder(
      animation: _motion,
      builder: (_, _) =>
          PingoScene(beat: _beat, progress: gentle ? 1 : _motion.value),
    );
    final controls = StoryControls(
      narration: _page.readAloud(language),
      end: _page == PingoPage.end,
    );
    return Theme(
      data: HazeTheme.of(config.isDarkTheme),
      child: PopScope<void>(
        canPop: _canExit,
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
            titleSpacing: 0,
            title: const FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(PingoReader.title),
            ),
            actions: [
              if (_canPlay)
                IconButton(
                  tooltip: soundLabel.text(language),
                  onPressed: _toggleSound,
                  icon: Icon(
                    _sounds
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_rounded,
                  ),
                ),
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
                final sideBySide =
                    size.maxWidth >= 620 &&
                    size.maxWidth > size.maxHeight * 1.28;
                final compact = size.maxHeight < 600;
                final gap = compact ? 10.0 : 20.0;
                final picture = Padding(
                  padding: EdgeInsets.symmetric(horizontal: gap),
                  child: scene,
                );
                final page = SingleChildScrollView(
                  key: ValueKey(_page),
                  padding: EdgeInsets.symmetric(vertical: gap),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!sideBySide) ...[picture, SizedBox(height: gap)],
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: gap),
                        child: _PingoChoices(
                          page: _page,
                          language: language,
                          compact: compact,
                          onTap: _choose,
                        ),
                      ),
                    ],
                  ),
                );
                return Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: sideBySide ? 1360 : 1024,
                    ),
                    child: sideBySide
                        ? Row(
                            children: [
                              Expanded(
                                flex: 6,
                                child: Column(
                                  children: [
                                    Expanded(child: Center(child: picture)),
                                    controls,
                                  ],
                                ),
                              ),
                              Expanded(flex: 5, child: Center(child: page)),
                            ],
                          )
                        : Column(
                            children: [
                              Expanded(child: Center(child: page)),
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
}

class _PingoChoices extends StatelessWidget {
  const _PingoChoices({
    required this.page,
    required this.language,
    required this.compact,
    required this.onTap,
  });
  final PingoPage page;
  final String language;
  final bool compact;
  final ValueChanged<PingoChoice> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tablet = MediaQuery.sizeOf(context).shortestSide >= 700;
    final large = MediaQuery.textScalerOf(context).scale(16) > 22;
    final gap = compact ? 8.0 : 14.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            children: [
              Text(
                page.title.text(language),
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontSize: tablet
                      ? 32
                      : compact
                      ? 20
                      : 24,
                  fontWeight: FontWeight.w800,
                  height: 1.16,
                ),
              ),
              SizedBox(height: gap * .5),
              Text(
                page.line.text(language),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: tablet
                      ? 22
                      : compact
                      ? 15
                      : 17,
                  height: 1.28,
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: gap * 1.45),
        LayoutBuilder(
          builder: (context, size) {
            final stack = (large && size.maxWidth < 600) || size.maxWidth < 275;
            final cards = [
              for (final choice in page.choices)
                _card(context, choice, stack, tablet),
            ];
            if (stack) {
              return Column(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: cards,
              );
            }
            // A wrapped label gives every target the same extra height.
            return ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: 280.0 * cards.length + gap * (cards.length - 1),
              ),
              child: IntrinsicHeight(
                child: Row(
                  spacing: gap,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [for (final card in cards) Expanded(child: card)],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _card(
    BuildContext context,
    PingoChoice choice,
    bool stack,
    bool tablet,
  ) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final (icon, tint) = switch (choice) {
      PingoChoice.roll || PingoChoice.again => (null, Colors.teal),
      PingoChoice.watch ||
      PingoChoice.wait => (Icons.visibility_rounded, Colors.orange),
      PingoChoice.pause => (Icons.pause_circle_filled_rounded, Colors.indigo),
      PingoChoice.space => (Icons.open_in_full_rounded, Colors.teal),
      PingoChoice.sit => (Icons.eco_rounded, Colors.orange),
      PingoChoice.ready => (Icons.favorite_rounded, Colors.pink),
      PingoChoice.done => (Icons.check_circle_rounded, Colors.indigo),
      PingoChoice.restart => (Icons.replay_rounded, Colors.teal),
    };
    final iconSize = tablet
        ? 52.0
        : compact
        ? 34.0
        : 40.0;
    final picture = icon == null
        ? SizedBox.square(
            dimension: iconSize,
            child: Center(child: PingoScene.ball(iconSize * .86)),
          )
        : Icon(
            icon,
            size: iconSize,
            color: dark ? tint.shade200 : tint.shade800,
          );
    final label = Text(
      choice.label.text(language),
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: tablet
            ? 20
            : compact
            ? 14
            : 16,
        height: 1.15,
        fontWeight: FontWeight.bold,
      ),
    );
    return OutlinedButton(
      style: OutlinedButton.styleFrom(
        enableFeedback: false,
        minimumSize: Size(
          0,
          stack
              ? 62
              : tablet
              ? 144
              : compact
              ? 96
              : 116,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 5,
          vertical: compact ? 7 : 12,
        ),
        foregroundColor: colors.onSurface,
        side: BorderSide(color: tint.withValues(alpha: .46), width: 1.5),
        backgroundColor: Color.alphaBlend(
          tint.withValues(alpha: dark ? .24 : .13),
          colors.surface,
        ),
      ),
      onPressed: () => onTap(choice),
      child: stack
          ? Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                picture,
                const SizedBox(width: 10),
                Flexible(child: label),
              ],
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                picture,
                const SizedBox(height: 6),
                Expanded(child: Center(child: label)),
              ],
            ),
    );
  }
}
