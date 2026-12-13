part of 'day_scene.dart';

/// Times run from 0 (waiting) to 1 (first attempt) to 2 (resolution).
/// Fixed endpoints double as picture cues when movement is disabled.
class _RoutineArt extends HazeBody {
  _RoutineArt(super.c, this.time);
  final double time;

  double phase(double start, double end) => Curves.easeInOut.transform(
    ((time - start) / (end - start)).clamp(0.0, 1.0),
  );
  double arc(double t) => math.sin(math.pi * t);
  static const coral = Color(0xfffb616d);
  static const sea = Color(0xff298c95);
  static const plum = Color(0xff614786);

  void gleam(double x, double y, double radius) {
    if (radius <= 0) return;
    at(x, y, 0, () {
      c.scale(.72, 1);
      final p = Path()..moveTo(0, -radius);
      for (int i = 0; i < 4; i++) {
        final a = i * math.pi / 2;
        p.quadraticBezierTo(0, 0, radius * math.cos(a), radius * math.sin(a));
      }
      c.drawPath(p, solid(cream));
    });
  }

  void window() {
    box(209, -30, 126, 128, 12, shade);
    box(207, -32, 126, 126, 12, cream);
    box(
      214,
      -22,
      112,
      109,
      6,
      const Color(0xff7ad3ec),
      const Color(0xfff9edbd),
    );
    dot(296, 26, 16, gold);
    oval(241, 27, 21, 7, white);
    dot(242, 23, 10, white);
    oval(301, 79, 25, 12, teal);
    box(266, 0, 6, 92, 0, cream);
    box(213, 48, 113, 5, 0, cream);
    box(198, 86, 144, 12, 5, cream);
  }

  void room(DayTask? task) {
    if (task == null) {
      box(0, 0, 360, 200, 0, const Color(0xff242655), const Color(0xff907bc0));
      dot(295, 39, 25, const Color(0x28fff2b4));
      dot(295, 39, 18, const Color(0xffffe69e));
      dot(302, 33, 16, const Color(0xff474273));
      for (final (x, y, r) in [
        (29.0, 28.0, 6.0),
        (82.0, 61.0, 4.0),
        (248.0, 21.0, 4.0),
        (322.0, 91.0, 7.0),
        (51.0, 94.0, 3.0),
        (92.0, 18.0, 3.0),
        (272.0, 76.0, 3.0),
      ]) {
        gleam(x, y, r);
      }
      oval(57, 196, 240, 68, const Color(0xff7567af));
      oval(297, 198, 282, 70, const Color(0xff59508b));
      oval(180, 189, 139, 19, shade);
      return;
    }
    final (wall, light, rug) = switch (task) {
      DayTask.teeth => (const Color(0xff64c4cf), const Color(0xffa4e7df), blue),
      DayTask.clothes => (
        const Color(0xffb5a3f8),
        const Color(0xffebc3ed),
        violet,
      ),
      DayTask.breakfast => (
        const Color(0xff7ed7b6),
        const Color(0xfff6ecab),
        teal,
      ),
      DayTask.shoes => (
        const Color(0xffffa384),
        const Color(0xffffd998),
        const Color(0xff7b83dc),
      ),
      DayTask.bag => (const Color(0xff78b7e6), const Color(0xffb2ede4), sea),
      DayTask.tidy => (const Color(0xffa399ed), const Color(0xffffbfba), plum),
    };
    box(0, 0, 360, 200, 0, wall, light);
    for (double x = 0; x < 361; x += 36) {
      box(x, 0, task == DayTask.teeth ? 2 : 6, 142, 0, const Color(0x2affffff));
    }
    if (task == DayTask.teeth) {
      for (double y = 19; y < 140; y += 36) {
        line(0, y, 360, y, const Color(0x55ffffff), 2);
      }
      box(199, 15, 119, 12, 6, sea);
      box(212, 12, 89, 86, 8, peach, coral);
      box(212, 70, 89, 6, 0, cream);
      box(212, 80, 89, 3, 0, cream);
      box(219, 18, 6, 45, 3, const Color(0x66ffffff));
    } else if (task == DayTask.clothes) {
      box(195, 8, 139, 136, 10, plum);
      box(201, 14, 127, 134, 6, const Color(0xff8963b1));
      line(201, 34, 328, 34, gold, 6);
      stroke(
        Path()
          ..moveTo(271, 34)
          ..cubicTo(267, 21, 248, 37, 261, 43)
          ..lineTo(261, 51),
        cream,
        4,
      );
      stroke(
        Path()
          ..moveTo(261, 50)
          ..lineTo(215, 74)
          ..lineTo(307, 74)
          ..close(),
        cream,
        4,
      );
    } else if (task == DayTask.tidy) {
      stroke(
        Path()
          ..moveTo(-4, 3)
          ..quadraticBezierTo(180, 38, 364, -3),
        cream,
        2,
      );
      for (int i = 0; i < 10; i++) {
        final x = 18.0 + 36 * i;
        final y = 21 - (x - 164) * (x - 164) * .00062;
        line(x, y, x, y + 9, cream, 2);
        star(x, y + 12, 10, [cream, gold, teal][i % 3]);
      }
    } else {
      window();
    }
    box(0, 132, 360, 11, 0, cream);
    box(0, 143, 360, 57, 0, const Color(0xffdb935e), const Color(0xfff6c37b));
    for (double x = -54; x < 427; x += 60) {
      line(180 + .58 * (x - 180), 143, x, 200, shade, 1.3);
    }
    oval(181, 174, 188, 29, rug);
    oval(181, 173, 176, 24, const Color(0x40ffffff));
    if (task == DayTask.shoes) {
      // Succulent on a sunny windowsill.
      at(305, 85, 0, () {
        for (final turn in [-.94, -.45, .45, .94]) {
          at(0, -16, turn, () => oval(0, -14, 7, 18, turn < 0 ? sea : teal));
        }
        box(-15, -22, 30, 24, 7, coral);
        box(-18, -25, 36, 8, 3, peach);
      });
    }
  }

