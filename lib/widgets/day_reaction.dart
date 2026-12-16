part of 'day_scene.dart';

/// A single, child-initiated response. Never advances or completes a step.
enum DayGesture {
  wave,
  sit,
  breathe,
  cuddle,
  stretch,
  sparkle,
  wonder,
  dance;

  static DayGesture forFeeling(BoardWord word) => switch (word) {
    BoardWord.happy => wave,
    BoardWord.sad => sit,
    BoardWord.angry => breathe,
    BoardWord.scared => cuddle,
    BoardWord.sleepy => stretch,
    BoardWord.excited => sparkle,
    _ => wonder,
  };
}

double _nod(double t) => 5 * math.pow(math.sin(math.pi * t), 2).toDouble();

Widget _dayReaction(DayScene scene, DayGesture move, bool still) {
  return TweenAnimationBuilder<double>(
    key: ValueKey((move, still)),
    tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
    duration: still
        ? Duration.zero
        : Duration(
            milliseconds: switch (move) {
              DayGesture.breathe => 3900,
              DayGesture.stretch => 2500,
              DayGesture.dance => 2100,
              _ => 1750,
            },
          ),
    builder: (context, t, _) {
      final pose = _GesturePose(move, t);
      return HazeStage(
        face: scene.face,
        look: scene.look,
        voiceLevel: scene.voiceLevel,
        unmeteredSpeech: scene.unmeteredSpeech,
        origin: pose.origin,
        headTilt: pose.tilt,
        headDip: pose.dip,
        yawning: move == DayGesture.stretch && t > .25 && t < .78,
        painter: _GesturePainter(pose),
      );
    },
  );
}

/// Coordinates are in the same 360 × 200 space as the task illustrations.
/// The display and ceramic head share a pivot so the eyes stay in the shell.
class _GesturePose {
  _GesturePose(this.move, this.t);
  final DayGesture move;
  final double t;

  double ease(double a, double b) =>
      Curves.easeInOut.transform(((t - a) / (b - a)).clamp(0.0, 1.0));
  double get settle => ease(0, .68);
  double get swing => math.sin(t * math.pi * 4) * math.sin(t * math.pi);
  double get breath => ease(0, .38) * (1 - ease(.43, 1));
  double get reach => ease(0, .43) * (1 - .55 * ease(.65, 1));
  Offset get origin => switch (move) {
    DayGesture.dance => Offset(85 + 15 * swing, -6 * swing.abs()),
    DayGesture.sit => Offset(85 - 21 * settle, 3 * settle),
    DayGesture.stretch => Offset(85, -4 * reach),
    _ => const Offset(85, 0),
  };
  double get tilt => switch (move) {
    DayGesture.wonder => -.17 * settle + .08 * swing,
    DayGesture.sit => .08 * settle,
    DayGesture.cuddle => -.085 * settle,
    DayGesture.stretch => .09 * reach,
    DayGesture.wave => .06 * swing - .06 * settle,
    DayGesture.dance => .12 * swing + .14 * ease(.80, 1),
    DayGesture.sparkle => -.07 * settle,
    DayGesture.breathe => 0,
  };
  double get dip => switch (move) {
    DayGesture.sit || DayGesture.cuddle => 3 * settle,
    DayGesture.breathe => 2 - 5 * breath,
    DayGesture.wonder => _nod(t),
    DayGesture.stretch => -3 * reach,
    _ => 0,
  };
}

class _GesturePainter extends CustomPainter {
  const _GesturePainter(this.pose);
  final _GesturePose pose;

  @override
  void paint(Canvas canvas, Size size) {
    final art = _GestureArt(canvas, pose);
    art.garden();
    art.at(pose.origin.dx, pose.origin.dy, 0, art.respond);
  }

  @override
  bool shouldRepaint(_GesturePainter oldDelegate) =>
      oldDelegate.pose.move != pose.move || oldDelegate.pose.t != pose.t;
}

class _GestureArt extends _RoutineArt {
  _GestureArt(Canvas canvas, this.pose) : super(canvas, pose.t);
  final _GesturePose pose;

