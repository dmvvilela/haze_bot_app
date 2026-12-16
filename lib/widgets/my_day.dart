import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/board_card.dart';
import '../models/board_word.dart';
import '../models/day_plan.dart';
import '../services/day_store.dart';
import '../services/family_access.dart';
import 'family_screen.dart';
import 'adult.dart';
import '../services/haze_brain.dart';
import '../theme/haze_theme.dart';
import 'board_card_editor.dart';
import 'board_picture.dart';
import 'communication_board.dart';
import 'day_picture.dart';
import 'day_scene.dart';
import 'haze_face.dart';

part 'day_family.dart';
part 'weekly_planner.dart';
part 'day_tiles.dart';

Future<void> openFamilySettings(BuildContext context, {DayStore? store}) async {
  final robot = context.read<RobotFaceCubit>();
  if (robot.inKidsMode || !await askAdult(context) || !context.mounted) return;
  robot.enterBoard();
  try {
    final data = store ?? await DayStore.open();
    if (!context.mounted) return;
    final nav = Navigator.of(context);
    final theme = Theme.of(context);
    final plan = await nav.push<bool>(
      MaterialPageRoute(
        builder: (_) => Theme(
          data: theme,
          child: FamilyScreen(
            plus: robot.plus,
            hasSavedPlans: data.plan.schedule.isNotEmpty,
          ),
        ),
      ),
    );
    if (plan == true && context.mounted) {
      await nav.push<void>(
        MaterialPageRoute(
          builder: (_) => Theme(
            data: theme,
            child: _Planner(
              store: data,
              access: robot.plus.family,
              language: robot.state.config.language,
            ),
          ),
        ),
      );
    }
  } catch (_) {
    if (context.mounted) _error(context);
  } finally {
    robot.leaveBoard();
  }
}

Future<void> openMyDay(BuildContext context) async {
  FocusScope.of(context).unfocus();
  final robot = context.read<RobotFaceCubit>();
  robot.enterBoard();
  try {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(value: robot, child: const MyDay()),
      ),
    );
  } finally {
    robot.leaveBoard();
  }
}

class MyDay extends StatefulWidget {
  const MyDay({super.key, this.openStore = DayStore.open});
  final Future<DayStore> Function() openStore;

  @override
  State<MyDay> createState() => _MyDayState();
}

enum _Moment { routine, feeling, unsure, celebrate }

class _MyDayState extends State<MyDay> with WidgetsBindingObserver {
  DayStore? _store;
  // Keep an internally consistent view while the nested board edits cards.
  // Replace it only after the store has resolved deleted references.
  late Map<String, _Step> _pictures;
  DayPlan get _plan => _store!.plan;
  bool _loading = true;
  bool _saving = false;
  Timer? _midnight;
  late final FamilyAccess _family;
  bool _inFamily = false;
  void _accessChanged() {
    if (mounted &&
        !_inFamily &&
        _store != null &&
        !_saving &&
        !_loading &&
        ModalRoute.of(context)?.isCurrent == true) {
      _refresh();
    }
  }

  // These choices live only on this screen. Nothing about the check-in
  // enters the daily progress record, the conversation or the assistant.
  BoardWord? _feeling;
  _Moment _moment = _Moment.routine;
  bool _checking = false;
  bool? _sessionSounds;
  DemoBeat _beat = DemoBeat.ready;
  bool _shared = false;
  Support? _helped;

  DayStage get _stage => _checking ? DayStage.checkIn : _plan.stage;
  String get _language => context.read<RobotFaceCubit>().state.config.language;

  @override
  void initState() {
    super.initState();
    _family = context.read<RobotFaceCubit>().plus.family
      ..addListener(_accessChanged);
    WidgetsBinding.instance.addObserver(this);
    _open();
  }

