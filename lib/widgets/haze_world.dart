import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../aurea/haze_turn.dart';
import '../cubits/robot_face_cubit.dart';
import '../i18n/strings.g.dart';
import '../models/haze_world.dart';
import '../services/world_audio.dart';
import 'world_friends.dart';
import 'world_garden.dart';

/// Sits in the same bounds as the original face. Capture its position before
/// pushing the route, so zooming also works with the split landscape layout.
class WorldButton extends StatelessWidget {
  const WorldButton({super.key});

  Future<void> _open(BuildContext context) async {
    final robot = context.read<RobotFaceCubit>();
    final panel = context.findRenderObject()! as RenderBox;
    final source = panel.localToGlobal(Offset.zero) & panel.size;
    final still =
        robot.state.config.gentleMotion ||
        MediaQuery.disableAnimationsOf(context);
    final route = PageRouteBuilder<void>(
      transitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 880),
      reverseTransitionDuration: still
          ? Duration.zero
          : const Duration(milliseconds: 670),
      pageBuilder: (_, animation, _) => BlocProvider.value(
        value: robot,
        child: WorldScreen(source: source, zoom: animation),
      ),
    );
    robot.enterBoard();
    try {
      await Navigator.of(context).push(route);
    } finally {
      robot.leaveBoard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.topRight,
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: LayoutBuilder(
          builder: (_, bounds) {
            final compact =
                bounds.maxHeight < 260 ||
                MediaQuery.textScalerOf(context).scale(14) > 19;
            if (compact) {
              return IconButton(
                enableFeedback: false,
                tooltip: t.world.title,
                icon: const Icon(Icons.landscape_rounded),
                color: colors.primary,
                onPressed: () => _open(context),
              );
            }
            return TextButton.icon(
              style: TextButton.styleFrom(
                enableFeedback: false,
                minimumSize: const Size(48, 48),
              ),
              onPressed: () => _open(context),
              icon: const Icon(Icons.landscape_rounded),
              label: Text(t.world.title),
            );
          },
        ),
      ),
    );
  }
}

class WorldScreen extends StatefulWidget {
  const WorldScreen({super.key, required this.source, required this.zoom});
  final Rect source;
  final Animation<double> zoom;

  @override
  State<WorldScreen> createState() => _WorldScreenState();
}

