part of 'story_scene.dart';

/// One 360 × 200 stage for the storybook and the small cover illustrations.
class _Art {
  _Art(this.c);
  final Canvas c;
  static const ink = Color(0xff162741);
  static const cream = Color(0xfffff9e4);
  static const gold = Color(0xffffc94e);
  static const peach = Color(0xffff806b);
  static const teal = Color(0xff39c9b3);
  static const blue = Color(0xff529cf2);
  static const violet = Color(0xff967aea);
  static const white = Color(0xffffffff);
  static const shade = Color(0x33213659);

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

  void robot(StoryAction? action, double t) {
    final resting = action == StoryAction.rest;
    oval(95, 176, 65, 9, shade);
    if (resting) {
      oval(95, 173, 69 * t, 16, const Color(0xffac5982));
      oval(95, 168, 69 * t, 15, const Color(0xffffa6be));
    }
    // Feet, body and chest light.
    for (final x in [57.0, 103.0]) {
      box(x, 156, 30, 20, 9, const Color(0xff556483));
      box(x, 155, 30, 17, 9, white, const Color(0xffb6cee8));
      box(x + 6, 161, 15, 4, 2, teal);
    }
    box(62, 113, 66, 53, 24, const Color(0xff89a2c0));
    box(62, 111, 66, 51, 24, const Color(0xff7d98b6), white);
    box(80, 138, 30, 17, 8, ink);
    box(85, 143, 20, 6, 3, const Color(0xff40e3df));
    for (final left in [true, false]) {
      final reach = !left && action == StoryAction.close ? t : 0.0;
      final x = left ? 49.0 : 141 + 26 * reach;
      final y = 144 - 18 * reach;
      line(left ? 65 : 125, 139, x, y, const Color(0xff576482), 15);
      at(x, y, left ? .43 : -.43 + reach, () {
        box(-12, -15, 24, 32, 12, const Color(0xff869fc0));
        box(-12, -16, 24, 29, 12, white, const Color(0xffbddef0));
        box(-8, -12, 7, 14, 5, white);
      });
    }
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
    if (action == StoryAction.earmuffs) {
      at(0, -120 * (1 - t), 0, () {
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
  }

  void cloud(double x, double y, double scale) {
    at(x, y, 0, () {
      c.scale(scale);
      dot(-14, 1, 11, cream);
      dot(0, -6, 18, cream);
      dot(19, 1, 11, cream);
      box(-32, 0, 68, 13, 7, cream);
    });
  }

  void playroom() {
    box(0, 0, 360, 200, 0, const Color(0xffefa798), const Color(0xffffd597));
    for (double x = 10; x < 360; x += 26) {
      box(x, 0, 5, 144, 0, const Color(0x22ffffff));
    }
    box(213, -22, 122, 130, 11, shade);
    box(210, -26, 122, 130, 11, cream);
    box(
      217,
      -20,
      108,
      117,
      6,
      const Color(0xff77baf4),
      const Color(0xffb7eded),
    );
    cloud(276, 37, .88);
    cloud(238, 68, .53);
    oval(278, 92, 46, 14, teal);
    box(268, 0, 6, 98, 0, cream);
    box(217, 48, 108, 5, 0, cream);
    box(200, 95, 141, 12, 5, cream);
    for (final (x, y) in [
      (21.0, 28.0),
      (56.0, 15.0),
      (148.0, 23.0),
      (180.0, 51.0),
    ]) {
      line(x, 0, x, y, cream, 1.8);
      star(x, y, 11, cream);
    }
    box(0, 126, 360, 10, 0, cream);
    box(0, 136, 360, 64, 0, const Color(0xffd88a60), const Color(0xfff6bc75));
    for (double x = -60; x <= 420; x += 64) {
      line(180 + (x - 180) * .55, 137, x, 200, shade, 1.5);
    }
    oval(158, 174, 187, 35, const Color(0xff6377b6));
    oval(158, 170, 187, 35, const Color(0xffa6b4f9));
    oval(158, 170, 175, 28, const Color(0xff8996de));
  }

  void block(Offset p, double angle, Color color, int shape) {
    at(p.dx, p.dy, angle, () {
      box(-16, -14, 32, 32, 5, const Color(0xff774c55));
      box(-16, -16, 32, 32, 5, color);
      box(-13, -14, 26, 3, 2, const Color(0x88ffffff));
      switch (shape) {
        case 0:
          star(0, 1, 10, cream);
        case 1:
          dot(0, 1, 8, cream);
        case 2:
          box(-7, -6, 14, 14, 3, cream);
        default:
          stroke(
            Path()
              ..moveTo(-8, 7)
              ..lineTo(0, -6)
              ..lineTo(8, 7)
              ..close(),
            cream,
            3,
          );
      }
    });
  }

  void blocks(StoryAction? action, double progress) {
    final bridge = action == StoryAction.bridge;
    final drive = bridge ? Curves.easeInOut.transform(progress) : 0.0;
    final car = 310 - 73 * drive;
    // The long block starts under the tower and becomes the bridge deck.
    final deck = 157 - 36 * drive;
    box(191, deck - 16, 92, 32, 5, violet);
    box(194, deck - 14, 86, 3, 2, const Color(0x88ffffff));
    star(237, deck, 10, cream);
    oval(car, 175, 27, 5, shade);
    box(car - 15, 149, 28, 20, 8, peach);
    box(car - 11, 152, 20, 9, 4, cream);
    box(car - 22, 158, 44, 13, 5, const Color(0xffe44753));
    for (final x in [car - 13, car + 13]) {
      dot(x, 170, 7, ink);
      dot(x, 170, 3, cream);
    }
    // Top blocks travel further and turn as gravity pulls the tower apart.
    const pieces = [
      (Offset(239, 124), Offset(239, 124), Offset(195, 153), 0.0, teal),
      (Offset(239, 91), Offset(180, 151), Offset(279, 153), -.24, blue),
      (Offset(239, 58), Offset(276, 122), Offset(221, 88), .35, peach),
      (Offset(239, 25), Offset(314, 129), Offset(254, 88), .18, gold),
    ];
    for (final (i, piece) in pieces.indexed) {
      final (start, fallen, built, tilt, color) = piece;
      final fall = action != null
          ? 1.0
          : ((progress - .28 - i * .045) / .55).clamp(0.0, 1.0);
      final drop = Curves.bounceOut.transform(fall);
      final p = Offset.lerp(start, fallen, drop)!;
      final wobble = math.sin(math.pi * 4 * progress) * i * (1 - fall) * 2.7;
      final center =
          Offset.lerp(p, built, drive)! +
          Offset(wobble, -(10 + 6 * i) * math.sin(math.pi * drive));
      block(center, (tilt * drop + wobble / 60) * (1 - drive), color, i);
    }
  }

  void stage() {
    box(0, 0, 360, 200, 0, const Color(0xff9674cc), const Color(0xffffb4af));
    oval(314, 77, 33, 33, const Color(0xffffdf8d));
    cloud(198, 57, .68);
    cloud(329, 92, .6);
    oval(56, 141, 152, 61, const Color(0xff9667b6));
    oval(315, 141, 160, 39, const Color(0xff7953ac));
    box(0, 141, 360, 59, 0, const Color(0xff684b97), const Color(0xff514179));
    oval(167, 169, 215, 26, const Color(0x33ffc8c5));
    stroke(
      Path()
        ..moveTo(-4, 3)
        ..quadraticBezierTo(180, 53, 365, -4),
      cream,
      2,
    );
    const flags = [teal, gold, peach, blue];
    for (int i = 0; i < 12; i++) {
      final x = 14.0 + i * 30;
      final y = 26 - ((x - 170) * (x - 170)) * .0008;
      at(x, y, (170 - x) * .0016, () {
        c.drawPath(
          Path()
            ..moveTo(-10, 0)
            ..lineTo(10, 0)
            ..lineTo(0, 16)
            ..close(),
          solid(flags[i % 4]),
        );
      });
    }
    for (final x in [17.0, 185.0, 338.0]) {
      star(x, 115, 6, cream);
      star(x + 9, 127, 3.5, gold);
    }
  }

  void drum(double t, {required bool muted}) {
    final beat = math.sin(t * math.pi * 5).abs();
    oval(261, 172, 69, 10, shade);
    oval(261, 154, 63, 21, ink);
    box(198, 103, 126, 51, 0, const Color(0xffff825b), const Color(0xffcd3d59));
    oval(261, 153, 63, 16, const Color(0xffcd3d59));
    for (int i = 0; i < 4; i++) {
      final x = 201.0 + 30 * i;
      final y = i == 0 || i == 3 ? 152.0 : 158.0;
      line(x, 115, x + 15, y, cream, 4);
      line(x + 15, y, x + 30, 115, cream, 4);
      dot(x + 15, y, 5, gold);
    }
    oval(261, 107, 65, 23, ink);
    oval(261, 104, 65, 21, gold);
    oval(261, 101, 59, 17, cream);
    for (final left in [true, false]) {
      final y = left ? 95 - 26 * beat : 68 + 26 * beat;
      final x = left ? 242.0 : 283.0;
      line(x, y, left ? 210 : 329, 54, ink, 9);
      line(x, y, left ? 210 : 329, 54, gold, 5);
      dot(x, y, 10, const Color(0xffc94c5c));
      dot(x, y - 2, 9, peach);
      dot(x - 2, y - 5, 3, cream);
    }
    for (final (x, y, k) in [
      (184.0, 84.0, .9),
      (268.0, 67.0, 1.1),
      (339.0, 127.0, .7),
    ]) {
      at(x, y - 6 * beat, .22, () {
        c.scale(k * (muted ? 1 - .55 * t : 1));
        oval(0, 0, 8, 5, ink);
        line(6, 0, 6, -18, ink, 4);
        line(6, -18, 14, -15, ink, 6);
      });
    }
  }

  void garden() {
    box(0, 0, 360, 200, 0, const Color(0xff68c7df), const Color(0xfffff3ab));
    dot(292, 34, 28, const Color(0xffffe797));
    cloud(39, 49, .8);
    cloud(267, 45, .72);
    cloud(186, 21, .53);
    oval(285, 149, 185, 70, const Color(0xff6bcab1));
    oval(58, 151, 194, 55, const Color(0xff3fa68c));
    box(0, 142, 360, 58, 0, const Color(0xffbae576), const Color(0xff70ba67));
    for (final (x, y, r) in [
      (7.0, 176.0, 24.0),
      (336.0, 164.0, 33.0),
      (350.0, 185.0, 41.0),
      (307.0, 189.0, 20.0),
    ]) {
      dot(x, y, r, const Color(0xff3a9e74));
    }
    for (final (x, y, k, color) in [
      (13.0, 137.0, .66, cream),
      (36.0, 190.0, .9, peach),
      (182.0, 167.0, .46, cream),
      (222.0, 151.0, .7, gold),
      (331.0, 122.0, .9, peach),
      (276.0, 132.0, 1.15, cream),
      (310.0, 185.0, .6, gold),
    ]) {
      at(x, y, 0, () {
        c.scale(k);
        line(0, 6, 0, 55, const Color(0xff267d5e), 5);
        at(11, 34, -.6, () => oval(0, 0, 15, 7, const Color(0xff267d5e)));
        for (int i = 0; i < 6; i++) {
          at(0, 0, i * math.pi / 3, () => oval(0, -11, 8, 12, color));
        }
        dot(0, 0, 10, const Color(0xffef962e));
        dot(-1, -2, 8, gold);
      });
    }
    for (final (x, y) in [
      (151.0, 21.0),
      (197.0, 125.0),
      (322.0, 67.0),
      (126.0, 185.0),
      (227.0, 175.0),
    ]) {
      star(x, y, 4, cream);
    }
  }

  void butterfly(StoryAction? action, double t) {
    const near = Offset(225, 77);
    final start = action == null ? const Offset(298, 96) : near;
    final end = switch (action) {
      StoryAction.close => const Offset(177, 98),
      StoryAction.space => const Offset(278, 97),
      _ => near,
    };
    final p =
        Offset.lerp(start, end, t)! - Offset(0, 23 * math.sin(t * math.pi));
    at(p.dx, p.dy, -.2, () {
      if (action == StoryAction.space) c.scale(1 - .38 * t);
      for (final side in [-1.0, 1.0]) {
        at(0, 0, 0, () {
          c.scale(side * (1 - .52 * math.sin(t * 5 * math.pi).abs()), 1);
          at(15, 8, .58, () {
            oval(0, 0, 15, 12, ink);
            oval(0, 0, 12, 9, violet);
            dot(3, 0, 4, cream);
          });
          at(19, -12, -.72, () {
            oval(0, 0, 24, 15, ink);
            oval(0, 0, 21, 12, const Color(0xffff88b6));
            oval(0, -1, 14, 7, peach);
            dot(10, 0, 5, cream);
            dot(-3, -2, 4, gold);
          });
          line(0, -9, 8, -22, ink, 2);
          dot(8, -22, 2, ink);
        });
      }
      oval(0, 3, 4, 14, ink);
      dot(0, -9, 5, ink);
    });
  }
}
