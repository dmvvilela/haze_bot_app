part of 'haze_face.dart';

// Conversation poses are temporary. They never become saved facial presets
// or possible answers in the feelings game.
const _thinkingPose = _FacePose(
  left: _EyePose(open: 1.02, width: 1.02, round: .9),
  right: _EyePose(open: .83, droop: .21, round: .85),
  mouthWide: .46,
  mouthCurve: -.11,
  smirk: .95,
  blush: .58,
  gazeBias: Offset(.09, -.09),
  energy: .25,
);
const _listeningPose = _FacePose(
  left: _EyePose(open: 1.06, round: 1),
  right: _EyePose(open: 1.06, round: 1),
  mouthWide: .58,
  mouthCurve: .38,
  blush: .49,
  energy: .4,
);
const _yawnPose = _FacePose(
  left: _EyePose(arc: 1),
  right: _EyePose(arc: 1),
  mouthO: 1,
  mouthOpen: .84,
  mouthWide: .53,
  mouthCurve: .06,
  energy: .12,
  blush: .75,
);
const _reactionPoses = {
  HazeReaction.welcome: _FacePose(
    left: _EyePose(smile: .33, round: .85),
    right: _EyePose(arc: 1),
    mouthWide: .87,
    mouthCurve: .94,
    blush: .78,
    tilt: -.048,
  ),
  HazeReaction.thankful: _FacePose(
    left: _EyePose(open: .83, round: .95, smile: .46),
    right: _EyePose(open: .83, round: .95, smile: .46),
    mouthWide: .6,
    mouthCurve: .87,
    blush: 1,
    tilt: .055,
    gazeBias: Offset(-.27, .36),
  ),
  HazeReaction.hug: _FacePose(
    left: _EyePose(arc: 1),
    right: _EyePose(arc: 1),
    mouthWide: .82,
    mouthCurve: .96,
    blush: 1,
    energy: .32,
  ),
  HazeReaction.proud: _FacePose(
    left: _EyePose(open: 1.03, smile: .2, round: 1),
    right: _EyePose(open: 1.03, smile: .2, round: 1),
    mouthCurve: 1,
    mouthOpen: .67,
    mouthWide: 1.14,
    blush: .84,
    energy: .88,
    sparkle: .8,
    gazeBias: Offset(0, -.15),
  ),
  HazeReaction.caring: _FacePose(
    left: _EyePose(open: .91, slant: -.47, round: .98),
    right: _EyePose(open: .91, slant: -.47, round: .98),
    mouthCurve: .26,
    mouthWide: .61,
    blush: .64,
    tilt: -.06,
    energy: .2,
    gazeBias: Offset(0, .12),
  ),
  HazeReaction.peaceful: _FacePose(
    left: _EyePose(arc: 1),
    right: _EyePose(arc: 1),
    mouthCurve: .48,
    mouthWide: .6,
    blush: .55,
    energy: .13,
  ),
  HazeReaction.playful: _FacePose(
    left: _EyePose(arc: 1),
    right: _EyePose(arc: 1),
    mouthCurve: 1,
    mouthOpen: .95,
    mouthWide: 1.1,
    blush: 1,
    tilt: -.065,
    energy: .85,
  ),
  HazeReaction.curious: _FacePose(
    left: _EyePose(open: .82, droop: .16, round: .8),
    right: _EyePose(open: 1.09, width: 1.06, round: 1),
    mouthWide: .6,
    mouthO: .78,
    mouthOpen: .04,
    blush: .48,
    tilt: .08,
    gazeBias: Offset(.2, -.18),
  ),
};

extension _ConversationArt on _HazeFacePainter {
  Color get _ice => Color.lerp(eyeColor, Colors.white, .54)!;
  Color get _rose => Color.lerp(mouthColor, const Color(0xffffced6), .58)!;
  static const _gold = Color(0xffffd787);