  void rest(bool front) {
    if (!front) {
      oval(95, 176, 106, 23, const Color(0xffb45489));
      oval(95, 171, 106, 22, const Color(0xffffa6be));
      oval(95, 165, 93, 17, const Color(0xffffccd2));
      robot(left: const Offset(70, 145), right: const Offset(120, 145));
      return;
    }
    // Feet turned forward, holding a little sleepy bear.
    for (final x in [65.0, 125.0]) {
      oval(x, 169, 19, 13, ink);
      oval(x, 167, 17, 12, white);
      oval(x, 169, 11, 7, teal);
    }
    at(95, 144, 0, () {
      final fur = const Color(0xffdf9062);
      for (final x in [-18.0, 18.0]) {
        dot(x, -12, 10, fur);
        dot(x, -12, 6, peach);
      }
      oval(0, 0, 25, 21, fur);
      oval(0, 7, 12, 8, cream);
      dot(0, 4, 3, ink);
      for (final x in [-10.0, 10.0]) {
        stroke(
          Path()
            ..moveTo(x - 4, -3)
            ..quadraticBezierTo(x, 1, x + 4, -3),
          ink,
          2,
        );
      }
    });
    for (final x in [69.0, 121.0]) {
      oval(x, 148, 11, 9, white);
    }
  }

  void shoe(double x, double y, double facing, double strap) {
    at(x, y, 0, () {
      c.scale(facing, 1);
      final outline = Path()
        ..moveTo(-21, 6)
        ..lineTo(-20, -10)
        ..quadraticBezierTo(-18, -15, -9, -10)
        ..quadraticBezierTo(1, -7, 6, -14)
        ..lineTo(17, -4)
        ..quadraticBezierTo(34, -4, 32, 8)
        ..close();
      c.drawPath(outline, solid(coral));
      box(-22, 6, 55, 9, 4, ink);
      box(-22, 4, 55, 8, 4, cream);
      star(-11, -2, 5, gold);
      at(3, -8, -.65 - 1.9 * strap, () {
        box(-2, -3, 17, 6, 3, white);
      });
    });
  }

