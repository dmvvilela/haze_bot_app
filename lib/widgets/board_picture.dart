import 'dart:math' as math;

import 'package:flutter/rendering.dart';

import '../models/board_word.dart';
import 'haze_cosmetics.dart';

extension BoardPalette on BoardWord {
  Color get tint => switch (this) {
    BoardWord.happy ||
    BoardWord.pause ||
    BoardWord.draw ||
    BoardWord.help => const Color(0xffffcb61),
    BoardWord.sad ||
    BoardWord.water ||
    BoardWord.read => const Color(0xff77c6ff),
    BoardWord.angry ||
    BoardWord.food ||
    BoardWord.no => const Color(0xffff8778),
    BoardWord.scared ||
    BoardWord.quiet ||
    BoardWord.music => const Color(0xffb89aff),
    BoardWord.sleepy ||
    BoardWord.bathroom ||
    BoardWord.play => const Color(0xff67dfdc),
    BoardWord.excited ||
    BoardWord.hug ||
    BoardWord.together => const Color(0xffff99bd),
    BoardWord.outside || BoardWord.yes => const Color(0xff80dfad),
    BoardWord.stop => const Color(0xffff687a),
  };
}

/// Fixed silhouettes work with large type, reduced motion and offline installs.
class BoardPicture extends CustomPainter {
  const BoardPicture(this.word, {this.light = false});
  final BoardWord word;
  final bool light;

  @override
  void paint(Canvas canvas, Size size) {
    final side = math.min(size.width, size.height);
    canvas.save();
    canvas.translate((size.width - side) / 2, (size.height - side) / 2);
    canvas.scale(side / 80);
    _Drawing(canvas, light).paint(word);
    canvas.restore();
  }

  @override
  bool shouldRepaint(BoardPicture oldDelegate) =>
      oldDelegate.word != word || oldDelegate.light != light;
}

class _Drawing {
  _Drawing(this.canvas, this.light);
  final Canvas canvas;
  final bool light;
  static const rim = Color(0xff6380a0);
  static const ink = Color(0xff22263b);
  static const white = Color(0xfffffcf2);
  static const pink = Color(0xffff6688);
  static const gold = Color(0xffffca58);
  static const green = Color(0xff3ac18b);
  static const blue = Color(0xff419fed);

  void fill(Path path, Color color) {
    if (light && color == white) stroke(path..close(), rim, 4);
    canvas.drawPath(path, Paint()..color = color);
  }