  Paint _line(Color color, double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width
    ..color = color;

  void _drawThought(Canvas canvas) {
    // Keep the tail clear of costumes and the brow as Haze looks upwards.
    final left = look.accessory == HazeAccessory.comet;
    canvas.save();
    canvas.translate(left ? 104 : 296, 84 + math.sin(activityTime * 1.65) * 2);
    if (left) canvas.scale(-1.0, 1.0);
    final cloud = Path()
      ..moveTo(-25, 20)
      ..cubicTo(-52, 19, -52, -13, -30, -15)
      ..cubicTo(-27, -37, 3, -39, 12, -23)
      ..cubicTo(25, -30, 39, -20, 38, -9)
      ..cubicTo(56, 4, 44, 23, 26, 21)
      ..cubicTo(17, 29, 3, 28, -4, 22)
      ..quadraticBezierTo(-16, 27, -25, 20)
      ..close();
    final trail = Path()
      ..addOval(Rect.fromCircle(center: const Offset(-32, 32), radius: 6))
      ..addOval(Rect.fromCircle(center: const Offset(-45, 42), radius: 3.2));
    final pearl = Color.lerp(_ice, Colors.white, .69)!;
    canvas.drawPath(
      cloud,
      Paint()
        ..color = eyeColor.withValues(alpha: .25)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.drawPath(trail, Paint()..color = pearl);
    canvas.drawPath(
      cloud,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white, pearl, _ice],
        ).createShader(cloud.getBounds()),
    );
    canvas.drawPath(cloud, _line(_ice, 2));
    for (var i = 0; i < 3; i++) {
      final pulse = .5 + .5 * math.sin(activityTime * 3 - i * 1.3);
      canvas.drawCircle(
        Offset((i - 1) * 17.0, 2 - 5 * pulse),
        4.8 + pulse * .8,
        Paint()
          ..color = Color.lerp(
            const Color(0xff4a7a89),
            const Color(0xff143444),
            pulse,
          )!,
      );
    }
    canvas.restore();
  }

