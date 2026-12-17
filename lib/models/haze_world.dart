import 'dart:math' as math;
import 'dart:ui';

import 'robot_config.dart';

part 'world_adventures.dart';

/// The lawn gets wider on landscape screens. Portrait keeps the cast large
/// and reveals more sky and pond instead of cropping the sides of a stage.
class WorldLayout {
  factory WorldLayout(Size viewport) {
    // Views can briefly have no surface while reconnecting a display.
    if (viewport.isEmpty) return const WorldLayout._(1, Size(500, 430));
    final scale = math.min(viewport.width / 500, viewport.height / 430);
    return WorldLayout._(scale, viewport / scale);
  }
  const WorldLayout._(this.scale, this.size);

  final double scale;
  final Size size;
  double get w => size.width;
  double get h => size.height;
  double get lawn => .595 * h + 48;
  double get hill => .44 * h;
  Offset get feet => Offset(.405 * w, lawn);
  Offset get face => feet - const Offset(0, 83);
  Offset get teddy => Offset(.14 * w, lawn - 1);
  Offset get dog => Offset(.787 * w, lawn + 6);
  Offset get flower => Offset(.275 * w, lawn + .58 * (h - lawn));
  Offset get duck => Offset(.788 * w, lawn + .63 * (h - lawn));
  Offset get lily => duck + Offset(-.21 * w, .19 * (h - lawn));
  Offset get sun => Offset(w * .53, h * .182);
  Offset get swing => Offset(w * .17, hill + 16);
  double get rope => math.min(110, hill * .38);
  double get cottageScale => math.min(w / 543, 1.21);
  Offset get kennel =>
      Offset(.782 * w + 80 * cottageScale, hill + 30 - 19 * cottageScale);
  Offset get window => Offset(w * .782, hill + 30 - 112 * cottageScale);
  double get floor => lawn + 15;
  double get paw => dog.dx - 78;
  Offset get start => Offset(feet.dx + 64, floor);
}

enum WorldMoment {
  watch,
  fetch,
  butterfly,
  hug,
  dance,
  duck,
  nap,
  blocks,
  ride,
  chase,
  fishing,
}

enum WorldCue { bounce, paw, wood, tumble, splash, wings, step }

typedef CueListener = void Function(WorldCue cue, double gain, double rate);

/// One visit. Time advances only on foreground frames. No progress, scores,
/// care tasks or alerts to come back.
class WorldLife {
  WorldLife(
    this.layout, {
    this.still = false,
    this.neverSleep = false,
    this.onCue,
  }) : ball = layout.start;

  WorldLayout layout;
  final bool still;
  final bool neverSleep;
  final CueListener? onCue;
  bool _interactive = false;
  double time = 0;
  WorldMoment moment = WorldMoment.watch;
  double age = 0;
  double _next = 2.5;
  WorldMoment? _lastScene;
  final _upcoming = <WorldMoment>[];
  Offset ball;
  Offset velocity = Offset.zero;
  double spin = 0;
  bool held = false;
  double _nudge = -2;

  // First Pingo invites the child to play. Give each adventure a turn
  // before repeating one, even on long visits with the tablet left open.
  WorldMoment _nextScene() {
    if (_upcoming.isEmpty) {
      _upcoming.addAll(
        WorldMoment.values.where(
          (m) =>
              m != WorldMoment.watch && (!neverSleep || m != WorldMoment.nap),
        ),
      );
      _upcoming.shuffle();
      if (_lastScene == null) {
        _upcoming.remove(WorldMoment.fetch);
        return WorldMoment.fetch;
      }
    }
    if (_upcoming.last == _lastScene && _upcoming.length > 1) {
      return _upcoming.removeAt(0);
    }
    return _upcoming.removeLast();
  }

  void resize(WorldLayout next) {
    if (layout.size == next.size && layout.scale == next.scale) {
      layout = next;
      return;
    }
    layout = next;
    _carried = null;
    _bearOrigin = null;
    held = false;
    velocity = Offset.zero;
    ball = next.start;
  }