  void stroke(Path path, Color color, double width) => canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width
      ..color = color,
  );

  void dot(double x, double y, double r, Color color) {
    if (light && color == white && r > 5) {
      canvas.drawCircle(Offset(x, y), r + 2, Paint()..color = rim);
    }
    canvas.drawCircle(Offset(x, y), r, Paint()..color = color);
  }

  void box(double x, double y, double w, double h, double r, Color color) {
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTWH(x, y, w, h),
      Radius.circular(r),
    );
    if (light && color == white && h > 8) {
      canvas.drawRRect(rect.inflate(2), Paint()..color = rim);
    }
    canvas.drawRRect(rect, Paint()..color = color);
  }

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

  void curve(
    double x,
    double y,
    double a,
    double b,
    double u,
    double v, [
    Color color = ink,
    double width = 4,
  ]) => stroke(
    Path()
      ..moveTo(x, y)
      ..quadraticBezierTo(a, b, u, v),
    color,
    width,
  );

  void paint(BoardWord word) {
    final tint = word.tint;
    switch (word) {
      case BoardWord.happy ||
          BoardWord.sad ||
          BoardWord.angry ||
          BoardWord.scared ||
          BoardWord.sleepy ||
          BoardWord.excited:
        _feeling(word);
      case BoardWord.water:
        fill(
          Path()
            ..moveTo(12, 10)
            ..lineTo(68, 10)
            ..lineTo(60, 70)
            ..quadraticBezierTo(40, 75, 20, 70)
            ..close(),
          white,
        );
        fill(
          Path()
            ..moveTo(20, 31)
            ..cubicTo(34, 20, 43, 42, 60, 30)
            ..lineTo(55, 65)
            ..lineTo(25, 65)
            ..close(),
          blue,
        );
        line(17, 15, 63, 15, tint, 4);
        dot(46, 46, 4, white);
        dot(38, 56, 2, white);
        line(28, 34, 31, 53, white.withValues(alpha: .65), 4);
      case BoardWord.food:
        curve(40, 28, 42, 15, 34, 10, const Color(0xffad7349), 6);
        fill(
          Path()
            ..moveTo(41, 20)
            ..quadraticBezierTo(43, 4, 64, 6)
            ..quadraticBezierTo(60, 21, 41, 20),
          green,
        );
        fill(
          Path()
            ..moveTo(40, 26)
            ..cubicTo(3, 5, 2, 57, 27, 70)
            ..cubicTo(34, 73, 36, 67, 41, 68)
            ..cubicTo(58, 77, 70, 56, 70, 39)
            ..quadraticBezierTo(68, 14, 40, 26),
          const Color(0xfff45466),
        );
        curve(21, 44, 20, 34, 29, 33, white, 5);
      case BoardWord.bathroom:
        box(10, 8, 21, 34, 6, white);
        box(15, 14, 10, 4, 2, blue);
        box(18, 49, 33, 22, 5, white);
        fill(
          Path()
            ..moveTo(12, 40)
            ..lineTo(69, 40)
            ..quadraticBezierTo(67, 62, 37, 62)
            ..quadraticBezierTo(12, 62, 12, 40),
          white,
        );
        box(10, 34, 62, 8, 4, tint);
        curve(55, 48, 53, 52, 47, 53, blue, 3);
      case BoardWord.pause:
        dot(40, 42, 32, const Color(0xffdf8640));
        dot(40, 38, 32, tint);
        for (final x in [25.0, 44.0]) {
          box(x, 21, 11, 34, 4, ink);
        }
      case BoardWord.quiet:
        fill(
          Path()
            ..moveTo(9, 29)
            ..lineTo(22, 29)
            ..lineTo(41, 13)
            ..lineTo(41, 67)
            ..lineTo(22, 51)
            ..lineTo(9, 51)
            ..close(),
          tint,
        );
        box(6, 28, 15, 24, 4, white);
        line(53, 32, 69, 48, pink, 6);
        line(69, 32, 53, 48, pink, 6);
      case BoardWord.hug:
        fill(
          Path()
            ..moveTo(40, 68)
            ..cubicTo(-25, 30, 25, -4, 40, 22)
            ..cubicTo(55, -4, 105, 30, 40, 68),
          pink,
        );
        curve(20, 29, 21, 22, 28, 22, white, 4);
        for (final sign in [-1, 1]) {
          curve(
            40 + sign * 32.0,
            45,
            40 + sign * 30.0,
            61,
            40 + sign * 11.0,
            61,
            tint,
            10,
          );
          dot(40 + sign * 11.0, 60, 7, white);
        }
      case BoardWord.play:
        dot(40, 40, 32, white);
        fill(
          Path()
            ..moveTo(26, 26)
            ..quadraticBezierTo(52, 3, 72, 40)
            ..quadraticBezierTo(54, 27, 26, 26),
          pink,
        );
        fill(
          Path()
            ..moveTo(26, 26)
            ..quadraticBezierTo(10, 32, 12, 54)
            ..quadraticBezierTo(20, 67, 32, 70)
            ..quadraticBezierTo(17, 46, 26, 26),
          tint,
        );
        fill(
          Path()
            ..moveTo(26, 26)
            ..quadraticBezierTo(66, 40, 58, 66)
            ..quadraticBezierTo(51, 71, 43, 72)
            ..quadraticBezierTo(55, 46, 26, 26),
          gold,
        );
        dot(26, 26, 8, blue);
      case BoardWord.draw:
        curve(13, 68, 36, 55, 62, 67, pink, 5);
        canvas.save();
        canvas.translate(39, 34);
        canvas.rotate(.74);
        box(-11, -34, 22, 57, 6, tint);
        box(-11, -34, 22, 13, 5, pink);
        box(-11, -24, 22, 6, 2, white);
        line(-5, -12, -5, 15, white, 3);
        fill(
          Path()
            ..moveTo(-11, 20)
            ..lineTo(0, 39)
            ..lineTo(11, 20),
          const Color(0xfff4c19b),
        );
        fill(
          Path()
            ..moveTo(-5, 31)
            ..lineTo(0, 39)
            ..lineTo(5, 31),
          ink,
        );
        canvas.restore();
      case BoardWord.music:
        for (final (x, y) in [(20.0, 61.0), (54.0, 51.0)]) {
          dot(x, y, 11, tint);
          line(x + 8, y, x + 8, y - 39, tint, 6);
        }
        line(31, 22, 59, 13, tint, 12);
        fill(HazeCosmetics.star(const Offset(16, 13), 8), gold);
      case BoardWord.read:
        box(5, 21, 70, 47, 6, blue);
        fill(
          Path()
            ..moveTo(10, 14)
            ..quadraticBezierTo(29, 10, 40, 20)
            ..quadraticBezierTo(51, 10, 70, 14)
            ..lineTo(70, 58)
            ..quadraticBezierTo(51, 54, 40, 64)
            ..quadraticBezierTo(29, 54, 10, 58),
          white,
        );
        line(40, 21, 40, 62, tint, 3);
        for (final y in [28.0, 38.0, 48.0]) {
          line(17, y, 32, y + 1, blue, 3);
        }
        fill(HazeCosmetics.star(const Offset(55, 35), 11), gold);
      case BoardWord.outside:
        dot(55, 21, 13, gold);
        box(21, 41, 7, 25, 3, const Color(0xffad7349));
        dot(25, 29, 14, tint);
        dot(16, 39, 11, green);
        dot(34, 39, 12, green);
        fill(
          Path()
            ..moveTo(5, 66)
            ..quadraticBezierTo(17, 46, 48, 62)
            ..quadraticBezierTo(61, 52, 75, 65)
            ..quadraticBezierTo(43, 78, 5, 66),
          tint,
        );
      case BoardWord.together:
        for (final (x, color) in [(24.0, tint), (55.0, BoardWord.play.tint)]) {
          box(x - 17, 43, 34, 24, 12, color);
          dot(x, 28, 15, color);
          dot(x - 5, 26, 2, ink);
          dot(x + 5, 26, 2, ink);
          curve(x - 3, 33, x, 36, x + 3, 33, ink, 2);
        }
      case BoardWord.yes:
        dot(40, 40, 36, tint);
        stroke(
          Path()
            ..moveTo(22, 40)
            ..lineTo(35, 53)
            ..lineTo(59, 27),
          ink,
          8,
        );
      case BoardWord.no:
        dot(40, 40, 36, tint);
        line(26, 26, 54, 54, ink, 8);
        line(26, 54, 54, 26, ink, 8);
      case BoardWord.help:
        box(17, 28, 49, 47, 21, tint);
        for (final (x, y) in [
          (22.0, 20.0),
          (35.0, 10.0),
          (48.0, 15.0),
          (61.0, 24.0),
        ]) {
          line(x, y, x, 45, tint, 11);
        }
        line(26, 59, 9, 41, tint, 13);
        line(41, 40, 41, 60, ink, 6);
        line(31, 50, 51, 50, ink, 6);
      case BoardWord.stop:
        final shape = Path();
        for (var i = 0; i < 8; i++) {
          final a = math.pi * (i + .5) / 4;
          final x = 40 + math.cos(a) * 37;
          final y = 40 + math.sin(a) * 37;
          if (i == 0) {
            shape.moveTo(x, y);
          } else {
            shape.lineTo(x, y);
          }
        }
        fill(shape..close(), tint);
        box(25, 25, 30, 30, 6, ink);
    }
  }

  void _feeling(BoardWord word) {
    final tint = word.tint;
    line(40, 19, 40, 8, tint, 4);
    dot(40, 7, 5, tint);
    box(2, 34, 76, 16, 7, tint);
    box(7, 15, 66, 55, 20, Color.lerp(tint, ink, .22)!);
    box(7, 14, 66, 52, 20, tint);
    box(13, 21, 54, 39, 14, ink);
    final eyes = Color.lerp(tint, white, .45)!;
    for (final sign in [-1.0, 1.0]) {
      final x = 40 + sign * 12;
      switch (word) {
        case BoardWord.happy:
          curve(x - 6, 38, x, 28, x + 6, 38, eyes, 4);
        case BoardWord.excited:
          fill(HazeCosmetics.star(Offset(x, 36), 8), gold);
        case BoardWord.sleepy:
          curve(x - 6, 35, x, 42, x + 6, 35, eyes, 3.5);
        case BoardWord.angry:
          line(x - sign * 4, 38, x + sign * 6, 31, eyes, 4.5);
        case BoardWord.scared || BoardWord.sad:
          dot(x, 38, word == BoardWord.scared ? 5 : 3.6, eyes);
          line(x - sign * 4, 27, x + sign * 5, 31, eyes, 2.5);
        default:
          break;
      }
    }
    switch (word) {
      case BoardWord.happy || BoardWord.excited:
        fill(
          Path()
            ..moveTo(31, 45)
            ..lineTo(49, 45)
            ..quadraticBezierTo(40, 65, 31, 45),
          pink,
        );
        for (final x in [22.0, 58.0]) {
          line(x - 2, 45, x + 2, 45, pink, 3);
        }
      case BoardWord.angry || BoardWord.sad:
        curve(33, 52, 40, 44, 47, 52, eyes, 3.5);
        if (word == BoardWord.sad) {
          fill(
            Path()
              ..moveTo(23, 43)
              ..cubicTo(9, 62, 37, 62, 23, 43),
            blue,
          );
        }
      case BoardWord.sleepy:
        dot(40, 49, 3.5, eyes);
        stroke(
          Path()
            ..moveTo(58, 4)
            ..lineTo(70, 4)
            ..lineTo(58, 15)
            ..lineTo(70, 15),
          eyes,
          3,
        );
      case BoardWord.scared:
        dot(40, 50, 5, eyes);
        dot(40, 50, 2, ink);
      default:
        break;
    }
  }
}
