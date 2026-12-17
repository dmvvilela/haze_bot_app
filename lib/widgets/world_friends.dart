import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/haze_look.dart';
import '../models/haze_world.dart';
import '../models/robot_config.dart';
import 'haze_body.dart';
import 'haze_face.dart';
import 'pingo_scene.dart';
import 'teddy_art.dart';
import 'world_fishing.dart';

/// Everything here uses the same garden coordinates as the hit targets.
/// The real face stays mounted as the head turns and the bear passes over it.
class WorldFriends extends StatelessWidget {
  const WorldFriends({
    super.key,
    required this.life,
    required this.config,
    required this.look,
    required this.night,
    this.stride = 0,
  });
  final WorldLife life;
  final RobotConfig config;
  final HazeLook look;
  final bool night;
  final double stride;

  @override
  Widget build(BuildContext context) {
    final l = life.layout;
    final face = life.face + Offset(0, life.dip - 4 * stride.abs());
    return ExcludeSemantics(
      child: CustomPaint(
        painter: _Movement(life, night, stride),
        foregroundPainter: _Cuddle(life),
        child: Stack(
          children: [
            Positioned.fromRect(
              rect: Rect.fromCenter(center: face, width: 104, height: 74),
              child: Transform.rotate(
                angle: life.tilt,
                child: HazeFace(
                  key: ValueKey(life.still ? life.expression : null),
                  framed: false,
                  look: look,
                  state: RobotFaceState(
                    config: config.copyWith(expression: life.expression),
                    isBlinking:
                        life.sneeze > .8 ||
                        (life.time % 4.7 < .16 && life.time > 1),
                    lookTarget: life.gaze,
                  ),
                ),
              ),
            ),
            Positioned(
              left: life.dogX - (life.resting ? 546 : 524) * .49,
              top: l.dog.dy - 294 * .49 - life.dogLift,
              width: 760 * .49,
              height: 345 * .49,
              child: Transform.scale(
                alignment: Alignment(
                  ((life.resting ? 546 : 524) / 760) * 2 - 1,
                  .7,
                ),
                scaleX:
                    life.dogWidth * (life.facingRight || life.asleep ? -1 : 1),
                scaleY: 1 + life.breath,
                child: FittedBox(
                  child: SizedBox(width: 760, height: 345, child: _Puppy(life)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Use the layered Pingo story art. Pin each joint to its illustrated pivot.
class _Puppy extends StatelessWidget {
  const _Puppy(this.life);
  final WorldLife life;
  static final _layers = {
    for (final name in ['bow', 'tail', 'nudge', 'doghead', 'rest'])
      name: RepaintBoundary(
        child: SvgPicture.asset(
          'assets/pingo/$name.svg',
          excludeFromSemantics: true,
        ),
      ),
  };
  @override
  Widget build(BuildContext context) {
    if (life.resting) return _layers['rest']!;
    final paw = life.nudge;
    return Stack(
      fit: StackFit.expand,
      children: [
        Transform.rotate(
          alignment: Alignment.topLeft,
          origin: const Offset(581, 172),
          angle: life.wag,
          child: _layers['tail'],
        ),
        _layers['bow']!,
        Transform.translate(
          offset: Offset(-34 * paw, 0),
          child: _layers['nudge'],
        ),
        Transform.translate(
          offset: Offset(-18 * paw, 13 * paw),
          child: Transform.rotate(
            alignment: Alignment.topLeft,
            origin: const Offset(469, 210),
            angle: .045 * math.sin(life.time * 3) - .1 * paw,
            child: _layers['doghead'],
          ),
        ),
      ],
    );
  }
}

class WorldBall extends StatelessWidget {
  const WorldBall(this.life, {super.key});
  final WorldLife life;
  static final _ball = RepaintBoundary(
    child: PingoScene.ball(WorldLife.radius * 2),
  );

  @override
  Widget build(BuildContext context) =>
      Transform.rotate(angle: life.spin, child: _ball);
}

class _Movement extends CustomPainter {
  const _Movement(this.life, this.night, this.stride);
  final double stride;
  final WorldLife life;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final a = HazeBody(canvas);
    final l = life.layout;
    final t = life.time;
    final dance = life.dance;
    final step = stride + life.steps;
    final hug = life.hug;
    final catchIt = life.reach;
    final seat = life.seat;
    const wood = Color(0xff885040);
    for (final side in [-20, 20]) {
      final x = seat.dx + side;
      final pivot = l.swing.dx + side;
      final y = l.swing.dy - l.rope;
      a.line(pivot, y, x, seat.dy, wood, 4.7);
      a.line(pivot, y, x, seat.dy, cream, 2.5);
      a.box(x - 4, seat.dy - 10, 8, 10, 4, gold);
    }
    a.box(seat.dx - 30, seat.dy, 60, 10, 4, wood);
    a.box(seat.dx - 30, seat.dy - 2, 60, 8, 4, peach);
    final fetch = life.moment == WorldMoment.fetch;
    final reach = fetch
        ? (1 - (life.ball - l.feet).distance / 145).clamp(0.0, 1.0)
        : 0.0;
    a.at(life.feet.dx - 95, life.feet.dy - 176, 0, () {
      a.robot(
        headTilt: life.tilt,
        headDip: life.dip - 4 * stride.abs(),
        left: Offset(
          48 - 18 * dance - 11 * hug - 31 * catchIt - 22 * life.wiggle,
          144 -
              37 * dance -
              20 * life.bob +
              5 * hug +
              13 * step -
              48 * catchIt -
              37 * life.wiggle,
        ),
        right: switch (life.moment) {
          WorldMoment.blocks => life.hand,
          WorldMoment.fishing => life.grip - life.feet + const Offset(95, 176),
          _ => Offset(
            142 + 19 * dance + 19 * reach - 52 * hug,
            144 -
                37 * dance +
                20 * life.bob +
                11 * reach -
                13 * step -
                36 * life.wiggle,
          ),
        },
        leftTurn: .36 + .71 * dance + catchIt,
        rightTurn: -.36 - .71 * dance,
        liftLeft: math.max(0, life.bob + step) * 11,
        liftRight: math.max(0, -life.bob - step) * 11 + 10 * life.wiggle,
      );
    });
    if (night) {
      for (int i = 0; i < 15; i++) {
        final x = (i * 127) % l.w + 6 * math.cos(t + i);
        final y =
            l.hill + 20 + 30 * math.cos(i * 5) + 6 * math.sin(t * 1.1 + i * 7);
        final glow = .5 + .5 * math.cos(t * 2 + i);
        a.dot(x, y, 4 + 3 * glow, const Color(0x29ffeb80));
        a.dot(x, y, 1.5 + glow, cream);
      }
    }
    _duck(a, l.duck, life.splash, t);
    final height = l.floor - life.ball.dy;
    a.oval(
      life.ball.dx,
      l.floor + 19,
      22,
      5,
      shade.withValues(alpha: 18 / (height + 85)),
    );
  }

  void _duck(HazeBody a, Offset p, double splash, double t) {
    a.at(p.dx + math.sin(t * .83) * 9, p.dy, 0, () {
      a.oval(0, 5, 35, 6, const Color(0x44485da4));
      a.oval(0, 3, 34, 4, const Color(0xabc8ffff));
      final dive = math.sin(splash * math.pi / 2);
      a.at(0, -9 + math.sin(t * 3) + 8 * dive, -1.04 * dive, () {
        a.oval(0, 1, 23, 14, const Color(0xfff49937));
        a.oval(0, -2, 23, 14, gold);
        a.oval(9, -1, 11, 7, const Color(0xffffbc39));
        a.oval(10, -3, 10, 6, const Color(0xffffe78a));
        a.oval(20, -10, 7, 5, gold);
        if (dive < .84) {
          a.oval(-26, -13, 11, 4, peach);
          a.dot(-14, -15, 13, gold);
          a.dot(-18, -17, 2.3, ink);
          a.oval(-13, -12, 3, 1.6, peach);
        }
      });
      if (dive > 0) {
        a.oval(-14, 6, 21 * dive, 6, const Color(0xffaceddc));
        for (int i = 0; i < 6; i++) {
          final v = (i * .42 + t * 1.6) % 1;
          a.dot(
            (i.isEven ? -1 : 1) * (18 + 15 * v),
            -18 * math.sin(v * math.pi) * dive,
            2.6 * dive,
            cream,
          );
        }
      }
      a.line(-30, 8, -7, 8, cream, 2);
      a.line(10, 7, 26, 7, cream, 2);
    });
  }

  @override
  bool shouldRepaint(_Movement oldDelegate) => true;
}

class _Cuddle extends CustomPainter {
  const _Cuddle(this.life);
  final WorldLife life;

  @override
  void paint(Canvas canvas, Size size) {
    final a = HazeBody(canvas);
    final t = life.hug;
    if (life.building) {
      for (var i = 0; i < 4; i++) {
        final size = math.min(life.stack(i) * 4, 1.0) * life.blockSize;
        if (size == 0) continue;
        final center = life.block(i);
        a.at(
          center.dx,
          center.dy,
          math.pi * life.fall(i) * (i.isEven ? -2 : 2),
          () {
            canvas.scale(size);
            a.box(-11, -11, 22, 23, 4, ink);
            a.box(-11, -12, 22, 22, 4, [peach, teal, violet, gold][i]);
            a.line(-6, -9, 4, -9, const Color(0x82ffffff), 1.6);
            a.star(0, 0, 7, cream);
          },
        );
      }
    }
    if (!life.carrying) {
      final pos = life.bear;
      final ground = (1 - (pos - life.layout.teddy).distance / 74).clamp(
        0.0,
        1.0,
      );
      a.oval(pos.dx, life.layout.lawn + 29, 32 * ground, 6 * ground, shade);
      a.at(
        pos.dx,
        pos.dy,
        -.11 + .16 * t + life.swing * life.ride + .24 * life.trot,
        () {
          canvas.scale(.5 + .045 * t);
          a.teddy(t);
        },
      );
    }
    if (t > 0) {
      final feet = life.feet;
      for (final side in [-1.0, 1.0]) {
        a.at(feet.dx - 30 + 28 * side, feet.dy - 28, side * .82, () {
          canvas.scale(t);
          a.box(-10, -14, 20, 28, 10, white, const Color(0xffa2c4e1));
          a.oval(-3, -4, 3, 6, white);
        });
      }
    }
    if (life.fishing) a.fishing(life);
    if (life.asleep) _snooze(a);
    if (life.puff > 0 && life.puff < 1) _puff(a);
    final p = life.butterfly;
    final flap =
        .68 + .32 * math.cos(life.time * (life.landing > .95 ? 5 : 15));
    a.at(p.dx, p.dy, life.landing * .38 - .2, () {
      for (final side in [-1.0, 1.0]) {
        a.at(0, 0, side * .44, () {
          canvas.scale(flap * side, 1);
          a.oval(8, 4, 7, 7, const Color(0xff994886));
          a.oval(9, 4, 5, 5, const Color(0xffffa685));
          a.oval(9, -6, 9, 11, const Color(0xff853f86));
          a.oval(9, -6, 7, 9, const Color(0xffff7493));
          a.dot(12, -10, 2, cream);
        });
        a.line(0, -5, side * 5, -11, ink, 1.5);
      }
      a.oval(0, 1, 2.3, 8, ink);
    });
  }

  void _snooze(HazeBody a) {
    for (int i = 0; i < 3; i++) {
      final f = (life.age / 2.7 + i / 3) % 1;
      final size = 3 + f * 5;
      a.at(
        life.dogX - 55 - 31 * f,
        life.feet.dy - 15 - f * 60,
        -.24 + .34 * f,
        () {
          a.c.scale(math.sin(math.pi * f));
          final z = Path()
            ..moveTo(-size, -size)
            ..lineTo(size, -size)
            ..lineTo(-size, size)
            ..lineTo(size, size);
          a.stroke(z, ink, 4.4);
          a.stroke(z, cream, 2.6);
        },
      );
    }
  }

  void _puff(HazeBody a) {
    final p = life.puff;
    final nose = life.face + const Offset(0, 17);
    for (final side in [-1, 1]) {
      for (int i = 0; i < 3; i++) {
        final x = nose.dx + side * (27 + (48 + 9 * i) * p);
        final y = nose.dy + (i - 1) * (9 + 16 * p) - 10 * p;
        final r = (6 + i) * math.sin(math.pi * p);
        a.dot(x, y, r, cream);
        a.dot(x - side * r, y - r * .4, r * .65, cream);
        a.line(
          x - 2 * r * side,
          y + r * .6,
          x - 3 * r * side,
          y + r * .6,
          white,
          .32 * r,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_Cuddle oldDelegate) => true;
}

/// Keep Teddy over the ball and reveal the three places to play only while
/// the child is dragging. A filled star confirms a drop without using color.
class CarriedTeddy extends CustomPainter {
  const CarriedTeddy(this.life);
  final WorldLife life;

  @override
  void paint(Canvas canvas, Size size) {
    final a = HazeBody(canvas);
    final l = life.layout;
    final destination = life.destination;
    for (final (choice, center, radius) in [
      (WorldMoment.ride, life.seat - const Offset(0, 21), 45.0),
      (WorldMoment.hug, life.face + const Offset(0, 20), 75.0),
      (WorldMoment.chase, l.dog - const Offset(7, 36), 69.0),
    ]) {
      final selected = destination == choice;
      final ring = Path()
        ..addOval(Rect.fromCircle(center: center, radius: radius));
      a.stroke(ring, shade, selected ? 7 : 4);
      a.stroke(
        ring,
        selected ? cream : const Color(0xaaffffff),
        selected ? 5 : 2,
      );
      if (selected) {
        a.dot(center.dx, center.dy - radius, 14, cream);
        a.star(center.dx, center.dy - radius, 11, gold);
      }
    }
    final pos = life.bear;
    a.oval(pos.dx, pos.dy + 35, 31, 6, shade);
    a.at(pos.dx, pos.dy, -.07, () {
      canvas.scale(.56);
      a.teddy(0);
    });
  }

  @override
  bool shouldRepaint(CarriedTeddy oldDelegate) => true;
}