  void play(WorldMoment choice, {bool automatic = false}) {
    if (carrying) return;
    _bearOrigin = bear;
    _placed = false;
    _interactive = !automatic;
    if (choice != WorldMoment.watch) _lastScene = choice;
    moment = choice;
    age = still
        ? switch (choice) {
            WorldMoment.blocks => 7,
            WorldMoment.chase => 1.25,
            WorldMoment.fishing => 6.7,
            _ => 2.7,
          }
        : 0;
    _next = switch (choice) {
      WorldMoment.watch => 6,
      WorldMoment.nap => 14,
      WorldMoment.blocks => 13,
      WorldMoment.chase || WorldMoment.fishing => 9,
      WorldMoment.ride => 8,
      WorldMoment.hug || WorldMoment.butterfly => 7,
      _ => 5,
    };
    if (choice == WorldMoment.fetch && !held) {
      if (still) {
        ball = ball == layout.start
            ? Offset(layout.paw, layout.floor)
            : layout.start;
      } else {
        // Aim just above the grass so the paw can send it back.
        final flight = .6 + (ball.dx - layout.paw).abs() / 900;
        velocity = Offset(
          (layout.paw - ball.dx) / flight,
          (layout.floor - ball.dy - 7) / flight - gravity * flight / 2,
        );
      }
    }
    // In reduced motion, one sound describes the chosen still picture.
    if (still && !held) {
      final cue = switch (choice) {
        WorldMoment.fetch || WorldMoment.chase => WorldCue.paw,
        WorldMoment.ride => WorldCue.wood,
        WorldMoment.blocks => WorldCue.wood,
        WorldMoment.duck || WorldMoment.fishing => WorldCue.splash,
        WorldMoment.butterfly => WorldCue.wings,
        _ => null,
      };
      if (cue != null) onCue?.call(cue, 1, 1);
    }
  }

  // Track the unbounded finger so reversing a drag beyond an edge does
  // not move the bear away from the finger. Only the drawing is clamped.
  Offset? _carried;
  Offset? _bearOrigin;
  bool _placed = false;
  bool get carrying => _carried != null;

  void pickUpBear() {
    if (held || carrying) return;
    final pos = bear;
    play(WorldMoment.watch, automatic: true);
    _carried = pos;
  }

  void moveBear(Offset delta) {
    if (carrying) _carried = _carried! + delta;
  }

  WorldMoment get destination {
    final p = bear;
    if ((p - (seat - const Offset(0, 17))).distance < 61) {
      return WorldMoment.ride;
    }
    if ((p - (layout.dog - const Offset(8, 37))).distance < 84) {
      return WorldMoment.chase;
    }
    if (Rect.fromCenter(
      center: layout.face,
      width: 164,
      height: 202,
    ).contains(p)) {
      return WorldMoment.hug;
    }
    return WorldMoment.watch;
  }

  void putDownBear({bool cancel = false}) {
    if (!carrying) return;
    final from = bear;
    final to = cancel ? WorldMoment.watch : destination;
    _carried = null;
    play(to, automatic: to == WorldMoment.watch);
    _bearOrigin = from;
    _placed = true;
  }

  void grab() {
    if (carrying) return;
    held = true;
    velocity = Offset.zero;
    play(WorldMoment.fetch);
  }

  void drag(Offset delta) {
    if (!held) return;
    _move(ball + delta);
  }

  void release(Offset speed) {
    if (!held) return;
    held = false;
    age = still ? 2.7 : 0;
    if (still) {
      ball = Offset(ball.dx, layout.floor);
      onCue?.call(WorldCue.bounce, .6, 1);
    } else {
      velocity = Offset(speed.dx.clamp(-880, 880), speed.dy.clamp(-880, 880));
    }
  }

  void _move(Offset to) {
    final x = to.dx.clamp(radius, layout.w - radius);
    spin += (x - ball.dx) / radius;
    ball = Offset(x, to.dy.clamp(radius, layout.floor));
  }

