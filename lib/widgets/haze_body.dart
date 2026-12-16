import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/haze_look.dart';
import 'haze_face.dart';

/// Shared 360 × 200 picture frame. The face is live between the body and
/// foreground layers, so a hand can move an object in front of the mouth.
class HazeStage extends StatelessWidget {
  const HazeStage({
    super.key,
    required this.face,
    this.voiceLevel,
    this.unmeteredSpeech,
    required this.painter,
    this.foreground,
    this.origin = Offset.zero,
    this.headTilt = 0,
    this.headDip = 0,
    this.yawning = false,
    this.look = const HazeLook(),
    this.thumbnail = false,
  });

  final RobotFaceState face;
  final ValueListenable<double>? voiceLevel;
  final ValueListenable<bool>? unmeteredSpeech;
  final CustomPainter painter;
  final CustomPainter? foreground;
  final Offset origin;
  final double headTilt;
  final double headDip;
  final bool yawning;
  final HazeLook look;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: AspectRatio(
        aspectRatio: 360 / 200,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(thumbnail ? 16 : 26),
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: 360,
              height: 200,
              child: CustomPaint(
                painter: painter,
                foregroundPainter: foreground,
                child: Stack(
                  children: [
                    Positioned(
                      left: origin.dx + 43,
                      top: origin.dy + 56 + headDip,
                      width: 104,
                      height: 74,
                      child: TickerMode(
                        enabled: !thumbnail,
                        child: RepaintBoundary(
                          child: Transform.rotate(
                            angle: headTilt,
                            child: HazeFace(
                              state: face,
                              yawning: yawning,
                              voiceLevel: voiceLevel,
                              unmeteredSpeech: unmeteredSpeech,
                              framed: false,
                              look: look,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

const ink = Color(0xff162741);
const cream = Color(0xfffff9e4);
const gold = Color(0xffffc94e);
const peach = Color(0xffff806b);
const teal = Color(0xff39c9b3);
const blue = Color(0xff529cf2);
const violet = Color(0xff967aea);
const white = Color(0xffffffff);
const shade = Color(0x33213659);

class HazeBody {
  HazeBody(this.c);
  final Canvas c;

  Paint solid(Color color) => Paint()..color = color;

  void box(
    double x,
    double y,
    double w,
    double h,
    double r,
    Color color, [
    Color? bottom,
  ]) {
    final rect = Rect.fromLTWH(x, y, w, h);
    final paint = solid(color);
    if (bottom != null) {
      paint.shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color, bottom],
      ).createShader(rect);
    }
    c.drawRRect(RRect.fromRectAndRadius(rect, Radius.circular(r)), paint);
  }

  void oval(double x, double y, double rx, double ry, Color color) =>
      c.drawOval(
        Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
        solid(color),
      );

  void dot(double x, double y, double radius, Color color) =>
      c.drawCircle(Offset(x, y), radius, solid(color));

  void stroke(Path p, Color color, double width) => c.drawPath(
    p,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width,
  );

  void line(
    double x,
    double y,
    double a,
    double b,
    Color color,
    double width,
  ) => stroke(
    Path()
      ..moveTo(x, y)
      ..lineTo(a, b),
    color,
    width,
  );

  void at(double x, double y, double angle, void Function() draw) {
    c.save();
    c.translate(x, y);
    c.rotate(angle);
    draw();
    c.restore();
  }

  void star(double x, double y, double r, Color color) {
    final path = Path()..moveTo(x, y - r);
    for (int i = 1; i < 10; i++) {
      final a = i * math.pi / 5;
      final d = r * (i.isEven ? 1 : .56);
      path.lineTo(x + math.sin(a) * d, y - math.cos(a) * d);
    }
    c.drawPath(path..close(), solid(color));
  }

  /// Hands and feet are named from the viewer's side. Objects can follow
  /// either hand by using the same point in the foreground layer.
  void robot({
    Offset left = const Offset(49, 144),
    Offset right = const Offset(141, 144),
    double leftTurn = .43,
    double rightTurn = -.43,
    double liftLeft = 0,
    double liftRight = 0,
    double? cushion,
    double headTilt = 0,
    double headDip = 0,
    double? earmuffs,
  }) {
    oval(95, 176, 65, 9, shade);
    if (cushion != null) {
      oval(95, 173, 69 * cushion, 16, const Color(0xffac5982));
      oval(95, 168, 69 * cushion, 15, const Color(0xffffa6be));
    }
    // Feet, body and chest light.
    for (final (x, lift) in [(57.0, liftLeft), (103.0, liftRight)]) {
      box(x, 156 - lift, 30, 20, 9, const Color(0xff556483));
      box(x, 155 - lift, 30, 17, 9, white, const Color(0xffb6cee8));
      box(x + 6, 161 - lift, 15, 4, 2, teal);
    }
    box(62, 113, 66, 53, 24, const Color(0xff89a2c0));
    box(62, 111, 66, 51, 24, const Color(0xff7d98b6), white);
    box(80, 138, 30, 17, 8, ink);
    box(85, 143, 20, 6, 3, const Color(0xff40e3df));
    for (final (shoulder, hand, turn) in [
      (65.0, left, leftTurn),
      (125.0, right, rightTurn),
    ]) {
      line(shoulder, 139, hand.dx, hand.dy, const Color(0xff576482), 15);
      at(hand.dx, hand.dy, turn, () {
        box(-12, -15, 24, 32, 12, const Color(0xff869fc0));
        box(-12, -16, 24, 29, 12, white, const Color(0xffbddef0));
        box(-8, -12, 7, 14, 5, white);
      });
    }
    // Rotate the shell around the same display center as HazeStage.
    c.save();
    c.translate(95, 93 + headDip);
    c.rotate(headTilt);
    c.translate(-95, -93);
    // Little antenna and two ceramic shells around the real Haze display.
    line(95, 52, 95, 32, ink, 5);
    dot(95, 30, 10, const Color(0xffdc7256));
    dot(95, 28, 9, gold);
    dot(92, 25, 3, cream);
    box(23, 77, 144, 36, 14, const Color(0xff3d6482));
    box(30, 46, 130, 92, 38, const Color(0xff7897b5));
    box(30, 44, 130, 90, 38, white, const Color(0xffc2e6f6));
    box(37, 51, 116, 80, 32, const Color(0xff7c9dbd));
    box(38, 54, 114, 76, 31, const Color(0xff192e43), const Color(0xff070f1c));
    stroke(
      Path()
        ..moveTo(52, 71)
        ..quadraticBezierTo(57, 61, 74, 61),
      const Color(0x605481a6),
      3.5,
    );
    if (earmuffs != null) {
      at(0, -120 * (1 - earmuffs), 0, () {
        final band = Path()
          ..moveTo(26, 95)
          ..cubicTo(20, 8, 170, 8, 164, 95);
        stroke(band, ink, 12);
        stroke(band, gold, 6);
        for (final x in [17.0, 150.0]) {
          box(x - 3, 69, 29, 52, 14, ink);
          box(x, 72, 23, 46, 12, gold, peach);
          box(x + 4, 78, 5, 22, 3, cream);
        }
      });
    }
    c.restore();
  }
}
