import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/haze_world.dart';
import 'haze_body.dart';

/// Layer the line over the pond, with the same tip and float anchoring the
/// cast, the first tug, and the dripping boot on the way back up.
extension PondArt on HazeBody {
  void fishing(WorldLife life) {
    if (life.rod == 0) return;
    final tip = life.tip;
    final grip = life.grip;
    final bobber = life.bobber;
    final bend =
        Offset.lerp(grip, tip, .54)! -
        Offset(0, (17 + 27 * life.tug) * life.rod);
    final pole = Path()
      ..moveTo(grip.dx, grip.dy)
      ..quadraticBezierTo(bend.dx, bend.dy, tip.dx, tip.dy);
    stroke(pole, ink, 5 * life.rod);
    stroke(pole, peach, 2.8 * life.rod);
    line(tip.dx, tip.dy, bobber.dx, bobber.dy, ink, 1.65 * life.rod);
    dot(tip.dx, tip.dy, 4 * life.rod, gold);
    at(grip.dx, grip.dy, -.43, () {
      c.scale(life.rod);
      box(-4, -13, 8, 29, 4, ink);
      dot(4, 6, 8, ink);
      dot(4, 6, 6, teal);
      dot(4, 6, 2.5, cream);
    });

    final p = life.ripple;
    if (p > 0 && p < 1) {
      final water = life.water;
      final spray = math.sin(math.pi * p);
      stroke(
        Path()..addOval(
          Rect.fromCenter(
            center: water,
            width: 18 + 56 * p,
            height: 5 + 14 * p,
          ),
        ),
        cream,
        2.7 * spray,
      );
      for (final side in [-1, 1]) {
        for (int i = 1; i <= 3; i++) {
          dot(
            water.dx + side * (6 + 7 * i * p),
            water.dy - (7 + 6 * i) * spray,
            3 * spray,
            cream,
          );
        }
      }
    }
    at(bobber.dx, bobber.dy, life.sway, () {
      c.scale(life.rod);
      dot(0, 0, 7.2, ink);
      dot(0, 0, 6, peach);
      line(-5, 1, 5, 1, white, 3);
      box(-1.4, -11, 2.8, 6, 1, peach);
    });
    if (life.boot == 0) return;
    at(bobber.dx, bobber.dy, -.18 - life.sway, () {
      c.scale(life.boot);
      // Hang the boot by the loop at its heel.
      stroke(
        Path()
          ..moveTo(0, 5)
          ..quadraticBezierTo(-7, 8, 0, 17),
        ink,
        2.6,
      );
      box(-3, 13, 23, 37, 5, ink);
      box(-3, 30, 45, 21, 10, ink);
      box(-1, 15, 19, 32, 4, gold);
      box(0, 32, 40, 17, 9, gold);
      box(-3, 44, 45, 7, 3, ink);
      box(-1, 45, 41, 4, 2, teal);
      line(2, 23, 2, 32, cream, 2.4);
      oval(29, 36, 5, 1.7, cream);
      box(-5, 10, 27, 10, 4, ink);
      if (life.frog > 0) {
        at(11, 15, .18, () {
          c.scale(life.frog);
          oval(0, -8, 15, 11, ink);
          oval(0, -8, 13.5, 10, const Color(0xff8ed660));
          for (final x in [-7.0, 7.0]) {
            dot(x, -15, 6, ink);
            dot(x, -15, 5, cream);
            dot(x - 1, -15, 2.8, ink);
            dot(x - 1.8, -16, .9, white);
            oval(x, -7, 2.7, 1.6, peach);
          }
          stroke(
            Path()
              ..moveTo(-4, -7)
              ..quadraticBezierTo(0, -2, 4, -7),
            ink,
            1.6,
          );
        });
      }
      box(-4, 13, 25, 6, 2, peach);
      star(10, 28, 5, cream);
      if (!life.still) {
        for (int i = 0; i < 3; i++) {
          final drip = (life.age - 4.55 - i * .42) / .66;
          if (drip <= 0 || drip >= 1) continue;
          oval(
            7 + 12.0 * i,
            53 + 47 * drip * drip,
            2.8 * (1 - drip),
            4.4 * (1 - drip),
            const Color(0xff98efff),
          );
        }
      }
    });
  }
}
