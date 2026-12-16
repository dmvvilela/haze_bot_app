import 'dart:math' as math;
import 'dart:ui';

import 'robot_config.dart';

/// The lawn gets wider on landscape screens. Portrait keeps the cast large
/// and reveals more sky and pond instead of cropping the sides of a stage.
class WorldLayout {
  WorldLayout(Size viewport)
    : scale = math.min(viewport.width / 500, viewport.height / 430),
      size = viewport / math.min(viewport.width / 500, viewport.height / 430);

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
  Offset get sun => Offset(w * .53, h * .182);
  Offset get swing => Offset(w * .17, hill + 16);
  double get floor => lawn + 15;
  double get paw => dog.dx - 78;
  Offset get start => Offset(feet.dx + 64, floor);
}

enum WorldMoment { watch, fetch, butterfly, hug, dance, duck, nap }

/// One visit. Time advances only on foreground frames. No progress, scores,
/// care tasks or alerts to come back.
class WorldLife {
  WorldLife(this.layout, {this.still = false, this.neverSleep = false})
    : ball = layout.start;

  WorldLayout layout;
  final bool still;
  final bool neverSleep;
  double time = 0;
  WorldMoment moment = WorldMoment.watch;
  double age = 0;
  double _next = 2.5;
  int _index = 0;
  Offset ball;
  Offset velocity = Offset.zero;
  double spin = 0;
  bool held = false;
  double _nudge = -2;

  // Pingo invites, takes a break and naps beside Haze. Leave quiet gaps.
  static const _scenes = [
    WorldMoment.fetch,
    WorldMoment.butterfly,
    WorldMoment.duck,
    WorldMoment.hug,
    WorldMoment.dance,
    WorldMoment.fetch,
    WorldMoment.nap,
  ];

  void resize(WorldLayout next) {
    if (layout.size == next.size) {
      layout = next;
      return;
    }
    layout = next;
    held = false;
    velocity = Offset.zero;
    ball = next.start;
  }

  void play(WorldMoment choice) {
    moment = choice;
    age = still ? 2.7 : 0;
    _next = switch (choice) {
      WorldMoment.watch => 6,
      WorldMoment.nap => 14,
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
  }

  void grab() {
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
  double get nudge => math.max(0, 1 - (time - _nudge) / .5);

  void _bounce(double dt) {
    if (held || (velocity == Offset.zero && ball.dy == layout.floor)) return;
    final last = ball;
    final to = ball + velocity * dt + Offset(0, gravity * dt * dt / 2);
    var dx = velocity.dx;
    var dy = velocity.dy + gravity * dt;
    if (to.dx < radius || to.dx > layout.w - radius) dx *= -.69;
    if (to.dy < radius) dy *= -.55;
    if (to.dy >= layout.floor) {
      dy = dy > 80 ? -dy * .49 : 0;
      dx *= dy == 0 ? math.exp(-4.5 * dt) : .81;
      if (dx.abs() < 3) dx = 0;
    }
    _move(to);
    if (moment == WorldMoment.fetch &&
        time - _nudge > 1 &&
        (ball.dx - layout.paw).abs() < 9 &&
        ball.dy > layout.floor - 18 &&
        (last.dx - layout.paw).abs() >= (ball.dx - layout.paw).abs()) {
      _nudge = time;
      dx = (layout.start.dx - ball.dx) / .87;
      dy = -181;
    }
    velocity = Offset(dx, dy);
  }

  void advance(double seconds) {
    if (still) return;
    while (seconds > 0) {
      final dt = math.min(seconds, 1 / 120);
      seconds -= dt;
      time += dt;
      _bounce(dt);
      if (held) continue;
      age += dt;
      if (age < _next) continue;
      if (moment != WorldMoment.watch) {
        play(WorldMoment.watch);
      } else {
        final choice = _scenes[_index++ % _scenes.length];
        play(
          neverSleep && choice == WorldMoment.nap ? WorldMoment.hug : choice,
        );
      }
    }
  }

  double _ease(double start, double end) {
    final t = ((age - start) / (end - start)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }

  double _pose(WorldMoment which, double reach) =>
      which == moment ? _ease(0, reach) * (1 - _ease(_next - reach, _next)) : 0;
  double get hug => _pose(WorldMoment.hug, 1.3);
  double get nap => _pose(WorldMoment.nap, 1.9);
  double get dance => _pose(WorldMoment.dance, .65);
  double get bob => math.sin(age * 7) * dance;
  double get dip => 5 * nap + 2 * math.sin(time * 2) - 5 * bob.abs();
  double get tilt =>
      -.12 * hug +
      .13 * nap +
      .13 * bob +
      .09 * _pose(WorldMoment.fetch, .7) -
      .10 * landing;
  double get landing => _pose(WorldMoment.butterfly, 2.4);
  double get splash => _pose(WorldMoment.duck, .85);
  double get wag => still
      ? 0
      : math.sin(time * 12) * (moment == WorldMoment.fetch ? .24 : .045);
  bool get resting => moment == WorldMoment.nap || moment == WorldMoment.hug;
  Offset get bear =>
      Offset.lerp(layout.teddy, layout.feet + const Offset(-33, -39), hug)! -
      Offset(0, 23 * math.sin(hug * math.pi));
  Offset get butterfly {
    final flutter = Offset(9 * math.sin(time * 1.5), 8 * math.cos(time * 2));
    final start = layout.flower + flutter - const Offset(0, 48);
    final antenna = layout.face + Offset(65 * math.sin(tilt), dip - 80);
    return Offset.lerp(start, antenna, landing)! -
        Offset(
          114 * math.sin(landing * math.pi),
          68 * math.sin(landing * math.pi),
        );
  }

  Offset? get gaze {
    final target = switch (moment) {
      WorldMoment.fetch => ball,
      WorldMoment.butterfly => butterfly,
      WorldMoment.hug => bear,
      WorldMoment.duck => layout.duck,
      _ => null,
    };
    return target == null ? null : (target - layout.face) / 105;
  }

  RobotExpression get expression => switch (moment) {
    WorldMoment.fetch when nudge > 0 => RobotExpression.surprised,
    WorldMoment.butterfly when landing > .95 =>
      age < 3.6 ? RobotExpression.surprised : RobotExpression.winking,
    WorldMoment.hug => RobotExpression.love,
    WorldMoment.duck => RobotExpression.winking,
    WorldMoment.dance => RobotExpression.excited,
    WorldMoment.nap => RobotExpression.sleepy,
    _ => RobotExpression.happy,
  };
}