  static const radius = 22.0;
  static const gravity = 980.0;
  double get nudge => math.max(bump, 1 - (time - _nudge) / .5);

  void _bounce(double dt) {
    if (held || (velocity == Offset.zero && ball.dy == layout.floor)) return;
    final last = ball;
    final to = ball + velocity * dt + Offset(0, gravity * dt * dt / 2);
    var dx = velocity.dx;
    var dy = velocity.dy + gravity * dt;
    final impact = dy;
    if (to.dx < radius || to.dx > layout.w - radius) dx *= -.69;
    if (to.dy < radius) dy *= -.55;
    if (to.dy >= layout.floor) {
      dy = dy > 80 ? -dy * .49 : 0;
      dx *= dy == 0 ? math.exp(-4.5 * dt) : .81;
      if (dx.abs() < 3) dx = 0;
    }
    _move(to);
    if (!resting &&
        time - _nudge > 1 &&
        (ball.dx - layout.paw).abs() < 9 &&
        ball.dy > layout.floor - 18 &&
        (last.dx - layout.paw).abs() >= (ball.dx - layout.paw).abs()) {
      _nudge = time;
      dx = (layout.start.dx - ball.dx) / .87;
      dy = -181;
      if (_interactive) onCue?.call(WorldCue.paw, 1, 1);
    } else if (_interactive && to.dy >= layout.floor && impact > 110) {
      final strength = (impact / 560).clamp(.25, 1.0);
      onCue?.call(WorldCue.bounce, strength, 1.16 - .24 * strength);
    }
    velocity = Offset(dx, dy);
  }

  void advance(double seconds) {
    if (still) return;
    while (seconds > 1e-9) {
      final dt = math.min(seconds, 1 / 120);
      seconds -= dt;
      time += dt;
      _bounce(dt);
      if (held || carrying) continue;
      final previous = age;
      age += dt;
      if (_interactive && onCue != null) _contact(previous);
      if (age < _next) continue;
      if (moment != WorldMoment.watch) {
        play(WorldMoment.watch, automatic: true);
      } else {
        play(_nextScene(), automatic: true);
      }
    }
  }

  // Crossings use the same foreground clock as the poses, so pauses, slow
  // frames and interruptions can't leave delayed sound timers behind.
  static const _spacing = .77;
  static const _stackTime = .72;
  static const _topple = 4.66;
  void _contact(double previous) {
    bool crossed(double at) => previous < at && age >= at;
    switch (moment) {
      case WorldMoment.blocks:
        const notes = [1.0, 1.25, 1.5, 1.875];
        for (int i = 0; i < notes.length; i++) {
          if (crossed(i * _spacing + _stackTime) ||
              crossed(_repairAt(i) + _stackTime)) {
            onCue!(WorldCue.wood, .78, notes[i]);
          }
        }
        if (crossed(_topple)) onCue!(WorldCue.tumble, 1, 1);
      case WorldMoment.butterfly:
        if (crossed(2.32)) onCue!(WorldCue.wings, .69, 1);
        if (crossed(_achoo)) onCue!(WorldCue.wings, .83, 1.6);
      case WorldMoment.duck:
        if (crossed(.37)) onCue!(WorldCue.splash, 1, 1);
      case WorldMoment.fishing:
        if (crossed(_plop)) onCue!(WorldCue.splash, .59, 1.27);
        if (crossed(_bite)) onCue!(WorldCue.splash, .78, .92);
        if (crossed(_peek)) onCue!(WorldCue.bounce, .53, 1.56);
      case WorldMoment.ride:
        if (crossed(_arrival)) onCue!(WorldCue.wood, .6, 1.4);
      case WorldMoment.chase:
        if (crossed(_arrival)) onCue!(WorldCue.paw, .85, 1);
        for (final step in [2.15, 2.48, 2.81, 3.14]) {
          if (crossed(step)) onCue!(WorldCue.step, .53, 1.12);
        }
      case WorldMoment.dance:
        // Each foot touches down as the bob changes sign.
        for (int beat = 3; beat <= 8; beat++) {
          if (crossed(beat * math.pi / 7)) {
            onCue!(WorldCue.step, .55, beat.isEven ? 1 : 1.33);
          }
        }
      default:
        break;
    }
  }

