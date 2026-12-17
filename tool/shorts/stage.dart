// Invoked by tool/render_episode.dart. Use Flutter's frame clock and the
// actual garden art, without a device, family data, or app chrome.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/haze_look.dart';
import 'package:haze_bot_app/models/haze_world.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/widgets/world_friends.dart';
import 'package:haze_bot_app/widgets/world_garden.dart';

import 'episode.dart';
import 'titles.dart';

/// In a reaction close-up the puppy can run past the camera. Teddy
/// follows him as usual, and Haze keeps looking in the direction he ran.
class _Take extends WorldLife {
  _Take(this.shot, {required super.onCue}) : super(garden);
  final Shot shot;

  @override
  double get dogX => shot.pingo ? super.dogX + shot.dogShift : -200;
}

// What the butterfly thinks it sees. The light shrinks under the wings
// before they touch the screen, leaving the regular garden face underneath.
class _NoseButton extends CustomPainter {
  _NoseButton(this.life);
  final WorldLife life;

  @override
  void paint(Canvas canvas, Size size) {
    final nose = life.face + Offset(0, life.dip + 7);
    final gap = (life.butterfly - nose).distance;
    // Light back up halfway through the return flight, just after the wink.
    final scale = life.puff == 0
        ? ((gap - 9) / 10).clamp(0.0, 1.0)
        : ((.56 - life.landing) * 10).clamp(0.0, 1.0);
    if (scale == 0) return;
    final phase = (life.age * 2) % 1;
    canvas.save();
    canvas.translate(nose.dx, nose.dy);
    canvas.scale(scale);
    canvas.drawCircle(
      Offset.zero,
      6 + 4 * phase,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..color = const Color(0xffffd558).withValues(alpha: 1 - phase),
    );
    final paint = Paint()..color = const Color(0xffe88625);
    canvas.drawCircle(const Offset(0, 1), 5.5, paint);
    paint.color = const Color(0xffffd558);
    canvas.drawCircle(Offset.zero, 5.5, paint);
    paint.color = const Color(0xfffffbed);
    canvas.drawCircle(const Offset(-1.8, -2), 1.65, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_NoseButton oldDelegate) => true;
}

Widget _stage(_Take life, bool night, Rect view, int width) {
  final zoom = width / view.width;
  return Directionality(
    textDirection: TextDirection.ltr,
    child: RepaintBoundary(
      key: const ValueKey('frame'),
      child: ClipRect(
        child: OverflowBox(
          alignment: Alignment.topLeft,
          minWidth: garden.w,
          maxWidth: garden.w,
          minHeight: garden.h,
          maxHeight: garden.h,
          child: Transform(
            transform: Matrix4.diagonal3Values(zoom, zoom, 1)
              ..translateByDouble(-view.left, -view.top, 0, 1),
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(painter: WorldGarden(garden, night)),
                WorldFriends(
                  life: life,
                  config: const RobotConfig(),
                  look: const HazeLook(),
                  night: night,
                ),
                if (life.shot.button) CustomPaint(painter: _NoseButton(life)),
                Positioned.fromRect(
                  rect: Rect.fromCircle(
                    center: life.ball,
                    radius: WorldLife.radius,
                  ),
                  child: WorldBall(life),
                ),
                if (life.carrying) CustomPaint(painter: CarriedTeddy(life)),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _save(ui.Image image, String path) async {
  try {
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    await File(path).writeAsBytes(bytes!.buffer.asUint8List());
  } finally {
    image.dispose();
  }
}

void main() {
  testWidgets('render Haze Bot', (tester) async {
    const dir = String.fromEnvironment('HAZE_STAGE');
    final plan = jsonDecode(File('$dir/plan.json').readAsStringSync()) as Json;
    final episode = Episode(plan['episode']);
    final width = plan['width'] as int;
    final languages = (plan['languages'] as List).cast<String>();
    tester.view.physicalSize = Size(width.toDouble(), width * 16 / 9);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    // Finish decoding before sampling frame zero. The dog and ball widgets
    // otherwise have an asynchronous first paint, especially on a cold run.
    await tester.runAsync(() async {
      for (final name in ['ball', 'bow', 'tail', 'nudge', 'doghead', 'rest']) {
        final loader = SvgAssetLoader('assets/pingo/$name.svg');
        await svg.cache.putIfAbsent(
          loader.cacheKey(null),
          () => loader.loadBytes(null),
        );
      }
      final font = File(plan['font']).readAsBytesSync();
      final loader = FontLoader('Episode')
        ..addFont(Future.value(ByteData.sublistView(font)));
      await loader.load();
      for (final lang in languages) {
        for (final (i, title) in episode.titles.indexed) {
          await _save(
            await paintTitle(title, lang, width),
            '$dir/$lang-$i.png',
          );
        }
      }
    });
    final sounds = [...episode.sounds];
    var frame = 0;
    for (final (index, shot) in episode.shots.indexed) {
      var recording = false;
      final life = _Take(
        shot,
        onCue: (cue, gain, rate) {
          if (recording && shot.contacts) {
            sounds.add({
              'at': frame / fps,
              'clip': cue.name,
              'gain': gain * .65,
              'rate': rate,
            });
          }
        },
      )..play(shot.moment);
      // Park the ball and its shadow off stage unless they have a part.
      if (shot.moment != WorldMoment.fetch) {
        life.ball = Offset(-100, garden.floor);
      }
      // Reset face springs across cuts, then pre-roll the same clock that
      // drives the action. This avoids a one-frame blink on a close-up.
      await tester.pumpWidget(const SizedBox());
      final warm = math.min(shot.start, .5);
      life.advance(shot.start - warm);
      Future<void> paint(double progress, double dt) async {
        await tester.pumpWidget(
          _stage(life, episode.night, shot.view(life, progress), width),
          duration: Duration(microseconds: (dt * 1e6).round()),
        );
      }

      await paint(0, 0);
      final steps = (warm * fps).ceil();
      for (var i = 0; i < steps; i++) {
        life.advance(warm / steps);
        await paint(0, warm / steps);
      }
      final origin = life.bear;
      if (shot.carry != null) life.pickUpBear();
      recording = true;
      for (var i = 0; i < shot.length; i++, frame++) {
        final file = '$dir/$frame.png';
        if (i >= shot.moving) {
          File('$dir/${frame - 1}.png').copySync(file);
          continue;
        }
        if (i > 0) life.advance(shot.step);
        if (shot.carry == null && life.moment != shot.moment) {
          fail('Shot ${index + 1} runs past ${shot.moment.name}');
        }
        final f = i / math.max(1, shot.moving - 1);
        final progress = f * f * (3 - 2 * f);
        if (shot.carry != null) shot.moveTeddy(life, origin, progress);
        await paint(progress, i == 0 ? 0 : shot.step);
        final boundary = tester.renderObject<RenderRepaintBoundary>(
          find.byKey(const ValueKey('frame')),
        );
        await tester.runAsync(
          () async => _save(await boundary.toImage(), file),
        );
      }
      debugPrint(
        'Shot ${index + 1}/${episode.shots.length} · ${shot.moment.name} · $frame frames',
      );
    }
    File('$dir/track.json').writeAsStringSync(
      jsonEncode({'frames': frame, 'fps': fps, 'sounds': sounds}),
    );
  }, timeout: const Timeout(Duration(minutes: 20)));
}
