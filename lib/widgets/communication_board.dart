import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_word.dart';
import '../services/haze_brain.dart';
import '../theme/haze_theme.dart';
import 'board_picture.dart';
import 'haze_face.dart';

Future<void> openCommunicationBoard(BuildContext context) async {
  FocusScope.of(context).unfocus();
  final robot = context.read<RobotFaceCubit>();
  robot.enterBoard();
  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) =>
            BlocProvider.value(value: robot, child: const CommunicationBoard()),
      ),
    );
  } finally {
    robot.leaveBoard();
  }
}

class CommunicationBoard extends StatefulWidget {
  const CommunicationBoard({super.key});

  @override
  State<CommunicationBoard> createState() => _CommunicationBoardState();
}

class _CommunicationBoardState extends State<CommunicationBoard> {
  BoardGroup _group = BoardGroup.feelings;
  BoardWord? _choice;

  void _select(BoardWord? word) {
    context.read<RobotFaceCubit>().stopBoardSpeech();
    setState(() => _choice = word);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RobotFaceCubit>().state;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final strings = t.board;
    final theme = HazeTheme.of(state.config.isDarkTheme);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            strings.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          toolbarHeight: scale > 1.4 ? 100 : 56,
          actions: [
            IconButton(
              tooltip: strings.clear,
              onPressed: _choice == null ? null : () => _select(null),
              icon: const Icon(Icons.backspace_outlined),
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, size) {
              final wide =
                  size.maxWidth >= 600 && size.maxWidth > size.maxHeight;
              final width = math.min(size.maxWidth, wide ? 960.0 : 580.0);
              final height = size.maxHeight;
              final inset = width < 370 ? 12.0 : 18.0;
              final gap = height < 590 ? 8.0 : 12.0;
              final compact =
                  !wide && (height < 615 || scale > 1.25 || width < 355);
              final faceHeight = wide
                  ? (height * .43).clamp(104.0, 240.0)
                  : compact
                  ? (height * .22).clamp(80.0, 144.0)
                  : (height * .25).clamp(105.0, 226.0);
              final core = _Tiles(
                group: BoardGroup.core,
                choice: _choice,
                language: state.config.language,
                pictureSize: (height * .06).clamp(32.0, 50.0),
                select: _select,
              );
              final conversation = [
                _Companion(
                  state: state,
                  choice: _choice,
                  height: faceHeight,
                  compact: compact,
                ),
                if (!compact) _Message(state: state, choice: _choice),
              ];
              final pictures = [
                _Categories(
                  group: _group,
                  select: (category) => setState(() => _group = category),
                ),
                SizedBox(height: gap),
                _Tiles(
                  group: _group,
                  choice: _choice,
                  language: state.config.language,
                  pictureSize: wide
                      ? ((height - 184) / 2).clamp(48.0, 102.0)
                      : ((height - faceHeight - (compact ? 282 : 372)) / 2)
                            .clamp(44.0, 108.0),
                  select: _select,
                ),
              ];
              Widget section(List<Widget> children) => SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: children,
                ),
              );

              return Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  width: width,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(inset, 0, inset, gap),
                    child: wide
                        ? Row(
                            children: [
                              Expanded(
                                flex: 4,
                                child: section([
                                  ...conversation,
                                  SizedBox(height: gap),
                                  core,
                                ]),
                              ),
                              const SizedBox(width: 20),
                              Expanded(flex: 5, child: section(pictures)),
                            ],
                          )
                        : Column(
                            children: [
                              // The current phrase and the four essentials stay
                              // within reach when enlarged pictures scroll.
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: height * .44,
                                ),
                                child: section(conversation),
                              ),
                              SizedBox(height: gap + 4),
                              Expanded(child: section(pictures)),
                              SizedBox(height: gap),
                              ConstrainedBox(
                                constraints: BoxConstraints(
                                  maxHeight: height * .39,
                                ),
                                child: section([core]),
                              ),
                            ],
                          ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Companion extends StatelessWidget {
  const _Companion({
    required this.state,
    required this.choice,
    required this.height,
    required this.compact,
  });
  final RobotFaceState state;
  final BoardWord? choice;
  final double height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final config = state.config;
    final colors = Theme.of(context).colorScheme;
    final reply = choice?.text(config.language).reply ?? t.board.prompt;
    return Row(
      children: [
        Expanded(
          flex: compact ? 5 : 9,
          child: SizedBox(
            height: height,
            child: RepaintBoundary(
              child: HazeFace(
                framed: false,
                look: robot.plus.look,
                state: state.copyWith(
                  brainStatus: BrainStatus.idle,
                  reaction: choice?.reaction ?? HazeReaction.welcome,
                ),
                unmeteredSpeech: robot.voice.unmeteredSpeech,
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 11,
          child: compact
              ? _Message(state: state, choice: choice)
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(22),
                        topRight: Radius.circular(22),
                        bottomRight: Radius.circular(22),
                        bottomLeft: Radius.circular(4),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 13,
                      ),
                      child: Text(
                        reply,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 16,
                          height: 1.28,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({required this.state, required this.choice});
  final RobotFaceState state;
  final BoardWord? choice;

  @override
  Widget build(BuildContext context) {
    final robot = context.read<RobotFaceCubit>();
    final colors = Theme.of(context).colorScheme;
    final selected = choice;
    final phrase = selected?.text(state.config.language).phrase;
    final speaking = state.isSpeaking;
    final action = speaking ? t.board.stopVoice : t.board.say;
    final icon = speaking ? Icons.stop_rounded : Icons.volume_up_rounded;
    final onPressed = selected == null
        ? null
        : speaking
        ? robot.stopBoardSpeech
        : () => robot.sayBoardWord(selected);
    return HazePanel(
      padding: const EdgeInsets.fromLTRB(16, 10, 10, 10),
      child: LayoutBuilder(
        builder: (context, size) {
          final compact =
              size.maxWidth < 270 ||
              MediaQuery.textScalerOf(context).scale(14) > 18;
          return Row(
            children: [
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    phrase ?? t.board.placeholder,
                    style: TextStyle(
                      color: phrase != null
                          ? colors.onSurface
                          : colors.onSurfaceVariant,
                      fontSize: phrase != null ? 20 : 17,
                      height: 1.22,
                      fontWeight: phrase != null
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (compact || speaking)
                IconButton.filled(
                  tooltip: action,
                  onPressed: onPressed,
                  icon: Icon(icon),
                )
              else
                FilledButton.icon(
                  onPressed: onPressed,
                  icon: Icon(icon),
                  label: Text(
                    action,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: onPressed == null
                          ? colors.onSurfaceVariant
                          : colors.onPrimary,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _Categories extends StatelessWidget {
  const _Categories({required this.group, required this.select});
  final BoardGroup group;
  final ValueChanged<BoardGroup> select;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final large = MediaQuery.textScalerOf(context).scale(15) > 19;
    final buttons = [
      for (final (item, label) in [
        (BoardGroup.feelings, t.board.feelings),
        (BoardGroup.needs, t.board.needs),
        (BoardGroup.activities, t.board.activities),
      ])
        Semantics(
          selected: item == group,
          child: TextButton(
            onPressed: () => select(item),
            style: TextButton.styleFrom(
              foregroundColor: item == group
                  ? colors.onPrimary
                  : colors.onSurfaceVariant,
              backgroundColor: item == group
                  ? colors.primary
                  : Colors.transparent,
              minimumSize: const Size(48, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: large ? 14 : 2,
                vertical: 6,
              ),
              textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(label, textAlign: TextAlign.center),
          ),
        ),
    ];
    if (large) {
      return Wrap(alignment: WrapAlignment.center, children: buttons);
    }
    return Row(
      children: [for (final button in buttons) Expanded(child: button)],
    );
  }
}

class _Tiles extends StatelessWidget {
  const _Tiles({
    required this.group,
    required this.choice,
    required this.language,
    required this.pictureSize,
    required this.select,
  });
  final BoardGroup group;
  final BoardWord? choice;
  final String language;
  final double pictureSize;
  final ValueChanged<BoardWord> select;

  @override
  Widget build(BuildContext context) {
    final core = group == BoardGroup.core;
    final words = BoardWord.values
        .where((word) => word.group == group)
        .toList();
    return LayoutBuilder(
      builder: (context, bounds) {
        final small = bounds.maxWidth < 250;
        final largeText = MediaQuery.textScalerOf(context).scale(15) > 19;
        final columns = largeText || small
            ? 2
            : core
            ? 4
            : 3;
        final gap = core ? 7.0 : 10.0;
        final width = (bounds.maxWidth - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final word in words)
              SizedBox(
                width: width,
                child: _Tile(
                  word: word,
                  text: word.text(language),
                  selected: word == choice,
                  size: pictureSize,
                  horizontal: core && columns == 2,
                  onTap: () => select(word),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.word,
    required this.text,
    required this.selected,
    required this.size,
    required this.horizontal,
    required this.onTap,
  });
  final BoardWord word;
  final BoardText text;
  final bool selected;
  final double size;
  final bool horizontal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final core = word.group == BoardGroup.core;
    final accent = dark
        ? word.tint
        : Color.lerp(word.tint, HazeTheme.ink, .48)!;
    final radius = BorderRadius.circular(core ? 18 : 22);
    final picture = CustomPaint(
      painter: BoardPicture(word, light: !dark),
      size: Size.square(size),
    );
    final label = Text(
      text.label,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: core ? 14 : 15,
        fontWeight: FontWeight.w600,
        color: colors.onSurface,
      ),
    );
    return Semantics(
      button: true,
      selected: selected,
      label: text.phrase,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Color.alphaBlend(
          word.tint.withValues(
            alpha: selected
                ? .24
                : core
                ? .12
                : .07,
          ),
          colors.surface,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected ? accent : accent.withValues(alpha: .2),
            width: selected ? 2.5 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          enableFeedback: false,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Padding(
                padding: EdgeInsets.symmetric(
                  vertical: core ? 10 : 12,
                  horizontal: 4,
                ),
                child: horizontal
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          picture,
                          const SizedBox(width: 6),
                          Flexible(child: label),
                        ],
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [picture, const SizedBox(height: 4), label],
                      ),
              ),
              if (selected)
                Positioned(
                  top: 6,
                  right: 6,
                  child: Icon(
                    Icons.check_circle_rounded,
                    color: accent,
                    size: core ? 15 : 19,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
