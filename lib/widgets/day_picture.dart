import 'package:flutter/material.dart';

import '../i18n/strings.g.dart';
import '../models/day_plan.dart';
import 'day_scene.dart';

extension DayTaskText on DayTask {
  (String, String, String) get _copy {
    final s = t.day;
    return switch (this) {
      DayTask.teeth => (s.teeth, s.teethWin, s.teethHelp),
      DayTask.clothes => (s.clothes, s.clothesWin, s.clothesHelp),
      DayTask.breakfast => (s.breakfast, s.breakfastWin, s.breakfastHelp),
      DayTask.shoes => (s.shoes, s.shoesWin, s.shoesHelp),
      DayTask.bag => (s.bag, s.bagWin, s.bagHelp),
      DayTask.tidy => (s.tidy, s.tidyWin, s.tidyHelp),
    };
  }

  String demonstration(DemoBeat beat) {
    final s = t.day;
    final (attempt, ending) = switch (this) {
      DayTask.teeth => (s.teethTry, s.teethEnd),
      DayTask.clothes => (s.clothesTry, s.clothesEnd),
      DayTask.breakfast => (s.breakfastTry, s.breakfastEnd),
      DayTask.shoes => (s.shoesTry, s.shoesEnd),
      DayTask.bag => (s.bagTry, s.bagEnd),
      DayTask.tidy => (s.tidyTry, s.tidyEnd),
    };
    return switch (beat) {
      DemoBeat.ready => title,
      DemoBeat.trying => attempt,
      DemoBeat.finish => ending,
    };
  }

  String get title => _copy.$1;
  String get praise => _copy.$2;
  String get help => _copy.$3;
  Color get tint => switch (this) {
    DayTask.teeth => const Color(0xff5adacf),
    DayTask.clothes => const Color(0xffb99aff),
    DayTask.breakfast => const Color(0xffffcb61),
    DayTask.shoes => const Color(0xffff8778),
    DayTask.bag => const Color(0xff77c6ff),
    DayTask.tidy => const Color(0xff80dfad),
  };
}

