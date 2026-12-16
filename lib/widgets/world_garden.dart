import 'dart:math' as math;
import 'package:flutter/widgets.dart';

import '../models/haze_world.dart';
import 'haze_body.dart';

/// Static scenery is a separate repaint boundary. A wag or a rolling ball
/// doesn't have to redraw every shingle, flower and window in the garden.
class WorldGarden extends CustomPainter {
  const WorldGarden(this.layout, this.night);

  final WorldLayout layout;
  final bool night;

  @override
  void paint(Canvas canvas, Size size) {
    final garden = _Garden(canvas, layout, night);
    garden.sky();
    garden.meadow();
    garden.tree();
    garden.house();
    garden.pond();
  }

  @override
  bool shouldRepaint(WorldGarden oldDelegate) =>
      oldDelegate.layout.size != layout.size || oldDelegate.night != night;
}

class _Garden extends HazeBody {
  _Garden(super.c, this.l, this.night);

  final WorldLayout l;
  final bool night;
  double get w => l.w;
  double get h => l.h;
  double get y => l.hill;
  Color tone(int day, int dusk) => Color(night ? dusk : day);

  void sky() {
    box(
      0,
      0,
      w,
      y + 65,
      0,
      tone(0xff60c7f6, 0xff22245e),
      tone(0xfffff7c1, 0xffc185ba),
    );
    final rand = math.Random(15);
    if (night) {
      for (int i = 0; i < 65; i++) {
        final x = rand.nextDouble() * w;
        final top = rand.nextDouble() * y;
        if (i % 6 == 0) {
          star(x, top, 2 + rand.nextDouble() * 3, cream);
        } else {
          dot(x, top, .55 + rand.nextDouble(), white);
        }
      }
    }
    final s = l.sun;
    final r = math.min(y * .15, 43.0);
    for (final (k, color) in [
      (2.0, 0x16fffcbb),
      (1.55, 0x28fffcbb),
      (1.21, 0x50fffcbb),
    ]) {
      dot(s.dx, s.dy, r * k, Color(color));
    }
    dot(s.dx, s.dy, r + 2, cream);
    dot(s.dx, s.dy, r, tone(0xffffd255, 0xfffff6bd));
    if (night) {
      for (final p in [
        const Offset(-.44, -.38),
        const Offset(-.58, .24),
        const Offset(.43, .48),
      ]) {
        dot(
          s.dx + p.dx * r,
          s.dy + p.dy * r,
          r * .145,
          const Color(0x34ca8665),
        );
      }
    }
    for (final (x, top, scale) in [
      (.32, .26, .86),
      (.78, .44, 1.08),
      (.04, .49, .9),
      (.67, .13, .52),
      (.45, .65, .5),
    ]) {
      at(x * w, top * y, 0, () {
        c.scale(scale);
        final color = tone(0xdffffdef, 0x86595298);
        final p = Path()
          ..moveTo(-64, 8)
          ..quadraticBezierTo(-62, -11, -35, -8)
          ..cubicTo(-26, -38, 12, -38, 19, -13)
          ..quadraticBezierTo(36, -24, 44, -5)
          ..quadraticBezierTo(63, -7, 66, 8)
          ..close();
        c.drawPath(p, solid(color));
        line(-30, 15, 18, 15, color, 3);
      });
    }
    // Overlapping banks of soft foothills.
    for (final (depth, color) in [
      (0.0, tone(0xff85d6d0, 0xff6861a3)),
      (23.0, tone(0xff58bcb1, 0xff474d8c)),
    ]) {
      for (var i = -1; i < w / 126 + 1; i++) {
        final x = 126 * i + depth * 2;
        oval(x, y + 56, 135, 105 + rand.nextDouble() * y * .13 - depth, color);
      }
    }
    for (var i = 0; i < w; i += 11) {
      final top = y - 13 - rand.nextDouble() * 25;
      final tree = tone(0xff399b89, 0xff35487c);
      box(i - 5, top, 20, y + 24 - top, 10, tree);
      dot(i + 7, top + 7, 9, tree);
    }
  }

