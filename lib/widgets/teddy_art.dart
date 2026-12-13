import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/haze_look.dart';
import '../models/robot_config.dart';
import 'haze_body.dart';

/// The bear remains within reach even when the child leaves the routine.
class TeddyScene extends StatelessWidget {
  const TeddyScene({
    super.key,
    required this.config,
    required this.look,
    this.hugs = 0,
  });
  final RobotConfig config;
  final HazeLook look;
  final int hugs;

  @override
  Widget build(BuildContext context) {
    final still =
        config.gentleMotion || MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey((hugs, still)),
      duration: const Duration(milliseconds: 1300),
      tween: Tween(
        begin: still && hugs > 0 ? 1.0 : 0.0,
        end: hugs == 0 ? 0.0 : 1.0,
      ),
      builder: (_, progress, _) {
        final t = Curves.easeInOut.transform(progress);
        final origin = Offset(10 + 19 * t, 0);
        return HazeStage(
          origin: origin,
          face: RobotFaceState(
            config: config.copyWith(
              expression: t > .54
                  ? RobotExpression.love
                  : RobotExpression.happy,
            ),
          ),
          look: look,
          painter: _TeddyArt(t, origin),
          foreground: _Bear(t),
        );
      },
    );
  }
}

class _TeddyArt extends CustomPainter {
  const _TeddyArt(this.t, this.origin);
  final double t;
  final Offset origin;

  @override
  void paint(Canvas canvas, Size size) {
    final a = HazeBody(canvas);
    a.box(0, 0, 360, 200, 0, const Color(0xff514585), const Color(0xffdb86a5));
    // A scalloped window seat and warm star lights.
    a.oval(72, 183, 162, 75, const Color(0xff9175bc));
    a.oval(299, 168, 156, 68, const Color(0xff73579d));
    a.box(
      0,
      144,
      360,
      56,
      18,
      const Color(0xfff8ae8f),
      const Color(0xffd36584),
    );
    a.oval(180, 170, 168, 22, const Color(0xffb95d83));
    a.oval(180, 166, 165, 22, const Color(0xfff7c98d));
    for (final (x, y) in [
      (19.0, 40.0),
      (55.0, 18.0),
      (168.0, 23.0),
      (284.0, 18.0),
      (335.0, 47.0),
    ]) {
      a.line(x, 0, x, y, cream, 1);
      a.dot(x, y, 16, const Color(0x24fffabc));
      a.star(x, y, 10, gold);
    }
    final lift = math.sin(t * math.pi);
    a.at(origin.dx, origin.dy, 0, () {
      a.robot(
        right: Offset(150 + 23 * t, 145 - 22 * t),
        left: Offset(42 + 4 * t, 139 - 13 * lift),
        rightTurn: .43 * t,
      );
    });
  }

  @override
  bool shouldRepaint(_TeddyArt oldDelegate) => oldDelegate.t != t;
}

// Keep the ears, mitten and heart in front of the live face as Teddy leans in.
class _Bear extends CustomPainter {
  const _Bear(this.t);
  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final a = HazeBody(canvas);
    final lift = math.sin(t * math.pi);
    final x = 263 - 37 * t;
    a.oval(x, 175, 64, 8, shade);
    a.at(x, 117 - 8 * lift, -.15 * t, () {
      a.teddy(t);
    });
    if (t > 0) {
      // Haze's mitten wraps around the bear.
      a.at(164 + 12 * t, 141 - 2 * t, .8, () {
        canvas.scale(t);
        a.box(-12, -15, 24, 33, 12, white, const Color(0xffb6cee8));
        a.oval(-4, -6, 4, 7, white);
      });
      for (final (cx, cy, k) in [
        (206.0, 23.0, 1.0),
        (241.0, 17.0, .61),
        (302.0, 74.0, .7),
      ]) {
        a.at(cx, cy + 21 * (1 - t), .14, () {
          canvas.scale(t * k);
          a._heart();
        });
      }
    }
  }

  @override
  bool shouldRepaint(_Bear oldDelegate) => oldDelegate.t != t;
}

extension TeddyDrawing on HazeBody {
  void _heart() {
    final path = Path()
      ..moveTo(0, 13)
      ..cubicTo(-26, -3, -10, -19, 0, -8)
      ..cubicTo(10, -19, 26, -3, 0, 13);
    stroke(path, const Color(0xffffe3d2), 3);
    c.drawPath(path, solid(const Color(0xffff587e)));
    oval(-6, -5, 3, 2, white);
  }

  void teddy(double t) {
    const fur = Color(0xffe99c57);
    const warm = Color(0xffffbd74);
    const shadow = Color(0xffaa583e);
    const patch = Color(0xffffdeab);
    const nose = Color(0xff533045);
    for (final s in [-1.0, 1.0]) {
      at(s * 37, 20, -s * (.56 + t * .6), () {
        oval(0, 1, 15, 26, shadow);
        oval(0, -2, 14, 25, fur);
      });
    }
    oval(0, 21, 41, 46, shadow);
    oval(0, 18, 40, 45, fur);
    oval(0, 28, 26, 30, patch);
    at(0, 33, .1, () {
      c.scale(.76);
      _heart();
    });
    for (final s in [-1.0, 1.0]) {
      at(s * 34, 45, s * .27, () {
        oval(0, 1, 20, 21, shadow);
        oval(0, -1, 20, 20, warm);
        oval(0, 3, 10, 8, peach);
        for (final x in [-7.0, 0.0, 7.0]) {
          dot(x, -7 + x.abs() * .35, 3, peach);
        }
      });
    }
    box(-35, 8, 70, 13, 6, seaGreen);
    at(22, 19, -.45, () {
      box(-8, -9, 16, 32, 6, teal);
      box(-8, 14, 16, 4, 1, cream);
    });
    for (final s in [-1.0, 1.0]) {
      dot(s * 41, -59, 21, shadow);
      dot(s * 41, -60, 19, warm);
      dot(s * 41, -59, 12, peach);
    }
    oval(0, -26, 57, 48, shadow);
    oval(0, -28, 56, 47, fur);
    oval(0, -30, 54, 43, warm);
    for (int i = 0; i < 4; i++) {
      line(-3, -70 + i * 6, 3, -69 + i * 6, shadow, 1.4);
    }
    for (final s in [-1.0, 1.0]) {
      final x = 24 * s;
      if (t < .55) {
        oval(x, -32, 6, 7, nose);
        dot(x - 1.6, -35, 2.2, white);
      } else {
        stroke(
          Path()
            ..moveTo(x - 7, -31)
            ..quadraticBezierTo(x, -23, x + 7, -31),
          nose,
          3.6,
        );
      }
      oval(36 * s, -17, 10, 5, const Color(0xfffe8976));
    }
    oval(0, -11, 23, 18, patch);
    oval(0, -18, 9, 6, nose);
    oval(-2, -20, 3, 1.4, cream);
    line(0, -14, 0, -8, nose, 2.3);
    for (final s in [-1.0, 1.0]) {
      stroke(
        Path()
          ..moveTo(0, -8)
          ..quadraticBezierTo(5 * s, -2, 10 * s, -8),
        nose,
        2.2,
      );
    }
  }

  static const seaGreen = Color(0xff248e8d);
}