  @override
  void dispose() {
    _family.removeListener(_accessChanged);
    _midnight?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _open() async {
    setState(() => _loading = true);
    try {
      _store = await widget.openStore();
      if (!mounted) return;
      final chosen = _plan.selectDay(_family.subscribed);
      if (chosen != _plan) await _store!.save(chosen);
      if (mounted) {
        _pictures = _steps(_store!);
        _schedule();
      }
    } catch (_) {
      _store = null;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _schedule() {
    _midnight?.cancel();
    final now = DateTime.now();
    _midnight = Timer(
      DateTime(now.year, now.month, now.day + 1).difference(now),
      _refresh,
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed &&
        ModalRoute.of(context)?.isCurrent == true) {
      context.read<RobotFaceCubit>().stopBoardSpeech();
    }
    if (state == AppLifecycleState.resumed &&
        _store != null &&
        !_saving &&
        ModalRoute.of(context)?.isCurrent == true) {
      _refresh();
    }
  }

  // A save may finish after the child has left or opened another screen.
  // React once at the point of the choice, never from a rebuild or restore.
  void _react(HazeReaction reaction, String line, {bool narrate = false}) {
    if (ModalRoute.of(context)?.isCurrent != true ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed ||
        _stage == DayStage.resting) {
      return;
    }
    unawaited(
      context.read<RobotFaceCubit>().playDayReaction(
        line,
        reaction,
        sessionSounds: _sessionSounds,
        narrate: narrate,
      ),
    );
  }

  void _showNext(DayTask task) {
    context.read<RobotFaceCubit>().stopBoardSpeech();
    setState(() {
      _moment = _Moment.routine;
      _beat = _beat == DemoBeat.trying ? DemoBeat.finish : DemoBeat.trying;
    });
    _react(
      _beat == DemoBeat.trying ? HazeReaction.curious : HazeReaction.playful,
      task.demonstration(_beat),
      narrate: true,
    );
  }

  void _clearMoment() {
    _beat = DemoBeat.ready;
    _feeling = null;
    _moment = _Moment.routine;
    _shared = _checking = false;
    _helped = null;
  }

  Future<void> _refresh() => _change((plan) => plan);

  Future<void> _change(
    DayPlan Function(DayPlan) edit, [
    VoidCallback? after,
  ]) async {
    if (_saving || !mounted) return;
    context.read<RobotFaceCubit>().stopBoardSpeech();
    final store = _store!;
    final previous = store.plan.date;
    final current = store.plan.current;
    setState(() => _saving = true);
    try {
      await store.refresh(DateTime.now());
      if (!mounted) return;
      _pictures = _steps(store);
      final chosen = store.plan.selectDay(_family.subscribed);
      if (previous != store.plan.date) {
        if (chosen != store.plan) await store.save(chosen);
        _clearMoment();
        return;
      }
      final updated = edit(chosen).selectDay(_family.subscribed);
      if (updated != store.plan) await store.save(updated);
      if (mounted) after?.call();
    } catch (_) {
      if (mounted) _error(context);
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          if (store.plan.current != current ||
              store.plan.stage != DayStage.doing) {
            _beat = DemoBeat.ready;
          }
        });
        _schedule();
      }
    }
  }

  Future<void> _board({bool help = false}) async {
    var pause = false;
    final current = _store?.plan.current;
    final task = DayTask.values.asNameMap()[current];
    final request = task == null
        ? BoardWord.help
        : BoardCard(
            label: BoardWord.help.text(_language).label,
            phrase: task.help,
            picture: BoardWord.help,
            response: CardResponse.caring,
          );
    await openCommunicationBoard(
      context,
      initialChoice: help ? request : null,
      cards: _store?.cards,
      onPause: () => pause = true,
    );
    if (!mounted || _store == null) return;
    if (pause) {
      await _pause();
    } else {
      await _refresh();
    }
  }

  Future<void> _pause() => _change((p) => p.pause(), () {
    _checking = false;
    _moment = _Moment.routine;
  });