  double _ease(double start, double end) {
    final t = ((age - start) / (end - start)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  double _pose(WorldMoment which, double reach) =>
      which == moment ? _ease(0, reach) * (1 - _ease(_next - reach, _next)) : 0;
  double get _arrival => _placed ? .42 : 1.25;
  double get _settle => _ease(0, _arrival);
  double get _return => _ease(_next - 1.25, _next);
  double get hug => switch (moment) {
    WorldMoment.hug => _settle * (1 - _return),
    WorldMoment.chase => _handoff * (1 - _return),
    _ => 0,
  };
  double get ride => _pose(WorldMoment.ride, 1.3);
  bool get chasing => moment == WorldMoment.chase;
  double get _handoff => _ease(4.35, 5.15);
  // Pingo bounds left with Teddy, turns, then brings him back for a hug.
  double get _run => _ease(1.45, 3.72) * (1 - _ease(5.35, 7.6));
  double get trot =>
      chasing && !still ? math.sin(age * 14) * math.sin(math.pi * _run) : 0;
  double get dogLift => dozing
      ? -25 * nap + napHop
      : chasing
      ? 10 * trot.abs() - 18 * math.sin(math.pi * _run)
      : 0;
  bool get facingRight =>
      (chasing && age >= 3.72 && age < 7.6) ||
      (dozing && age >= 11.75 && age < 13.88);
  double get dogWidth => !chasing
      ? 1
      : 1 -
            .8 *
                (_ease(3.54, 3.72) -
                    _ease(3.72, 3.9) +
                    _ease(7.42, 7.6) -
                    _ease(7.6, 7.78));
  double get steps => chasing && !still
      ? math.sin((age - 2.15) * math.pi / .33) *
            (_ease(1.7, 2.12) -
                _ease(3.14, 3.65) +
                _ease(5.15, 5.6) -
                _ease(6.5, 7.15))
      : 0;
  double get _meeting => math.max(201, layout.feet.dx - 57);
  Offset get feet => !chasing
      ? layout.feet
      : layout.feet +
            Offset(
              31 * (_ease(1.3, 2.25) - _ease(2.25, 3.65)) +
                  (_meeting - layout.feet.dx) *
                      (_ease(2.25, 3.65) - _ease(5.15, 7.15)),
              0,
            );
  Offset get face => feet - const Offset(0, 83);
  double get dance => _pose(WorldMoment.dance, .65);
  double get swing => still
      ? 0
      : .31 * dance * math.sin(age * 4) +
            .39 * ride * math.sin((age - _arrival) * 3.25);
  Offset get seat =>
      layout.swing +
      Offset(
        -layout.rope * math.sin(swing),
        layout.rope * (math.cos(swing) - 1),
      );
  double get bob => math.sin(age * 7) * dance;
  double get dip =>
      5 * nap +
      2 * math.sin(time * 2) -
      5 * bob.abs() -
      6 * steps.abs() +
      13 * sneeze -
      7 * inhale -
      5 * wiggle +
      6 * tug;
  double get tilt =>
      -.12 * hug +
      .13 * nap +
      .13 * (bob + steps) +
      .09 * _pose(WorldMoment.fetch, .7) -
      .10 * landing -
      .18 * inhale +
      .29 * sneeze +
      .10 * wiggle -
      .19 * tug;
  double get splash => _pose(WorldMoment.duck, .85);
  double get wag => still
      ? 0
      : math.sin(time * 12) *
            (moment == WorldMoment.fetch || chasing ? .24 : .045);
  bool get resting => asleep || moment == WorldMoment.hug;
  double get dogX => switch (moment) {
    WorldMoment.chase => layout.dog.dx + (_meeting - 97 - layout.dog.dx) * _run,
    WorldMoment.nap => layout.dog.dx + (feet.dx + 8 - layout.dog.dx) * nap,
    WorldMoment.fishing =>
      layout.dog.dx + (570 - layout.w).clamp(0, 70) * .24 * rod,
    WorldMoment.blocks =>
      layout.dog.dx - (layout.paw - layout.feet.dx - 96) * approach,
    _ => layout.dog.dx,
  };

  Offset get bear {
    final finger = _carried;
    if (finger != null) {
      return Offset(
        finger.dx.clamp(33, layout.w - 33),
        finger.dy.clamp(42, layout.h - 34),
      );
    }
    final lawn = layout.teddy;
    final origin = _bearOrigin ?? lawn;
    final arms = feet + const Offset(-33, -39);
    final target = switch (moment) {
      WorldMoment.hug => arms,
      WorldMoment.ride =>
        seat + Offset(29 * math.sin(swing), -29 * math.cos(swing)),
      WorldMoment.chase => Offset.lerp(
        Offset(
          dogX + 71 * dogWidth * (facingRight ? 1 : -1),
          layout.dog.dy - 15 - dogLift,
        ),
        arms,
        _handoff,
      )!,
      _ => lawn,
    };
    final enter = _settle;
    final leave = _return;
    if (origin == lawn && target == lawn) return lawn;
    final arc =
        (_placed ? 4 : 23) * math.sin(enter * math.pi) +
        (target == lawn ? 0 : 23 * math.sin(leave * math.pi));
    return Offset.lerp(Offset.lerp(origin, target, enter), lawn, leave)! -
        Offset(0, arc);
  }

  Offset? get gaze {
    final target = carrying
        ? bear
        : switch (moment) {
            WorldMoment.fetch => ball,
            WorldMoment.butterfly => butterfly,
            WorldMoment.hug || WorldMoment.ride || WorldMoment.chase => bear,
            WorldMoment.nap => Offset(dogX - 30, layout.dog.dy),
            WorldMoment.duck => layout.duck,
            WorldMoment.fishing => bobber,
            WorldMoment.blocks =>
              age < 4.3 || age >= 7.3
                  ? tower
                  : Offset(dogX - 30, layout.dog.dy - 90),
            _ => null,
          };
    return target == null ? null : (target - face) / 105;
  }

  RobotExpression get expression => switch (moment) {
    WorldMoment.blocks when age >= 4.1 && age < 5.45 =>
      RobotExpression.surprised,
    WorldMoment.blocks when age >= 10.35 => RobotExpression.excited,
    WorldMoment.blocks when age >= 5.45 && age < 7.3 => RobotExpression.winking,
    WorldMoment.fetch when nudge > 0 => RobotExpression.surprised,
    WorldMoment.butterfly when age >= 4.12 => RobotExpression.winking,
    WorldMoment.butterfly when landing > .95 => RobotExpression.surprised,
    WorldMoment.chase when age < 1.95 => RobotExpression.surprised,
    WorldMoment.chase when age < 3.5 => RobotExpression.angry,
    WorldMoment.chase when age < 4.55 => RobotExpression.confused,
    WorldMoment.hug || WorldMoment.chase => RobotExpression.love,
    WorldMoment.ride => RobotExpression.excited,
    WorldMoment.fishing when age >= _peek => RobotExpression.excited,
    WorldMoment.fishing when age >= 5.1 => RobotExpression.confused,
    WorldMoment.fishing when age >= _bite - .4 => RobotExpression.surprised,
    WorldMoment.duck => RobotExpression.winking,
    WorldMoment.dance => RobotExpression.excited,
    WorldMoment.nap when age < 2.2 => RobotExpression.happy,
    WorldMoment.nap when age < 4.15 => RobotExpression.surprised,
    WorldMoment.nap when age < 5.8 => RobotExpression.love,
    WorldMoment.nap when age < 11.7 => RobotExpression.sleepy,
    _ => RobotExpression.happy,
  };
}