  void garden() {
    final night =
        pose.move == DayGesture.stretch || pose.move == DayGesture.cuddle;
    final warm =
        pose.move == DayGesture.dance || pose.move == DayGesture.sparkle;
    final (sky, horizon) = switch ((night, warm)) {
      (true, _) => (const Color(0xff343e83), const Color(0xffbea3e4)),
      (_, true) => (const Color(0xffffa880), const Color(0xffffe8ad)),
      _ => (const Color(0xff75c6eb), const Color(0xffdef6ed)),
    };
    box(0, 0, 360, 200, 0, sky, horizon);
    if (night) {
      dot(316, 41, 32, const Color(0x24ffe8ad));
      dot(316, 41, 21, const Color(0xffffe29a));
      dot(324, 35, 19, const Color(0xff525394));
      for (final (x, y) in [
        (35.0, 32.0),
        (69.0, 57.0),
        (236.0, 26.0),
        (333.0, 90.0),
        (79.0, 103.0),
      ]) {
        gleam(x, y, 5);
      }
    } else {
      dot(318, 38, 32, const Color(0x48ffffe1));
      dot(318, 38, 23, gold);
      for (final x in [39.0, 330.0]) {
        at(x, x < 100 ? 33 : 61, 0, () {
          if (warm) c.scale(.72);
          oval(-13, 0, 23, 9, white);
          oval(2, -6, 16, 14, white);
          oval(16, 0, 15, 8, white);
        });
      }
    }
    oval(
      62,
      176,
      160,
      60,
      night ? const Color(0xff887abe) : const Color(0xff83d5ad),
    );
    oval(
      320,
      173,
      166,
      65,
      night ? const Color(0xff6b69ae) : const Color(0xff53bcb0),
    );
    oval(
      173,
      221,
      300,
      85,
      night ? const Color(0xff5a5698) : const Color(0xff389e94),
    );
    oval(180, 179, 134, 16, const Color(0x30103758));
    for (final x in [22.0, 48.0, 317.0, 344.0]) {
      final y = x == 22 || x == 317 ? 169.0 : 189.0;
      final leaf = night ? const Color(0xffa39adc) : const Color(0xff97dc90);
      line(x, y, x, y - 13, leaf, 2.6);
      at(x - 5, y - 3, .6, () => oval(0, 0, 7, 3, leaf));
      for (var i = 0; i < 5; i++) {
        final a = math.pi * 2 * i / 5;
        dot(x + 4 * math.sin(a), y - 14 + 4 * math.cos(a), 3.8, cream);
      }
      dot(x, y - 14, 3.5, gold);
    }
  }