  void meadow() {
    box(
      0,
      y,
      w,
      h - y,
      0,
      tone(0xffbadf73, 0xff569797),
      tone(0xff64c991, 0xff203b64),
    );
    final grass = tone(0xff8bd470, 0xff386a7c);
    final p = Path()
      ..moveTo(0, y)
      ..quadraticBezierTo(w * .44, y + 88, w, y + 6)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    c.drawPath(p, solid(grass.withValues(alpha: .5)));
    final path = Path()
      ..moveTo(.78 * w - 12, y + 29)
      ..cubicTo(.76 * w, y + 68, .57 * w, y + 31, .49 * w, l.lawn - 20)
      ..quadraticBezierTo(.55 * w, l.lawn, .32 * w, h)
      ..lineTo(.04 * w, h)
      ..quadraticBezierTo(.49 * w, l.lawn, .33 * w, l.lawn - 23)
      ..cubicTo(.30 * w, y + 45, .70 * w, y + 66, .72 * w, y + 29)
      ..close();
    c.drawPath(path, solid(tone(0xfff4da95, 0xff637995)));
    oval(l.feet.dx, l.lawn, 118, 30, tone(0xfff4da95, 0xff637995));
    final rand = math.Random(37);
    for (var i = 0; i < w * (h - y) / 1700; i++) {
      final x = rand.nextDouble() * w;
      final top = y + rand.nextDouble() * (h - y);
      oval(
        x,
        top,
        2 + rand.nextDouble() * 7,
        1.7,
        i.isOdd ? const Color(0x29fffad7) : const Color(0x16327363),
      );
      if (i % 4 == 0) {
        for (final side in [-1, 1]) {
          line(
            x,
            top,
            x + side * 3,
            top - 4 - rand.nextDouble() * 3,
            tone(0x8055944b, 0x79213864),
            2.5,
          );
        }
      }
    }
    // White pickets between the big tree and the cottage.
    final wood = tone(0xfffff4cf, 0xff9095ba);
    for (final v in [y + 3, y + 16]) {
      line(.16 * w, v, .68 * w, v, wood, 6);
    }
    for (double x = .16 * w; x < .68 * w; x += 21) {
      box(x, y - 8, 10, 34, 5, wood, tone(0xffffcf9f, 0xff767ca3));
      dot(x + 5, y + 3, 1.2, const Color(0x55645471));
    }
    for (double x = 0; x < w; x += 13) {
      if (x > .28 * w && x < .93 * w) continue;
      dot(x, y + 30, 15 + rand.nextDouble() * 14, tone(0xff539f55, 0xff30456f));
      dot(x, y + 25, 13 + rand.nextDouble() * 9, tone(0xff80c457, 0xff386080));
      dot(x, y + 17 + rand.nextDouble() * 16, 3, x % 2 == 0 ? gold : peach);
    }
    for (final (x, top, k) in [
      (.03, .15, .56),
      (.89, .25, .6),
      (.95, .14, .9),
      (.09, .4, .8),
      (.18, .15, .45),
      (.03, .78, 1.0),
      (.14, .83, .8),
      (.44, .87, .46),
      (.52, .29, .48),
      (.975, .48, .54),
    ]) {
      tuft(x * w, l.lawn + top * (h - l.lawn), k);
    }
    // A round charging pad, three mint cells and a little raised rim.
    at(l.feet.dx, l.lawn + 1, 0, () {
      oval(1, 9, 85, 16, shade);
      oval(0, 4, 80, 16, const Color(0xff536486));
      oval(0, 0, 80, 16, const Color(0xffc1e6e4));
      oval(0, 0, 74, 13, const Color(0xff6486a1));
      box(-21, 11, 42, 9, 4, ink);
      for (var x = -15.0; x <= 15; x += 11) {
        box(x, 13, 8, 4, 1.6, const Color(0xff83ffda));
      }
    });
  }

  void tuft(double x, double top, double scale) {
    at(x, top, 0, () {
      c.scale(scale);
      for (final i in [-1, 1, 0]) {
        at(i * 7.0, 0, i * .72, () {
          oval(0, -10, 7, 17, tone(0xff269472, 0xff1d4664));
          oval(1, -14, 5, 12, tone(0xff66bb66, 0xff357587));
        });
      }
      for (final (dx, dy, v) in [
        (-12.0, -15.0, cream),
        (8.0, -26.0, peach),
        (15.0, -9.0, gold),
      ]) {
        for (int j = 0; j < 5; j++) {
          final a = j * math.pi * .4;
          dot(dx + 4 * math.cos(a), dy + 4 * math.sin(a), 3.4, v);
        }
        dot(dx, dy, 2.8, v == gold ? peach : gold);
      }
    });
  }