  void _drawReaction(Canvas canvas) {
    if (!thinking && !listening && reaction == null) return;
    // The cheeks and silhouette convey the same expression with motion off.
    final cheek = _line(_rose.withValues(alpha: .77), 3.6);
    for (final x in [93.0, 307.0]) {
      for (var i = -1; i <= 1; i++) {
        final base = Offset(x + i * 9, 283 + gaze.dy * 5);
        canvas.drawLine(
          base + const Offset(-2, 4),
          base + const Offset(2, -4),
          cheek,
        );
      }
    }
    if (thinking) {
      _brow(canvas, left: true, height: 136, angle: -.16);
      _brow(canvas, left: false, height: 157, angle: .22);
      return;
    }
    if (listening) {
      _rays(canvas, left: true);
      _rays(canvas, left: false);
      return;
    }
    switch (reaction) {
      case HazeReaction.welcome:
        _mitten(canvas, const Offset(322, 327), -.47 + .18 * math.sin(t * 4));
        _rays(canvas, left: true);
      case HazeReaction.thankful:
        _heart(canvas, const Offset(300, 96), 19);
        _heart(canvas, const Offset(329, 73), 10);
      case HazeReaction.hug:
        _heart(
          canvas,
          Offset(
            200,
            look.accessory == HazeAccessory.crown ||
                    look.accessory == HazeAccessory.headphones
                ? 70
                : 134,
          ),
          35,
        );
        for (final side in [-1, 1]) {
          _mitten(
            canvas,
            Offset(200 + side * 85, 328 - math.sin(t * 2) * 3),
            side * -.68,
            mirror: side < 0,
          );
        }
      case HazeReaction.proud:
        if (blinkMul > .7) {
          for (final x in [134.0, 266.0]) {
            final center = Offset(x + gaze.dx * 16, 208 + gaze.dy * 12);
            final star = HazeCosmetics.star(center, 30 + math.sin(t * 2) * 1.5);
            canvas.drawPath(star, _line(Colors.white, 4));
            canvas.drawPath(
              star,
              Paint()
                ..shader = const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xffffecaa), Color(0xffffad43)],
                ).createShader(star.getBounds()),
            );
          }
        }
      case HazeReaction.caring:
        _brow(canvas, left: true, height: 158, angle: -.34);
        _brow(canvas, left: false, height: 158, angle: .34);
        _heart(canvas, const Offset(200, 288), 14);
      case HazeReaction.peaceful:
        final moon = Path.combine(
          PathOperation.difference,
          Path()..addOval(
            Rect.fromCircle(center: const Offset(290, 126), radius: 21),
          ),
          Path()..addOval(
            Rect.fromCircle(center: const Offset(299, 117), radius: 19),
          ),
        );
        canvas.drawPath(moon, Paint()..color = _gold);
        for (final point in [const Offset(307, 107), const Offset(325, 132)]) {
          canvas.drawPath(_sparklePath(point, 7), Paint()..color = _ice);
        }
      case HazeReaction.playful:
        _rays(canvas, left: true);
        _rays(canvas, left: false);
      case HazeReaction.curious:
        _brow(canvas, left: false, height: 131, angle: -.23);
        final mark = Path()
          ..moveTo(303, 94)
          ..cubicTo(306, 75, 337, 80, 331, 98)
          ..cubicTo(328, 106, 317, 106, 317, 115);
        canvas.drawPath(mark, _line(_gold, 6.5));
        canvas.drawCircle(const Offset(317, 128), 3.8, Paint()..color = _gold);
      case null:
        break;
    }
  }

  void _brow(
    Canvas canvas, {
    required bool left,
    required double height,
    required double angle,
  }) {
    canvas.save();
    canvas.translate((left ? 134 : 266) + gaze.dx * 16, height + gaze.dy * 12);
    canvas.rotate(angle);
    canvas.drawPath(
      Path()
        ..moveTo(-17, 1)
        ..quadraticBezierTo(0, -7, 17, 1),
      _line(_ice, 6),
    );
    canvas.restore();
  }

  void _rays(Canvas canvas, {required bool left}) {
    final side = left ? -1 : 1;
    final ray = _line(listening ? _ice : _gold, 4.5);
    for (var i = -1; i <= 1; i++) {
      final from = Offset(200 + side * 125, 191 + i * 17);
      canvas.drawLine(
        from,
        from.translate(side * (i == 0 ? 16.0 : 10.0), i * 6.0),
        ray,
      );
    }
  }

  void _heart(Canvas canvas, Offset position, double radius) {
    final size = radius * (1 + .05 * math.sin(t * 2.3));
    canvas.drawPath(
      _heartPath(position, size),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [_rose, mouthColor],
        ).createShader(Rect.fromCircle(center: position, radius: size * .7)),
    );
    canvas.drawCircle(
      position.translate(-size * .36, -size * .38),
      size * .11,
      Paint()..color = Colors.white.withValues(alpha: .8),
    );
  }

  void _mitten(
    Canvas canvas,
    Offset center,
    double angle, {
    bool mirror = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    if (mirror) canvas.scale(-1.0, 1.0);
    final hand = Path()
      ..moveTo(-17, 15)
      ..cubicTo(-24, 8, -30, -5, -22, -9)
      ..quadraticBezierTo(-17, -12, -13, -5)
      ..lineTo(-13, -19)
      ..cubicTo(-13, -28, -2, -28, -2, -19)
      ..lineTo(-2, -24)
      ..cubicTo(-2, -33, 9, -33, 9, -24)
      ..lineTo(9, -18)
      ..cubicTo(9, -27, 19, -26, 19, -17)
      ..lineTo(19, 4)
      ..cubicTo(19, 27, -6, 29, -17, 15)
      ..close();
    canvas.drawPath(hand, _line(const Color(0xff142a37), 7));
    canvas.drawPath(
      hand,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, _ice, eyeColor],
        ).createShader(hand.getBounds()),
    );
    canvas.drawPath(hand, _line(_ice, 2));
    canvas.drawLine(
      const Offset(-9, 13),
      const Offset(10, 13),
      _line(eyeColor.withValues(alpha: .7), 3),
    );
    canvas.restore();
  }
}