  void _respond({BoardWord? feeling, bool unsure = false}) {
    _change((p) => p.started ? p : p.choose(), () {
      _checking = false;
      _moment = _Moment.routine;
      if (feeling != null || unsure) {
        _feeling = feeling;
        _moment = unsure ? _Moment.unsure : _Moment.feeling;
        _shared = false;
        final (reaction, reply) = _greeting(_stage);
        _react(reaction, reply);
      }
    });
  }

  Future<void> _share(BuildContext context) async {
    context.read<RobotFaceCubit>().stopBoardSpeech();
    final date = _plan.date;
    final copy = t.day;
    final note = DayNote(feeling: _feeling, helped: _helped);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(copy.preview),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _NoteContents(note, _language),
            const SizedBox(height: 12),
            Text(copy.privateNote),
            if (_plan.notes.containsKey(_plan.date)) Text(copy.replace),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(t.cards.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(copy.save),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted && _plan.date == date) {
      await _change((p) => p.note(p.date, note), () => _shared = true);
    }
  }

  Future<void> _editPlan(BuildContext context) async {
    final result = await Navigator.push<List<String>>(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: Theme.of(context),
          child: _DayEditor(store: _store!, language: _language),
        ),
      ),
    );
    if (!mounted) return;
    await _change((p) => result == null ? p : p.plan(result), () {
      if (result != null) {
        _moment = _Moment.routine;
        _helped = null;
      }
    });
  }

  Future<void> _week(BuildContext context) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => Theme(
          data: Theme.of(context),
          child: _Week(store: _store!, language: _language),
        ),
      ),
    );
    if (mounted) {
      _shared = _shared && _plan.notes.containsKey(_plan.date);
      await _refresh();
    }
  }

  (HazeReaction, String) _greeting(DayStage stage) {
    final copy = t.day;
    if (stage == DayStage.checkIn) return (HazeReaction.welcome, copy.prompt);
    if (stage == DayStage.resting) return (HazeReaction.peaceful, copy.quiet);
    if (_moment == _Moment.celebrate && _plan.done.isNotEmpty) {
      final last = DayTask.values.asNameMap()[_plan.done.last];
      return (HazeReaction.proud, last?.praise ?? copy.win);
    }
    if (_moment == _Moment.unsure) {
      return (HazeReaction.curious, copy.unsureReply);
    }
    final feeling = _feeling;
    if (_moment == _Moment.feeling && feeling != null) {
      if (feeling == BoardWord.sleepy) {
        return (HazeReaction.peaceful, copy.restOffer);
      }
      return (feeling.reaction, feeling.text(_language).reply);
    }
    return switch (stage) {
      DayStage.finished => (HazeReaction.thankful, copy.finish),
      DayStage.doing => (HazeReaction.caring, copy.sideBySide),
      _ => (
        HazeReaction.welcome,
        _plan.done.isEmpty ? copy.pick : copy.pickNext,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final robot = context.watch<RobotFaceCubit>();
    final state = robot.state;
    final sounds = _sessionSounds ?? state.config.playSounds;
    return Theme(
      data: HazeTheme.of(state.config.isDarkTheme),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(
            title: Text(t.day.title, maxLines: 1),
            centerTitle: true,
            titleSpacing: 4,
            actions: [
              if (robot.canEnableDaySounds)
                IconButton(
                  tooltip: sounds ? t.day.mute : t.day.unmute,
                  onPressed: () {
                    if (sounds) robot.stopBoardSpeech();
                    setState(() => _sessionSounds = !sounds);
                  },
                  icon: Icon(
                    sounds
                        ? Icons.volume_up_rounded
                        : Icons.volume_off_outlined,
                  ),
                ),
              IconButton(
                tooltip: t.board.open,
                onPressed: _loading || _saving ? null : _board,
                icon: const Icon(Icons.grid_view_rounded),
              ),
              if (_store != null && !context.read<RobotFaceCubit>().inKidsMode)
                PopupMenuButton<_FamilyAction>(
                  enabled: !_saving,
                  onOpened: context.read<RobotFaceCubit>().stopBoardSpeech,
                  tooltip: t.day.family,
                  icon: const Icon(Icons.family_restroom_rounded),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: _FamilyAction.plan,
                      child: Text(t.day.edit),
                    ),
                    PopupMenuItem(
                      value: _FamilyAction.family,
                      child: Text(t.planner.name),
                    ),
                    PopupMenuItem(
                      value: _FamilyAction.week,
                      child: Text(t.day.week),
                    ),
                  ],
                  onSelected: (value) async {
                    if (value == _FamilyAction.family) {
                      _inFamily = true;
                      try {
                        await openFamilySettings(context, store: _store);
                      } finally {
                        _inFamily = false;
                      }
                      if (mounted) await _refresh();
                    } else if (value == _FamilyAction.plan) {
                      await _editPlan(context);
                    } else {
                      await _week(context);
                    }
                  },
                ),
            ],
          ),
          body: SafeArea(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _store == null
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(t.day.readError),
                        TextButton(
                          onPressed: _open,
                          child: Text(t.cards.retry),
                        ),
                      ],
                    ),
                  )
                : _body(context, state),
          ),
        ),
      ),
    );
  }

  Widget _body(BuildContext context, RobotFaceState state) {
    final robot = context.read<RobotFaceCubit>();
    final stage = _stage;
    final (reaction, reply) = _greeting(stage);
    final copy = t.day;
    final checking = stage == DayStage.checkIn;
    final resting = stage == DayStage.resting;
    final finished = stage == DayStage.finished;
    final gesture = checking || resting
        ? null
        : switch (_moment) {
            _Moment.feeling => DayGesture.forFeeling(_feeling!),
            _Moment.unsure => DayGesture.wonder,
            _Moment.celebrate => DayGesture.dance,
            _Moment.routine => null,
          };
    final tasks = _pictures;
    final task = stage == DayStage.doing
        ? DayTask.values.asNameMap()[_plan.current]
        : null;
    final caption = task == null || _beat == DemoBeat.ready
        ? null
        : task.demonstration(_beat);
    final children = <Widget>[
      if (checking)
        _CheckIn(language: _language, respond: _respond)
      else if (resting)
        FilledButton.icon(
          onPressed: () => _change((p) => p.resume()),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(copy.resume),
        )
      else ...[
        if (stage == DayStage.doing)
          _Doing(
            current: tasks[_plan.current]!,
            next: tasks[_plan.next],
            beat: _beat,
            caption: caption,
            demonstrate: task == null ? null : () => _showNext(task),
            done: () => _change((p) => p.finishStep(), () {
              _moment = _Moment.celebrate;
              final (reaction, reply) = _greeting(_stage);
              _react(reaction, reply, narrate: _stage == DayStage.finished);
            }),
            change: () =>
                _change((p) => p.choose(), () => _moment = _Moment.routine),
          )
        else if (finished)
          _Reflection(
            selected: _helped,
            choose: (v) {
              robot.stopBoardSpeech();
              setState(() {
                _helped = _helped == v ? null : v;
                _shared = false;
              });
            },
          )
        else if (_plan.steps.isEmpty) ...[
          Text(copy.empty, textAlign: TextAlign.center),
          if (!robot.inKidsMode)
            FilledButton.icon(
              onPressed: () => _editPlan(context),
              icon: const Icon(Icons.add),
              label: Text(copy.edit),
            ),
        ] else
          _Choices(
            pending: [for (final id in _plan.pending) tasks[id]!],
            start: (id) => _change((p) => p.start(id), () {
              _moment = _Moment.routine;
            }),
          ),
        if (_plan.done.isNotEmpty && _plan.current == null)
          _DoneSteps(
            done: [for (final id in _plan.done) tasks[id]!],
            undo: () => _change((p) => p.undo(), () {
              _helped = null;
              _moment = _Moment.routine;
            }),
          ),
        if (!robot.inKidsMode && (_feeling != null || _helped != null))
          TextButton.icon(
            onPressed: _shared ? null : () => _share(context),
            icon: Icon(
              _shared ? Icons.check_rounded : Icons.bookmark_border_rounded,
            ),
            label: Text(_shared ? copy.saved : copy.share),
          ),
        if (finished)
          FilledButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.home_outlined),
            label: Text(copy.home),
          ),
        TextButton.icon(
          onPressed: () {
            robot.stopBoardSpeech();
            setState(() {
              _beat = DemoBeat.ready;
              _checking = true;
            });
          },
          icon: _feeling == null
              ? const Icon(Icons.mood)
              : CardArt(picture: _feeling!, size: 28),
          label: Text(copy.check),
        ),
      ],
    ];
    return AbsorbPointer(
      absorbing: _saving,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final tablet = bounds.maxWidth >= 700 && bounds.maxHeight >= 540;
          final wide =
              (bounds.maxWidth > 650 && bounds.maxHeight < 530) ||
              (tablet && bounds.maxWidth > bounds.maxHeight);
          // Reserve room for the caption and pinned controls. On short
          // phones, keep the next picture above the bottom edge too.
          final sceneWidth = switch (bounds.maxHeight) {
            final h when wide => (h - 150) * 1.8,
            final h when h < 525 && !resting => (h - 335) * 1.8,
            final h => h * (tablet ? .68 : .63),
          };
          final face = task != null || resting || gesture != null
              ? _CompanionScene(
                  gesture: gesture,
                  task: task,
                  beat: _beat,
                  reply: caption ?? reply,
                  face: RobotFaceState(
                    config: state.config,
                    isSpeaking: state.isSpeaking,
                    isBlinking: state.isBlinking,
                    reaction: resting || _moment != _Moment.routine
                        ? reaction
                        : null,
                  ),
                  maxWidth: sceneWidth.clamp(195.0, tablet ? 820.0 : 460.0),
                )
              : _DayFace(
                  height:
                      (bounds.maxHeight *
                              (wide
                                  ? .39
                                  : tablet
                                  ? .26
                                  : .21))
                          .clamp(90.0, tablet ? 340.0 : 190.0),
                  state: state.copyWith(
                    brainStatus: BrainStatus.idle,
                    reaction: reaction,
                  ),
                  robot: robot,
                  reply: reply,
                );
          final actions = _Boundaries(
            onHelp: () => _board(help: true),
            onBreak: resting ? null : _pause,
            onStop: () => Navigator.of(context).pop(),
          );
          Widget list(bool withFace) {
            const insets = EdgeInsets.symmetric(horizontal: 16, vertical: 8);
            if (task != null) {
              // Bring Haze back into view after a tap at large text sizes.
              // Keeping the scene mounted prevents a scroll from replaying it.
              return SingleChildScrollView(
                key: ValueKey((task, _beat)),
                padding: insets,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [if (withFace) face, ...children],
                ),
              );
            }
            return ListView(
              shrinkWrap: tablet,
              key: ValueKey((stage, _plan.done.length)),
              padding: insets,
              children: [if (withFace) face, ...children],
            );
          }

          return Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: wide
                  ? 1220
                  : tablet
                  ? 860
                  : 740,
              child: wide
                  ? Row(
                      children: [
                        Expanded(
                          child: Column(
                            children: [
                              Expanded(
                                child: Center(
                                  child: SingleChildScrollView(child: face),
                                ),
                              ),
                              actions,
                            ],
                          ),
                        ),
                        Expanded(child: Center(child: list(false))),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(
                          child: tablet
                              ? Align(
                                  alignment: const Alignment(0, -.16),
                                  child: list(true),
                                )
                              : list(true),
                        ),
                        actions,
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }
}

void _error(BuildContext context) {
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(t.day.writeError)));
}