  void tree() {
    final trunk = tone(0xff98604a, 0xff513860);
    final bark = tone(0xffc77c52, 0xff70507b);
    final base = y + 25;
    final branch = l.swing.dy - math.min(110, y * .38);
    oval(.083 * w, base, .127 * w, 12, shade);
    final body = Path()
      ..moveTo(-14, base + 4)
      ..quadraticBezierTo(w * .052, base - 12, w * .03, branch - 80)
      ..lineTo(w * .104, branch - 80)
      ..quadraticBezierTo(w * .069, base - 26, w * .14, base)
      ..close();
    c.drawPath(body, solid(trunk));
    stroke(
      Path()
        ..moveTo(.045 * w, base - 11)
        ..quadraticBezierTo(.078 * w, branch + 25, .051 * w, branch - 62),
      bark,
      12,
    );
    stroke(
      Path()
        ..moveTo(.067 * w, branch + 38)
        ..quadraticBezierTo(.096 * w, branch, .237 * w, branch - 14),
      trunk,
      19,
    );
    final p = l.swing;
    for (final side in [-20, 20]) {
      final x = p.dx + side;
      line(x, branch - 15, x, p.dy, trunk, 4.7);
      line(x, branch - 15, x, p.dy, cream, 2.5);
      box(x - 4, p.dy - 10, 8, 10, 4, gold);
    }
    box(p.dx - 30, p.dy, 60, 10, 4, trunk);
    box(p.dx - 30, p.dy - 2, 60, 8, 4, peach);
    final rand = math.Random(8);
    at(0, branch - 16, 0, () {
      c.scale((w / 500).clamp(1, 1.65), (h / 525).clamp(1, 2.1));
      for (final (x, top, r) in [
        (5.0, -60.0, 81.0),
        (73.0, -45.0, 52.0),
        (112.0, -24.0, 44.0),
        (43.0, -15.0, 51.0),
        (2.0, -3.0, 47.0),
        (87.0, -8.0, 33.0),
      ]) {
        dot(x, top, r, tone(0xff217e60, 0xff143862));
        dot(x + 3, top - 9, r * .96, tone(0xff38a569, 0xff205979));
        dot(x + 8, top - 19, r * .82, tone(0xff64c460, 0xff30738a));
        for (var j = 0; j < 8; j++) {
          final dx = x + rand.nextDouble() * r - r * .35;
          final dy = top + rand.nextDouble() * r - r * .9;
          oval(dx, dy, 5, 2.7, tone(0xffa7df63, 0xff58a89d));
        }
      }
      for (final (x, top) in [
        (28.0, 21.0),
        (82.0, -12.0),
        (127.0, -24.0),
        (59.0, -42.0),
      ]) {
        dot(x, top, 7, const Color(0xffc94f55));
        dot(x, top - 2, 6.5, peach);
        dot(x - 2, top - 4, 2, cream);
        oval(x + 3, top - 10, 5, 2.4, teal);
      }
    });
    tuft(.04 * w, base + 3, .95);
    // A sagging string of garden lights.
    final n = (w / 53).round();
    final path = Path();
    for (int i = 0; i <= n; i++) {
      final t = i / n;
      final x = w * (.22 + .57 * t);
      final top = branch - 33 + 48 * math.sin(math.pi * t);
      if (i == 0) {
        path.moveTo(x, top);
      } else {
        path.lineTo(x, top);
      }
      line(x, top, x, top + 6, trunk, 1.8);
      if (night) dot(x, top + 9, 10, const Color(0x33fff59d));
      if (i % 3 == 1) {
        star(x, top + 11, 7, gold);
      } else {
        dot(
          x,
          top + 9,
          4,
          night
              ? cream
              : i.isOdd
              ? peach
              : gold,
        );
      }
    }
    stroke(path, trunk, 1.8);
  }