  void shoes(bool front) {
    final a = phase(0, .85);
    final b = phase(1.1, 1.88);
    final liftA = 10 * arc(a), liftB = 10 * arc(b);
    if (!front) {
      robot(
        right: Offset(155 - 15 * a + 16 * b, 144 + 9 * a - 26 * b),
        left: Offset(47 + liftB, 142 + 8 * arc(b)),
        liftRight: liftA,
        liftLeft: liftB,
      );
      return;
    }
    // The shoes move separately, each under one lifted foot.
    shoe(267 - 201 * b, 164 + 14 * arc(b) - liftB, -1, 0);
    shoe(195 - 71 * a, 164 + 7 * arc(a) - liftA, 1, a * (1 - b));
    final ask = phase(.64, 1) * (1 - phase(1, 1.34));
    if (ask > 0) {
      at(225, 89, 0, () {
        c.scale(ask);
        dot(-42, 21, 5, cream);
        dot(-31, 15, 8, cream);
        box(-32, -33, 66, 66, 25, cream);
        box(-29, -30, 60, 60, 22, ink);
        at(
          -23,
          -24,
          0,
          () => const BoardPicture(
            BoardWord.help,
          ).paint(c, const Size.square(48)),
        );
      });
    }
    gleam(157, 145, 9 * b);
    gleam(25, 159, 7 * b);
  }

  void bubble(double x, double y, double r) {
    dot(x, y, r, const Color(0xaaefffff));
    dot(x - r * .25, y - r * .32, r * .34, white);
  }

  void teeth(bool front) {
    final brush = phase(0, .46) * (1 - phase(1.58, 2));
    final swish = math.sin(time * math.pi * 6) * brush;
    final hand = Offset(
      165 - 19 * brush + 7 * swish,
      127 - 7 * brush + swish * 2,
    );
    if (!front) {
      robot(right: hand, rightTurn: -.6 * brush);
      // Counter, cup and toothpaste.
      box(189, 151, 169, 15, 6, sea);
      box(184, 144, 175, 14, 6, cream);
      box(207, 100, 44, 45, 10, blue, sea);
      box(205, 97, 48, 9, 4, cream);
      star(228, 123, 11, gold);
      box(270, 77, 31, 62, 6, white);
      box(270, 89, 31, 22, 3, teal);
      box(273, 133, 25, 12, 3, blue);
      return;
    }
    at(hand.dx, hand.dy, -.1 + .16 * brush, () {
      box(-57, -3, 75, 9, 5, sea);
      box(-58, -5, 76, 8, 4, teal);
      box(-59, -7, 26, 10, 5, blue);
      for (int i = 0; i < 5; i++) {
        box(-57 + i * 5, -16, 4, 11, 2, cream);
      }
      box(-48, -19, 11, 4, 2, teal);
      oval(0, 4, 9, 6, white);
    });
    final foam = phase(.18, .66) * (1 - phase(1.25, 1.9));
    for (final (x, y, r) in [
      (85.0, 113.0, 7.0),
      (97.0, 109.0, 9.0),
      (108.0, 115.0, 6.0),
      (120.0, 107.0, 4.0),
    ]) {
      bubble(x + 5 * swish, y, foam * r);
    }
    final pop = phase(.47, 1);
    bubble(108 + 43 * arc(pop), 102 - 80 * pop, 11 * foam * pop);
    bubble(120 + 47 * arc(pop), 103 - 90 * pop, 6 * foam * pop);
    bubble(191, 64, 10 * foam);
    bubble(178, 45, 5 * foam);
    gleam(118, 105, 8 * phase(1.58, 2));
  }

  void smile(double x, double y, double scale) {
    at(x, y, 0, () {
      c.scale(scale);
      dot(-10, 0, 2.8, ink);
      dot(10, 0, 2.8, ink);
      stroke(
        Path()
          ..moveTo(-4, 3)
          ..quadraticBezierTo(0, 9, 4, 3),
        ink,
        2.3,
      );
      oval(-15, 4, 4, 2, peach);
      oval(15, 4, 4, 2, peach);
    });
  }

