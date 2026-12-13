import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_card.dart';
import '../models/board_word.dart';
import '../services/board_card_store.dart';
import '../services/board_photo.dart';
import '../services/haze_brain.dart';
import '../theme/haze_theme.dart';
import 'board_card_editor.dart';
import 'board_picture.dart';
import 'haze_face.dart';

Future<void> openCommunicationBoard(
  BuildContext context, {
  BoardChoice? initialChoice,
  BoardCardStore? cards,
  VoidCallback? onPause,
}) async {
  FocusScope.of(context).unfocus();
  final robot = context.read<RobotFaceCubit>();
  robot.enterBoard();
  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: robot,
          child: CommunicationBoard(
            initialChoice: initialChoice,
            openCards: cards == null ? BoardCardStore.open : () async => cards,
            onPause: onPause,
          ),
        ),
      ),
    );
  } finally {
    robot.leaveBoard();
  }
}

class CommunicationBoard extends StatefulWidget {
  const CommunicationBoard({
    super.key,
    this.openCards = BoardCardStore.open,
    this.pickPhoto = pickBoardPhoto,
    this.initialChoice,
    this.onPause,
  });
  final BoardChoice? initialChoice;
  final VoidCallback? onPause;
  final Future<BoardCardStore> Function() openCards;
  final Future<Uint8List?> Function() pickPhoto;

  @override
  State<CommunicationBoard> createState() => _CommunicationBoardState();
}

class _CommunicationBoardState extends State<CommunicationBoard> {
  BoardGroup _group = BoardGroup.feelings;
  late BoardChoice? _choice = widget.initialChoice;
  BoardCardStore? _store;
  bool _loading = false;
  bool _editing = false;

  void _select(BoardChoice? word) {
    context.read<RobotFaceCubit>().stopBoardSpeech();
    if (word == BoardWord.pause ||
        word == BoardWord.no ||
        word == BoardWord.stop) {
      widget.onPause?.call();
    }
    setState(() {
      _choice = word;
      _editing = false;
    });
  }