  void house() {
    final timber = tone(0xff98513e, 0xff533e69);
    final light = tone(0xffaeeced, 0xffffd06a);
    final wall = tone(0xffffefbe, 0xffc68e96);
    final tile = tone(0xffff8359, 0xffad5576);
    final trim = tone(0xffffc078, 0xffe79670);
    at(.782 * w, y + 30, 0, () {
      c.scale(math.min(w / 543, 1.21));
      oval(0, 0, 114, 13, shade);
      box(24, -138, 28, 53, 6, timber);
      box(18, -142, 40, 11, 4, trim);
      box(-82, -86, 164, 86, 13, timber);
      box(-82, -92, 164, 86, 12, wall, trim);
      box(-83, -78, 166, 66, 10, wall);
      // Scalloped tile roof with a round attic light.
      for (final (dy, col) in [(7.0, timber), (0.0, tile)]) {
        final roof = Path()
          ..moveTo(-99, -79 + dy)
          ..quadraticBezierTo(-70, -149 + dy, 0, -149 + dy)
          ..quadraticBezierTo(70, -149 + dy, 99, -79 + dy)
          ..close();
        c.drawPath(roof, solid(col));
      }
      for (final row in [0, 1, 2]) {
        for (int i = row - 4; i <= 4 - row; i++) {
          final top = -79.0 - row * 21;
          final x = i * 21.5;
          stroke(
            Path()
              ..moveTo(x - 10, top)
              ..quadraticBezierTo(x, top + 11, x + 10, top),
            timber,
            4,
          );
          stroke(
            Path()
              ..moveTo(x - 10, top - 2)
              ..quadraticBezierTo(x, top + 9, x + 10, top - 2),
            tile,
            5,
          );
        }
      }
      dot(0, -110, 23, timber);
      dot(0, -112, 21, trim);
      dot(0, -112, 16, light);
      line(-16, -112, 16, -112, wall, 3);
      line(0, -96, 0, -128, wall, 3);
      box(-28, -66, 56, 65, 26, timber);
      box(-28, -38, 56, 36, 2, timber);
      box(-23, -61, 46, 57, 22, const Color(0xff268583));
      box(-23, -33, 46, 30, 1, const Color(0xff268583));
      dot(0, -40, 13, ink);
      dot(0, -40, 10, light);
      star(0, -40, 7, cream);
      dot(14, -20, 4, gold);
      box(-31, -6, 62, 8, 4, timber);
      box(-34, -8, 68, 7, 3, trim);
      for (final x in [-54.0, 54.0]) {
        box(x - 18, -59, 36, 43, 8, timber);
        box(x - 15, -56, 30, 36, 6, light);
        line(x, -56, x, -21, wall, 3);
        line(x - 13, -40, x + 13, -40, wall, 3);
        box(x - 22, -23, 44, 9, 4, tile);
        tuft(x, -18, .54);
        if (night) dot(x, -40, 33, const Color(0x1cffc96a));
      }
      // Pingo's tiny matching house.
      at(80, 16, 0, () {
        oval(0, 0, 42, 6, shade);
        box(-33, -41, 66, 40, 5, trim);
        box(-16, -32, 32, 29, 16, timber);
        box(-16, -18, 32, 17, 1, timber);
        final roof = Path()
          ..moveTo(-39, -33)
          ..lineTo(0, -64)
          ..lineTo(39, -33)
          ..close();
        c.drawPath(roof, solid(tile));
        stroke(
          Path()
            ..moveTo(-39, -33)
            ..lineTo(0, -64)
            ..lineTo(39, -33),
          timber,
          7,
        );
        oval(0, -41, 6, 4.2, cream);
        for (final i in [-1, 0, 1]) {
          dot(6 * i.toDouble(), i == 0 ? -51 : -48, 2.5, cream);
        }
      });
    });
    tuft(.645 * w, y + 40, .93);
  }

  void pond() {
    final p = l.duck;
    final depth = h - l.lawn;
    at(p.dx, p.dy, 0, () {
      final water = Path()
        ..moveTo(-w * .43, depth)
        ..cubicTo(
          -w * .47,
          -depth * .36,
          -w * .18,
          -depth * .07,
          -w * .11,
          -depth * .29,
        )
        ..quadraticBezierTo(w * .01, -depth * .58, w * .3, -depth * .26)
        ..lineTo(w * .3, depth)
        ..close();
      stroke(water, tone(0xff529f65, 0xff214764), 18);
      stroke(water, tone(0xfff1ca89, 0xff537995), 11);
      c.drawPath(
        water,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              tone(0xff58c8d2, 0xff426d9e),
              tone(0xffa9f2e3, 0xff244475),
            ],
          ).createShader(Rect.fromLTWH(-w * .5, -depth * .44, w, depth)),
      );
      c.save();
      c.clipPath(water);
      final r = math.Random(13);
      for (int i = 0; i < depth / 4; i++) {
        final x = r.nextDouble() * w * .7 - w * .45;
        final top = r.nextDouble() * depth - depth * .45;
        line(
          x,
          top,
          x + 5 + r.nextDouble() * 23,
          top,
          const Color(0x72deffff),
          1 + r.nextDouble() * 1.9,
        );
      }
      c.restore();
      for (final (x, top, k) in [
        (-.21, .19, .84),
        (.13, .16, .62),
        (-.29, .30, .56),
        (.06, -.235, .45),
      ]) {
        at(x * w, top * depth, 0, () {
          c.scale(k);
          oval(0, 2, 26, 9, const Color(0xff248074));
          oval(0, -1, 25, 8, const Color(0xff62c36e));
          if (k < .60) return;
          for (final side in [-1.0, 1.0, 0.0]) {
            at(0, -5, side * .97, () {
              oval(
                0,
                -8,
                6,
                11,
                side == 0 ? const Color(0xffffcad4) : const Color(0xfff486a9),
              );
            });
          }
          dot(0, -7, 4, gold);
        });
      }
    });
    for (final (x, top) in [
      (w * .96, h - 13),
      (w * .99, h - 24),
      (w * .37, h + 13),
    ]) {
      line(x, top, x - 6, top - 49, const Color(0xff268567), 3);
      box(x - 11, top - 62, 10, 24, 5, const Color(0xff97534e));
      tuft(x, top, 1.1);
    }
    tuft(l.flower.dx, l.flower.dy, 1.3);
  }
}
