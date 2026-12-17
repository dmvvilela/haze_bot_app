import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import 'episode.dart';

const _ink = Color(0xff10233e);
const _milk = Color(0xfffffbed);
const _mint = Color(0xff54f1c7);
const _gold = Color(0xffffcf44);
const _white = Color(0xffffffff);

/// Draw transparent plates once per language, on a 720 × 1280 design grid.
/// Size the lettering against the longest line, including Portuguese accents.
Future<ui.Image> paintTitle(Json title, String lang, int width) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(width / 720);
  final style = title['style'] ?? 'say';
  final brand = style == 'brand';
  final words = brand ? 'Haze Bot' : title[lang] as String;
  final size = switch (style) {
    'brand' => 96.0,
    'say' => 92.0,
    'shout' => 117.0,
    'bubble' => 70.0,
    'rewind' => 56.0,
    'stamp' => 71.0,
    _ => throw FormatException('Unknown title style: $style'),
  };
  final y = (title['y'] as num? ?? .18) * 1280.0;
  final maxWidth = style == 'stamp' || style == 'rewind' ? 425.0 : 506.0;
  final text = TextPainter(
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
  );
  void measure(Paint foreground) {
    text.text = TextSpan(
      text: words,
      style: TextStyle(
        fontFamily: 'Episode',
        fontSize: size,
        height: 1.06,
        foreground: foreground,
      ),
    );
    text.layout();
  }

  Paint fill(Color color) => Paint()..color = color;
  Paint line(Color color, double width) => fill(color)
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round
    ..strokeWidth = width;
  measure(fill(_ink));
  final scale = (maxWidth / text.width).clamp(0.0, 1.0);
  final w = text.width * scale, h = text.height * scale;
  if (h > 225 || scale < .64 || y < h / 2 + 42 || y + h / 2 + 50 > 1280) {
    throw FormatException('Split or reposition the title "$words"');
  }
  canvas.translate(350, y);
  void letters(Color color, {double x = 0, bool outline = false}) {
    canvas.save();
    canvas.translate(x, 0);
    canvas.scale(scale);
    final offset = Offset(-text.width / 2, -text.height / 2);
    if (outline) {
      measure(line(_ink, 15));
      text.paint(canvas, offset + const Offset(0, 4));
      text.paint(canvas, offset);
    }
    measure(fill(color));
    text.paint(canvas, offset);
    canvas.restore();
  }

  void plate(double width, double height, double radius, Color color) {
    final shape = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Radius.circular(radius),
    );
    canvas.drawRRect(shape.shift(const Offset(0, 6)), fill(_ink));
    canvas.drawRRect(shape, fill(color));
    canvas.drawRRect(shape, line(_ink, 7));
  }

  switch (style) {
    case 'brand':
      canvas.drawLine(
        const Offset(0, -38),
        const Offset(0, -78),
        line(_ink, 10),
      );
      canvas.drawCircle(const Offset(0, -78), 18, fill(_gold));
      canvas.drawCircle(const Offset(0, -78), 18, line(_ink, 7));
      canvas.drawCircle(const Offset(-5, -84), 4, fill(_white));
      letters(_mint, outline: true);
    case 'shout':
      canvas.rotate(-.10);
      letters(_gold, outline: true);
      for (final side in [-1.0, 1.0]) {
        for (final dy in [-1.0, 1.0]) {
          canvas.drawLine(
            Offset((w / 2 + 24) * side, 14 * dy),
            Offset((w / 2 + 48) * side, 26 * dy),
            line(_ink, 14),
          );
          canvas.drawLine(
            Offset((w / 2 + 24) * side, 14 * dy),
            Offset((w / 2 + 48) * side, 26 * dy),
            line(_milk, 7),
          );
        }
      }
    case 'bubble':
      plate(w + 80, h + 54, 52, _white);
      final base = h / 2 + 18;
      final tail = (title['tail'] as num? ?? 0).clamp(-1, 1) * w * .35;
      final speech = Path()
        ..moveTo(tail - 32, base)
        ..quadraticBezierTo(tail - 19, base + 45, tail + 24, base + 57)
        ..quadraticBezierTo(tail + 12, base + 31, tail + 22, base);
      canvas.drawPath(speech, line(_ink, 8));
      canvas.drawPath(speech, fill(_white));
      letters(_ink);
    case 'rewind':
      plate(w + 138, h + 42, 39, _ink);
      for (final x in [-w / 2 - 44, -w / 2 - 21]) {
        canvas.drawPath(
          Path()
            ..moveTo(x - 10, 0)
            ..lineTo(x + 10, -16)
            ..lineTo(x + 10, 16)
            ..close(),
          fill(_gold),
        );
      }
      letters(_milk, x: 29);
    case 'stamp':
      canvas.rotate(-.085);
      plate(w + 144, h + 56, 22, _milk);
      final check = Offset(-w / 2 - 12, 0);
      canvas.drawCircle(check, 34, fill(_mint));
      canvas.drawCircle(check, 34, line(_ink, 5));
      canvas.drawPath(
        Path()
          ..moveTo(check.dx - 16, 0)
          ..lineTo(check.dx - 4, 12)
          ..lineTo(check.dx + 17, -13),
        line(_ink, 8),
      );
      letters(_ink, x: 39);
    default:
      letters(_white, outline: true);
  }
  text.dispose();
  final picture = recorder.endRecording();
  try {
    return await picture.toImage(width, width * 16 ~/ 9);
  } finally {
    picture.dispose();
  }
}