  void bag(bool front) {
    final up = phase(0, .92);
    final drop = phase(1.05, 1.62);
    final zip = phase(1.52, 2);
    final book = Offset(161 + 76 * up, 127 - 75 * up + 81 * drop);
    final hand = Offset.lerp(
      book - Offset(15 + 29 * up, -19 * (1 - up)),
      const Offset(164, 130),
      drop,
    )!;
    if (!front) {
      robot(
        right: hand,
        rightTurn: .33 * up,
        left: Offset(49 - 10 * zip, 144 - 19 * zip),
      );
      oval(242, 175, 76, 9, shade);
      box(214, 50, 53, 45, 19, gold);
      box(224, 60, 33, 32, 13, ink);
      box(175, 107, 133, 65, 18, blue);
      box(188, 65, 107, 112, 31, blue);
      box(193, 73, 97, 55, 22, ink);
      return;
    }
    at(book.dx, book.dy, .12 * (1 - up), () {
      box(-31, -32, 61, 66, 6, const Color(0xffa14562));
      box(-27, -28, 55, 54, 4, cream);
      box(-31, -30, 60, 59, 5, coral);
      box(-26, -30, 5, 59, 2, peach);
      star(3, -2, 17, gold);
    });
    // The pocket masks the book as it slides inside.
    box(188, 92, 107, 84, 23, const Color(0xff82dfff), blue);
    box(193, 95, 97, 7, 4, sea);
    box(188, 95 - 30 * zip, 107, 40 * zip + 1, 18, const Color(0xff81ddff));
    box(202, 113, 79, 54, 14, const Color(0xffe9923b));
    box(202, 110, 79, 52, 14, gold);
    smile(241, 138, 1.15);
    line(203, 98, 278, 98, ink, 4);
    final pull = 278 - 75 * zip;
    line(pull, 98, pull - 3, 109, coral, 7);
    gleam(185, 90, 9 * zip);
  }

  void clothes(bool front) {
    final lift = phase(0, .96);
    final down = phase(1.04, 1.92);
    if (!front) {
      robot(
        left: Offset(49 - 22 * lift, 144 - 50 * lift + 24 * down),
        right: Offset(155 + 23 * arc(lift), 139 - 49 * lift + 32 * down),
        rightTurn: .45,
      );
      return;
    }
    final width = 99 + 67 * lift - 80 * down;
    final pos = Offset(
      246 - 151 * lift,
      100 - 48 * lift + 89 * down - 31 * arc(lift),
    );
    at(pos.dx, pos.dy, .12 * arc(lift), () {
      c.scale(width / 100, (88 + 14 * lift - 61 * down) / 100);
      final shirt = Path()
        ..moveTo(-19, -46)
        ..lineTo(-33, -40)
        ..lineTo(-52, -10)
        ..lineTo(-35, 4)
        ..lineTo(-27, -2)
        ..lineTo(-27, 42)
        ..quadraticBezierTo(0, 51, 27, 42)
        ..lineTo(27, -2)
        ..lineTo(35, 4)
        ..lineTo(52, -10)
        ..lineTo(33, -40)
        ..lineTo(19, -46)
        ..cubicTo(16, -24, -16, -24, -19, -46)
        ..close();
      c.drawPath(shirt, solid(violet));
      stroke(shirt, plum, 2);
      for (final side in [-1.0, 1.0]) {
        line(side * 35, -5, side * 45, -13, cream, 4);
      }
      at(0, 8, 0, () {
        c.scale((88 + 14 * lift - 61 * down) / width, 1);
        dot(0, 0, 19, gold);
        smile(0, -1, .82);
      });
      line(-22, 36, 22, 36, cream, 3);
    });
    final tug = phase(.62, 1) * (1 - phase(1, 1.68));
    for (final x in [48.0, 142.0]) {
      oval(x, 94 + 36 * down, 11 * tug, 9 * tug, white);
    }
    gleam(160, 100, 9 * down);
  }