  Future<void> _switchTo(BoardGroup group) async {
    setState(() {
      _group = group;
      _editing = false;
    });
    if (group != BoardGroup.mine || _store != null || _loading) return;
    setState(() => _loading = true);
    try {
      _store = await widget.openCards();
    } catch (_) {
      // Preserve the built-in board and offer a retry instead of replacing a
      // collection that could not be read with an empty one.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit({int? index}) async {
    final robot = context.read<RobotFaceCubit>();
    robot.stopBoardSpeech();
    final config = robot.state.config;
    final store = _store!;
    final saved = await Navigator.push<BoardCard>(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: HazeTheme.of(config.isDarkTheme),
          child: BoardCardEditor(
            store: store,
            language: config.language,
            index: index,
            pickPhoto: widget.pickPhoto,
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {
      _editing = false;
      if (saved != null) {
        _choice = saved;
      } else if (_choice is BoardCard && !store.cards.contains(_choice)) {
        _choice = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<RobotFaceCubit>().state;
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final strings = t.board;
    final kids = context.read<RobotFaceCubit>().inKidsMode;
    final theme = HazeTheme.of(state.config.isDarkTheme);
    return Theme(
      data: theme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _editing ? t.cards.manage : strings.title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: theme.colorScheme.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
          centerTitle: true,
          toolbarHeight: scale > 1.4 ? 100 : 56,
          actions: [
            if (!kids &&
                _group == BoardGroup.mine &&
                (_store?.cards.isNotEmpty ?? false))
              IconButton(
                tooltip: _editing ? t.cards.done : t.cards.manage,
                onPressed: () {
                  context.read<RobotFaceCubit>().stopBoardSpeech();
                  setState(() => _editing = !_editing);
                },
                icon: Icon(
                  _editing ? Icons.check_rounded : Icons.edit_outlined,
                ),
              ),
            if (!_editing)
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
              final tablet = size.maxWidth >= 700 && size.maxHeight >= 540;
              final width = math.min(size.maxWidth, wide ? 1220.0 : 760.0);
              final height = size.maxHeight;
              final inset = width < 370 ? 12.0 : 18.0;
              final gap = height < 590 ? 8.0 : 12.0;
              final compact =
                  !wide && (height < 615 || scale > 1.25 || width < 355);
              final faceHeight = wide
                  ? (height * .43).clamp(104.0, tablet ? 320.0 : 240.0)
                  : compact
                  ? (height * .22).clamp(80.0, 144.0)
                  : (height * .25).clamp(105.0, tablet ? 276.0 : 226.0);
              final core = _Tiles(
                group: BoardGroup.core,
                choice: _choice,
                language: state.config.language,
                pictureSize: (height * .06).clamp(32.0, tablet ? 68.0 : 50.0),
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
                _Categories(group: _group, select: _switchTo),
                SizedBox(height: gap),
                if (_group == BoardGroup.mine && _store == null)
                  _loading
                      ? const LinearProgressIndicator()
                      : Column(
                          children: [
                            Text(t.cards.readError),
                            TextButton(
                              onPressed: () => _switchTo(BoardGroup.mine),
                              child: Text(t.cards.retry),
                            ),
                          ],
                        )
                else if (_group == BoardGroup.mine && _store!.cards.isEmpty)
                  kids ? Text(t.family.empty) : _FirstCard(onAdd: _edit)
                else
                  _Tiles(
                    group: _group,
                    cards: _store?.cards ?? const [],
                    onAdd: kids ? null : _edit,
                    edit: _editing ? (index) => _edit(index: index) : null,
                    choice: _choice,
                    language: state.config.language,
                    pictureSize: wide
                        ? ((height - 184) / 2).clamp(
                            48.0,
                            tablet ? 144.0 : 102.0,
                          )
                        : ((height - faceHeight - (compact ? 282 : 372)) / 2)
                              .clamp(44.0, tablet ? 142.0 : 108.0),
                    select: _select,
                  ),
              ];
              Widget section(List<Widget> children, {Key? key}) =>
                  SingleChildScrollView(
                    key: key,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: children,
                    ),
                  );

              return Align(
                alignment: tablet && wide
                    ? Alignment.center
                    : Alignment.topCenter,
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
                              Expanded(
                                flex: 5,
                                child: section(pictures, key: ValueKey(_group)),
                              ),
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
                              Expanded(
                                child: section(pictures, key: ValueKey(_group)),
                              ),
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
  final BoardChoice? choice;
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
  final BoardChoice? choice;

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
        (BoardGroup.mine, t.board.mine),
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
    this.cards = const [],
    this.onAdd,
    this.edit,
  });
  final List<BoardCard> cards;
  final VoidCallback? onAdd;
  final ValueChanged<int>? edit;
  final BoardGroup group;
  final BoardChoice? choice;
  final String language;
  final double pictureSize;
  final ValueChanged<BoardChoice> select;

  @override
  Widget build(BuildContext context) {
    final core = group == BoardGroup.core;
    final personal = group == BoardGroup.mine;
    final List<BoardChoice> words = personal
        ? cards
        : BoardWord.values.where((word) => word.group == group).toList();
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
        // Anchor the first slot even when only one card exists or editing
        // temporarily hides the Add tile.
        return SizedBox(
          width: bounds.maxWidth,
          child: Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final (index, word) in words.indexed)
                SizedBox(
                  width: width,
                  child: _Tile(
                    word: word,
                    text: word.text(language),
                    selected: edit == null && word == choice,
                    editing: edit != null,
                    size: personal
                        ? math.min(pictureSize, width - 20)
                        : pictureSize,
                    horizontal: core && columns == 2,
                    onTap: edit != null
                        ? () => edit!(index)
                        : () => select(word),
                  ),
                ),
              if (personal && edit == null && onAdd != null)
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: width,
                    maxWidth: width,
                    minHeight: math.min(pictureSize, width - 20) + 50,
                  ),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(4),
                    ),
                    onPressed: onAdd,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.add_rounded, size: 32),
                        Text(t.cards.add, textAlign: TextAlign.center),
                      ],
                    ),
                  ),
                ),
            ],
          ),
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
    required this.editing,
    required this.size,
    required this.horizontal,
    required this.onTap,
  });
  final BoardChoice word;
  final BoardText text;
  final bool selected;
  final bool editing;
  final double size;
  final bool horizontal;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final card = word is BoardCard ? word as BoardCard : null;
    final core = card == null && word.picture.group == BoardGroup.core;
    final tint = word.picture.tint;
    final accent = dark ? tint : Color.lerp(tint, HazeTheme.ink, .48)!;
    final radius = BorderRadius.circular(core ? 18 : 22);
    final picture = CardArt(
      picture: word.picture,
      photo: card?.photo == null ? null : FileImage(card!.photo!),
      size: size,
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
      label: editing ? t.cards.editNamed(name: text.label) : text.phrase,
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: Color.alphaBlend(
          tint.withValues(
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
              if (selected || editing)
                Positioned(
                  top: 6,
                  right: 6,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: card == null ? Colors.transparent : colors.surface,
                    ),
                    child: Icon(
                      editing ? Icons.edit_rounded : Icons.check_circle_rounded,
                      color: accent,
                      size: core ? 15 : 19,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FirstCard extends StatelessWidget {
  const _FirstCard({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final copy = t.cards;
    return HazePanel(
      child: Column(
        children: [
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (final (word, angle) in [
                  (BoardWord.food, -.14),
                  (BoardWord.together, 0.0),
                  (BoardWord.outside, .14),
                ])
                  Transform.rotate(
                    angle: angle,
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      padding: const EdgeInsets.all(7),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: word.tint.withValues(alpha: .13),
                        border: Border.all(
                          color: word.tint.withValues(alpha: .35),
                        ),
                      ),
                      child: CardArt(picture: word, size: 38),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Text(
            copy.start,
            style: Theme.of(context).textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            copy.hint,
            style: TextStyle(color: colors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded),
            label: Text(copy.add),
          ),
        ],
      ),
    );
  }
}