  void respond() {
    final s = pose.settle;
    final swing = pose.swing;
    final move = pose.move;
    final dance = move == DayGesture.dance;
    final stretch = move == DayGesture.stretch;
    final cheer = dance || move == DayGesture.sparkle;
    final hold = move == DayGesture.cuddle || move == DayGesture.breathe;
    final open = stretch
        ? pose.reach
        : cheer
        ? s
        : 0.0;
    final spread = hold ? -22 * s : 38 * open;
    final high = 44 * open;
    final wave = move == DayGesture.wave;
    final ask = move == DayGesture.wonder;
    final reachRight = wave || ask ? s : 0.0;
    final bounce = dance ? 24 * swing + 26 * pose.ease(.80, 1) : 0.0;
    robot(
      left: Offset(49 - spread, 144 - high + bounce),
      right: Offset(
        141 + spread + 39 * reachRight + (wave ? 8 * swing : 0),
        144 - high - bounce - (ask ? 23 : 57) * reachRight,
      ),
      leftTurn: .43 - .92 * open,
      rightTurn:
          -.43 +
          .92 * open +
          (ask ? 1.55 : .85) * reachRight +
          (wave ? .55 * swing : 0),
      liftLeft: dance ? 18 * math.max(0, -swing) : 0,
      liftRight: dance ? 18 * math.max(0, swing) + 8 * pose.ease(.85, 1) : 0,
      cushion: move == DayGesture.sit ? 1.25 : null,
      headTilt: pose.tilt,
      headDip: pose.dip,
    );
    switch (move) {
      case DayGesture.sit:
        for (final x in [67.0, 123.0]) {
          oval(x, 170, 19, 12, ink);
          oval(x, 168, 17, 11, white);
          oval(x, 169, 11, 6, teal);
        }
        at(216, 143, .05, () {
          c.scale(.55);
          teddy(s);
        });
        _heart(184, 105 - 22 * s, .5 + .32 * s);
      case DayGesture.cuddle:
        at(95, 160 - 10 * s, -.08, () {
          c.scale(.46);
          teddy(s);
        });
        for (final side in [-1, 1]) {
          oval(95 + side * (46 - 21 * s), 151 - 3 * s, 12, 9, white);
        }
      case DayGesture.breathe:
        // A single slow outward breath, with a leaf travelling on the breeze.
        final out = pose.ease(.39, 1);
        at(166 + 10 * out, 103 - 7 * out, 0, () {
          final wind = Path()
            ..moveTo(0, -4)
            ..cubicTo(19, -5, 27, -14, 21, -21)
            ..quadraticBezierTo(16, -26, 12, -19)
            ..moveTo(3, 3)
            ..cubicTo(16, 3, 21, 6, 19, 12)
            ..quadraticBezierTo(17, 17, 12, 14);
          stroke(wind, const Color(0x75459eba), 5);
          stroke(wind, white, 2.6);
        });
        at(
          204 + 18 * out,
          108 - 34 * math.sin(out * math.pi) - 10 * out,
          .3 - out * 1.5,
          () {
            oval(0, 0, 16, 8, const Color(0xff388c76));
            line(-12, 0, 12, 0, const Color(0xffdbf4b1), 2);
          },
        );
      case DayGesture.wave:
        _heart(5, 100 - 22 * s, .48 + .4 * s);
        _heart(26, 61 - 16 * s, .47);
      case DayGesture.stretch:
        for (var i = 0; i < 3; i++) {
          final x = 171.0 + 13 * i;
          final y = 79.0 - 15 * i - 6 * pose.reach;
          final r = 3.0 + i;
          stroke(
            Path()
              ..moveTo(x - r, y - r)
              ..lineTo(x + r, y - r)
              ..lineTo(x - r, y + r)
              ..lineTo(x + r, y + r),
            cream,
            2.5,
          );
        }
      case DayGesture.wonder:
        for (var i = 0; i < 3; i++) {
          final y = 79.0 - 5 * arc(pose.ease(.12 * i, .6 + .12 * i));
          dot(170.0 + 16 * i, y, 6, white);
          dot(170.0 + 16 * i, y, 4, i == 1 ? peach : violet);
        }
      case DayGesture.sparkle:
      case DayGesture.dance:
        _celebrate(dance);
    }
  }

  void _heart(double x, double y, double scale) {
    at(x, y, -.14, () {
      c.scale(scale);
      final heart = Path()
        ..moveTo(0, 17)
        ..cubicTo(-31, -3, -11, -23, 0, -10)
        ..cubicTo(11, -23, 31, -3, 0, 17);
      stroke(heart, cream, 4);
      c.drawPath(heart, solid(const Color(0xffff6283)));
      oval(-7, -6, 3, 2, white);
    });
  }

  void _celebrate(bool dance) {
    final s = pose.settle;
    for (final side in [-1, 1]) {
      final x = 95.0 + side * 88;
      final y = 78.0 - 28 * s;
      at(x, y, side * (.23 + .4 * pose.swing), () {
        if (s == 0) return;
        if (dance) {
          c.scale(s);
          oval(-6, 8, 9, 6, _RoutineArt.plum);
          line(0, 6, 0, -15, _RoutineArt.plum, 5);
          stroke(
            Path()
              ..moveTo(0, -15)
              ..quadraticBezierTo(13, -12, 10, -4),
            _RoutineArt.plum,
            5,
          );
        } else {
          star(0, 0, 21 * s, cream);
          star(0, 0, 16 * s, gold);
        }
      });
      gleam(x + side * 26, y + 27, 8 * s);
      gleam(x - side * 27, y - 22, 6 * s);
      if (!dance) continue;
      for (var i = 0; i < 6; i++) {
        final u = pose.ease(.04 * i, .8 + .04 * i);
        final dx = side * (68 + u * (38 + 7 * i));
        final dy = 114.0 - 66 * math.sin(u * math.pi) + u * (i * 22 - 80);
        at(95 + dx, dy, side * (u * 4 + i), () {
          box(-3, -6, 6, 12, 2, [violet, cream, peach][i % 3]);
        });
      }
    }
  }
}