  void breakfast(bool front) {
    final bite = phase(0, .74);
    final sip = phase(1.16, 1.72);
    final away = phase(1.7, 2);
    final food = Offset(
      203 - 108 * bite + 108 * phase(1, 1.34),
      142 - 26 * bite + 26 * phase(1, 1.34) - 32 * arc(bite),
    );
    final cup = Offset(
      276 - 164 * sip + 42 * away,
      129 - 14 * sip + 17 * away - 32 * arc(sip),
    );
    final hand = Offset.lerp(
      food + const Offset(-33, 6),
      cup + const Offset(18, 0),
      phase(1.2, 1.63),
    )!;
    if (!front) {
      robot(right: Offset(hand.dx.clamp(117, 185), hand.dy));
      box(138, 151, 215, 33, 7, const Color(0xffcc774d));
      box(134, 143, 218, 22, 11, const Color(0xffffd18c));
      oval(209, 149, 58, 14, blue);
      oval(209, 146, 55, 13, cream);
      oval(235, 140, 21, 13, white);
      dot(235, 137, 9, gold);
      return;
    }
    at(food.dx, food.dy, -.28, () {
      final slice = Path()
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-22, -14, 44, 38),
            const Radius.circular(6),
          ),
        )
        ..addRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-27, -22, 54, 20),
            const Radius.circular(10),
          ),
        );

      final nibble = Path();
      if (time >= .82) {
        for (int i = 0; i < 3; i++) {
          nibble.addOval(
            Rect.fromCircle(center: Offset(-17.0 + i * 8, -21), radius: 7),
          );
        }
      }
      final crust = Path.combine(PathOperation.difference, slice, nibble);
      c.drawPath(crust, solid(const Color(0xffffda73)));
      stroke(crust, const Color(0xffa85b38), 4);
      smile(0, 4, .8);
    });
    at(cup.dx, cup.dy, -.24 * sip + .24 * away, () {
      box(-17, -24, 34, 47, 8, cream);
      box(-14, -12, 28, 32, 6, const Color(0xff59c9eb));
      dot(0, 5, 6, white);
    });
    oval(cup.dx + 13, cup.dy + 9, 8 * away, 6 * away, white);
    gleam(169, 78, 8 * away);
  }

  void tidy(bool front) {
    final toss = phase(0, .94);
    final fly = phase(1.04, 1.94);
    final ball = Offset(175 + 53 * toss, 119 - 72 * arc(toss) - 29 * toss);
    final rocket = Offset(167 + 101 * fly, 159 - 86 * arc(fly) - 75 * fly);
    if (!front) {
      robot(
        right: Offset(
          148 + 24 * arc(toss) + 21 * arc(fly),
          137 - 40 * arc(toss) - 46 * arc(fly),
        ),
      );
      oval(253, 173, 73, 9, shade);
      box(195, 86, 116, 66, 13, sea);
      return;
    }
    at(ball.dx, ball.dy, toss * 4, () {
      dot(0, 0, 22, coral);
      stroke(
        Path()
          ..moveTo(-19, -6)
          ..quadraticBezierTo(0, -16, 19, -6),
        cream,
        5,
      );
      dot(-8, 3, 5, peach);
    });
    at(rocket.dx, rocket.dy, -.38 + .68 * fly, () {
      box(-8, 10, 16, 15, 3, coral);
      c.drawPath(
        Path()
          ..moveTo(-13, 4)
          ..lineTo(-22, 20)
          ..lineTo(22, 20)
          ..lineTo(13, 4),
        solid(blue),
      );
      oval(0, -2, 13, 25, gold);
      dot(0, -7, 8, ink);
      dot(0, -7, 5, blue);
    });
    box(193, 105, 121, 69, 14, const Color(0xff5de2ad), sea);
    box(185, 99, 137, 16, 6, teal);
    box(228, 123, 50, 10, 5, ink);
    star(253, 150, 12, gold);
    gleam(181, 75, 10 * fly);
  }
}