/// Large, rounded silhouettes stay legible at the size of a "next" picture.
class DayPicture extends CustomPainter {
  const DayPicture(this.task);
  final DayTask task;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);
    const ink = Color(0xff253354);
    const milk = Color(0xfffffcf3);
    const yellow = Color(0xffffca55);
    const blue = Color(0xff448ce9);
    const rose = Color(0xffff677e);
    const leaf = Color(0xff29b98c);
    final color = task.tint;
    void pill(double x, double y, double w, double h, double r, Color c) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(r)),
        Paint()..color = c,
      );
    }

    void spot(double x, double y, double r, Color c) =>
        canvas.drawCircle(Offset(x, y), r, Paint()..color = c);
    void line(double x, double y, double u, double v, double w, Color c) =>
        canvas.drawLine(
          Offset(x, y),
          Offset(u, v),
          Paint()
            ..color = c
            ..strokeWidth = w
            ..strokeCap = StrokeCap.round,
        );
    void fill(Path p, Color c) => canvas.drawPath(p, Paint()..color = c);
    void smile(double x, double y) {
      spot(x - 8, y, 2.5, ink);
      spot(x + 8, y, 2.5, ink);
      fill(
        Path()
          ..moveTo(x - 4, y + 3)
          ..quadraticBezierTo(x, y + 10, x + 4, y + 3),
        ink,
      );
    }

    switch (task) {
      case DayTask.shoes:
        void shoe(Color c) {
          fill(
            Path()
              ..moveTo(9, 42)
              ..lineTo(10, 19)
              ..quadraticBezierTo(11, 13, 16, 17)
              ..quadraticBezierTo(29, 30, 38, 15)
              ..lineTo(44, 10)
              ..quadraticBezierTo(49, 7, 52, 13)
              ..lineTo(66, 26)
              ..quadraticBezierTo(89, 27, 90, 40)
              ..lineTo(89, 46)
              ..lineTo(9, 46),
            c,
          );
          pill(8, 39, 83, 10, 5, ink);
          pill(8, 38, 83, 8, 4, milk);
          line(18, 28, 27, 32, 4, yellow);
          line(44, 21, 49, 16, 4, milk);
          line(52, 27, 57, 22, 4, milk);
          line(60, 32, 65, 27, 4, milk);
        }
        canvas.save();
        canvas.translate(25, 1);
        canvas.scale(.77);
        shoe(rose);
        canvas.restore();
        canvas.translate(0, 40);
        shoe(color);
      case DayTask.bag:
        pill(37, 3, 26, 22, 10, yellow);
        pill(43, 9, 14, 12, 5, ink);
        pill(10, 41, 80, 41, 9, blue);
        pill(17, 13, 66, 80, 23, color);
        pill(24, 24, 52, 24, 12, blue);
        pill(40, 29, 20, 12, 4, milk);
        pill(24, 55, 52, 33, 10, blue);
        pill(26, 53, 48, 32, 10, yellow);
        line(32, 60, 68, 60, 3, ink);
        line(63, 60, 63, 66, 4, rose);
        smile(48, 70);
      case DayTask.clothes:
        fill(
          Path()
            ..moveTo(35, 11)
            ..lineTo(19, 16)
            ..lineTo(3, 39)
            ..lineTo(18, 52)
            ..lineTo(25, 44)
            ..lineTo(24, 88)
            ..quadraticBezierTo(50, 93, 76, 88)
            ..lineTo(75, 44)
            ..lineTo(82, 52)
            ..lineTo(97, 39)
            ..lineTo(81, 16)
            ..lineTo(65, 11)
            ..close(),
          color,
        );
        fill(
          Path()
            ..moveTo(35, 11)
            ..cubicTo(35, 34, 65, 34, 65, 11)
            ..close(),
          ink,
        );
        line(8, 36, 19, 45, 5, milk);
        line(81, 45, 92, 36, 5, milk);
        spot(50, 54, 16, yellow);
        smile(50, 53);
      case DayTask.teeth:
        pill(20, 21, 53, 60, 25, blue);
        fill(
          Path()
            ..moveTo(19, 43)
            ..cubicTo(8, 22, 28, 10, 42, 18)
            ..cubicTo(61, 9, 78, 22, 67, 44)
            ..cubicTo(62, 57, 64, 80, 54, 80)
            ..cubicTo(48, 80, 50, 59, 43, 59)
            ..cubicTo(36, 59, 38, 80, 31, 80)
            ..cubicTo(21, 80, 26, 57, 19, 43),
          milk,
        );
        smile(43, 36);
        canvas.translate(68, 52);
        canvas.rotate(.35);
        pill(-3, -24, 10, 66, 5, color);
        pill(-2, -25, 19, 23, 4, leaf);
        for (var i = 0; i < 4; i++) {
          pill(4, -24.0 + i * 6, 15, 4, 2, milk);
        }
        spot(7, -32, 6, color);
        spot(-2, -40, 4, blue);
      case DayTask.breakfast:
        spot(48, 51, 43, blue);
        spot(48, 51, 39, milk);
        spot(48, 51, 33, const Color(0xffcde7ff));
        canvas.save();
        canvas.translate(5, 28);
        canvas.rotate(-.26);
        pill(5, 14, 48, 49, 8, const Color(0xffb76b38));
        pill(1, 3, 56, 23, 12, const Color(0xffb76b38));
        pill(9, 15, 40, 43, 6, yellow);
        pill(5, 7, 48, 18, 11, yellow);
        smile(26, 32);
        canvas.restore();
        spot(64, 62, 22, milk);
        spot(64, 62, 13, const Color(0xffffa427));
        spot(60, 58, 4, yellow);
      case DayTask.tidy:
        spot(31, 33, 19, rose);
        spot(25, 25, 5, milk);
        pill(55, 10, 25, 39, 5, yellow);
        spot(67, 23, 6, blue);
        pill(14, 39, 72, 50, 12, leaf);
        pill(8, 34, 84, 15, 6, color);
        pill(36, 56, 28, 7, 4, ink);
        line(25, 61, 25, 77, 5, color);
        line(75, 61, 75, 77, 5, color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(DayPicture oldDelegate) => oldDelegate.task != task;
}