class _WorldScreenState extends State<WorldScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final RobotFaceCubit _robot;
  late final WorldAudio _audio;
  late final Ticker _ticker;
  Duration _last = Duration.zero;
  WorldLife? _life;
  bool _paused = false;
  bool _background = false;
  bool? _previewNight;
  bool _night = _isNight();
  bool? _visitMusic, _visitEffects;
  bool get _allowMusic =>
      _robot.state.config.soundEnabled &&
      (!_robot.inKidsMode || _robot.state.config.worldMusic);
  bool get _music =>
      _allowMusic && (_visitMusic ?? _robot.state.config.worldMusic);
  bool get _effects =>
      _robot.canEnableDaySounds &&
      (_visitEffects ?? _robot.state.config.playSounds);

  static bool _isNight() {
    final hour = DateTime.now().hour;
    return hour < 6 || hour >= 19;
  }

  @override
  void initState() {
    super.initState();
    _robot = context.read<RobotFaceCubit>();
    _audio = WorldAudio(_robot.voice);
    widget.zoom.addStatusListener(_routeStatus);
    _ticker = createTicker(_frame);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final layout = WorldLayout(MediaQuery.sizeOf(context));
    final config = _robot.state.config;
    final still =
        config.gentleMotion || MediaQuery.disableAnimationsOf(context);
    if (_life?.still != still) {
      _life = WorldLife(
        layout,
        still: still,
        neverSleep: config.neverSleep,
        onCue: _audio.cue,
      );
    } else {
      _life!.resize(layout);
    }
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() {
      _background = state != AppLifecycleState.resumed;
      _night = _isNight();
      _sync();
    });
  }

  void _sync() {
    if (_life!.still) _paused = false;
    _syncAudio();
    if (_paused || _background || _life!.still) {
      _ticker.stop();
      _life!.release(Offset.zero);
      _life!.putDownBear(cancel: true);
      if (_paused || _background) _robot.stopBoardSpeech();
    } else if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _routeStatus(AnimationStatus status) {
    if (status == AnimationStatus.reverse ||
        status == AnimationStatus.dismissed) {
      unawaited(_audio.dispose());
    }
  }

  void _syncAudio() {
    _audio.update(
      music: _music,
      night: _previewNight ?? _night,
      effects: _effects,
      paused: _paused || _background,
    );
  }

  void _frame(Duration elapsed) {
    final dt = elapsed - _last;
    if (dt.inMicroseconds < 32000) return;
    if (elapsed.inMinutes != _last.inMinutes) {
      _night = _isNight();
      _syncAudio();
    }
    _last = elapsed;
    setState(() => _life!.advance(math.min(.1, dt.inMicroseconds / 1e6)));
  }

  @override
  void dispose() {
    widget.zoom.removeStatusListener(_routeStatus);
    unawaited(_audio.dispose());
    WidgetsBinding.instance.removeObserver(this);
    _ticker.dispose();
    super.dispose();
  }

  void _play(WorldMoment choice) {
    if (_life!.carrying || _life!.held) return;
    _audio.cancelEffect();
    setState(() => _life!.play(choice));
    _react(choice);
  }

  void _dropBear() {
    if (!_life!.carrying) return;
    setState(() => _life!.putDownBear());
    if (_life!.moment != WorldMoment.watch) _react(_life!.moment);
  }

  void _react(WorldMoment choice) {
    final reaction = switch (choice) {
      WorldMoment.hug => HazeReaction.hug,
      WorldMoment.butterfly when !_life!.still => HazeReaction.curious,
      WorldMoment.dance => HazeReaction.playful,
      _ => null,
    };
    if (reaction == null) {
      unawaited(_robot.touch());
      return;
    }
    _robot.playDayReaction(
      reaction.label(_robot.state.config.language),
      reaction,
      sessionSounds: _effects,
    );
  }

  @override
  Widget build(BuildContext context) {
    final life = _life!;
    final l = life.layout;
    final night = _previewNight ?? _night;
    final frozen = _paused || _background;
    final leave = _robot.inKidsMode ? t.world.kids : t.world.home;
    void close() => Navigator.of(context).maybePop();
    Widget target(
      Offset center,
      Size size,
      String label,
      VoidCallback tap, {
      bool ball = false,
      bool teddy = false,
    }) {
      final min = 48 / l.scale;
      return Positioned.fromRect(
        rect: Rect.fromCenter(
          center: center,
          width: math.max(min, size.width),
          height: math.max(min, size.height),
        ),
        child: Semantics(
          button: true,
          label: label,
          hint: teddy ? t.world.teddyHint : null,
          customSemanticsActions: teddy
              ? {
                  CustomSemanticsAction(label: t.world.swing): () =>
                      _play(WorldMoment.ride),
                  CustomSemanticsAction(label: t.world.shareTeddy): () =>
                      _play(WorldMoment.chase),
                }
              : null,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            dragStartBehavior: DragStartBehavior.down,
            onPanStart: ball || teddy
                ? (_) {
                    if (life.held || life.carrying) return;
                    _audio.cancelEffect();
                    setState(teddy ? life.pickUpBear : life.grab);
                  }
                : null,
            onPanUpdate: ball || teddy
                ? (event) => setState(
                    () => teddy
                        ? life.moveBear(event.delta)
                        : life.drag(event.delta),
                  )
                : null,
            onPanEnd: teddy
                ? (_) => _dropBear()
                : ball
                ? (event) => setState(
                    () =>
                        life.release(event.velocity.pixelsPerSecond / l.scale),
                  )
                : null,
            onPanCancel: teddy
                ? () => setState(() => life.putDownBear(cancel: true))
                : ball
                ? () => setState(() => life.release(Offset.zero))
                : null,
          ),
        ),
      );
    }

    final scene = SizedBox.expand(
      child: FittedBox(
        child: SizedBox.fromSize(
          size: l.size,
          child: Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                child: CustomPaint(painter: WorldGarden(l, night)),
              ),
              TickerMode(
                enabled: !frozen && !life.still,
                child: AnimatedBuilder(
                  animation: widget.zoom,
                  builder: (_, _) => WorldFriends(
                    life: life,
                    config: _robot.state.config,
                    look: _robot.plus.look,
                    night: night,
                    stride:
                        life.still ||
                            widget.zoom.status != AnimationStatus.reverse
                        ? 0
                        : math.sin((1 - widget.zoom.value) * math.pi * 4),
                  ),
                ),
              ),
              Positioned.fromRect(
                rect: Rect.fromCircle(
                  center: life.ball,
                  radius: WorldLife.radius,
                ),
                child: WorldBall(life),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: life.carrying
                      ? CustomPaint(painter: CarriedTeddy(life))
                      : null,
                ),
              ),
              target(life.face, const Size(135, 126), leave, close),
              if (!frozen) ...[
                target(
                  l.window + const Offset(0, 29),
                  Size(144 * l.cottageScale, 114 * l.cottageScale),
                  t.world.blocks,
                  () => _play(WorldMoment.blocks),
                ),
                if (!life.neverSleep)
                  target(
                    l.kennel,
                    const Size(67, 60),
                    t.world.nap,
                    () => _play(WorldMoment.nap),
                  ),
                target(
                  life.seat,
                  const Size(70, 56),
                  t.world.dance,
                  () => _play(WorldMoment.dance),
                ),
                target(
                  life.feet - const Offset(0, 12),
                  const Size(94, 54),
                  t.world.dance,
                  () => _play(WorldMoment.dance),
                ),
                target(
                  l.sun,
                  const Size.square(77),
                  night ? t.world.day : t.world.night,
                  () {
                    setState(
                      () => _previewNight = night == _night ? !night : null,
                    );
                    _syncAudio();
                  },
                ),
                target(
                  Offset(life.dogX, l.dog.dy - 38 - life.dogLift),
                  const Size(143, 99),
                  t.world.pingo,
                  () => _play(WorldMoment.fetch),
                ),
                target(
                  l.lily,
                  const Size(79, 64),
                  t.world.fish,
                  () => _play(WorldMoment.fishing),
                ),
                target(
                  l.duck,
                  const Size(84, 64),
                  t.world.duck,
                  () => _play(WorldMoment.duck),
                ),
                target(
                  life.butterfly,
                  const Size.square(56),
                  t.world.butterfly,
                  () => _play(WorldMoment.butterfly),
                ),
                target(
                  life.ball,
                  const Size.square(58),
                  t.world.toss,
                  () => _play(WorldMoment.fetch),
                  ball: true,
                ),
                target(
                  life.bear,
                  const Size(67, 80),
                  t.family.hug,
                  () => _play(WorldMoment.hug),
                  teddy: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
    final controls = SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton.filled(
              tooltip: leave,
              onPressed: close,
              icon: const Icon(Icons.arrow_back_rounded),
            ),
            if (_allowMusic) ...[
              const SizedBox(width: 8),
              IconButton.filled(
                tooltip: _music ? t.world.muteMusic : t.world.playMusic,
                icon: Icon(
                  _music ? Icons.music_note_rounded : Icons.music_off_rounded,
                ),
                onPressed: () {
                  setState(() => _visitMusic = !_music);
                  _syncAudio();
                },
              ),
            ],
            const Spacer(),
            if (_robot.canEnableDaySounds) ...[
              IconButton.filled(
                tooltip: _effects ? t.world.muteEffects : t.world.playEffects,
                icon: Icon(
                  _effects ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                ),
                onPressed: () {
                  setState(() => _visitEffects = !_effects);
                  if (!_effects) {
                    _robot.stopBoardSpeech();
                  } else if (!frozen) {
                    _robot.playDayReaction(
                      t.world.playEffects,
                      HazeReaction.welcome,
                      sessionSounds: true,
                    );
                  }
                  _syncAudio();
                },
              ),
              if (!life.still) const SizedBox(width: 8),
            ],
            if (!life.still)
              IconButton.filled(
                tooltip: _paused ? t.world.resume : t.world.pause,
                onPressed: () => setState(() {
                  _paused = !_paused;
                  _sync();
                }),
                icon: Icon(
                  _paused ? Icons.play_arrow_rounded : Icons.pause_rounded,
                ),
              ),
          ],
        ),
      ),
    );
    return BlocListener<RobotFaceCubit, RobotFaceState>(
      listenWhen: (old, next) =>
          old.config.soundEnabled != next.config.soundEnabled ||
          old.config.worldMusic != next.config.worldMusic ||
          old.config.playSounds != next.config.playSounds,
      listener: (_, _) {
        // Unrelated face changes must never undo a child's mute.
        setState(() {});
        _syncAudio();
      },
      child: Material(
        type: MaterialType.transparency,
        child: AnimatedBuilder(
          animation: widget.zoom,
          child: scene,
          builder: (_, child) {
            final progress = life.still
                ? 1.0
                : Curves.easeInOutCubic.transform(widget.zoom.value);
            final source = widget.source;
            final ratio =
                math.min(
                  math.min(source.width * .94, 540) / 104,
                  math.min(source.height * .94, 640) / 74,
                ) /
                l.scale;
            final pivot = l.face * l.scale;
            final offset = (source.center - pivot) * (1 - progress);
            return IgnorePointer(
              ignoring: progress < 1,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: (progress * 3.5).clamp(0, 1),
                    child: Transform.translate(
                      offset: offset,
                      child: Transform.scale(
                        alignment: Alignment.topLeft,
                        origin: pivot,
                        scale: 1 + (ratio - 1) * (1 - progress),
                        child: child,
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: ((progress - .75) * 4).clamp(0, 1),
                    child: IconButtonTheme(
                      data: IconButtonThemeData(
                        style: IconButton.styleFrom(
                          backgroundColor: const Color(0xb219314b),
                          foregroundColor: Colors.white,
                          minimumSize: const Size.square(48),
                          enableFeedback: false,
                        ),
                      ),
                      child: controls,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
