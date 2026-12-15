import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../models/pingo_story.dart';

/// Coordinates match the 760 × 345 illustration. A pause samples the actual
/// position, even halfway through a roll. Only a restart resets the ball.
class PingoBeat {
  const PingoBeat([this.choice, this.from = 330]);
  final PingoChoice? choice;
  final double from;
  PingoPage get page => choice?.next ?? PingoPage.meeting;
  bool get nudge => choice == PingoChoice.watch || choice == PingoChoice.roll;
  double get contact => choice == PingoChoice.watch ? .3 : .49;

  double ballX(double t) {
    double roll(double a, double b, double progress) =>
        a + (b - a) * Curves.easeOut.transform(progress.clamp(0, 1));
    if (nudge) {
      final paw = choice == PingoChoice.watch ? from : 354.0;
      if (t < contact) return roll(from, paw, t / contact);
      return roll(paw, 251, (t - contact) / (1 - contact));
    }
    return choice == PingoChoice.again ? roll(from, 320, t * 2) : from;
  }
}

class PingoScene extends StatelessWidget {
  const PingoScene({
    super.key,
    this.beat = const PingoBeat(),
    this.progress = 1,
  });

  final PingoBeat beat;
  final double progress;

  static Widget _art(String name) =>
      SvgPicture.asset('assets/pingo/$name.svg', excludeFromSemantics: true);

  static Widget ball(double size) =>
      SizedBox.square(dimension: size, child: _art('ball'));

  @override
  Widget build(BuildContext context) {
    final page = beat.page;
    final t = progress;
    final x = beat.ballX(t);
    final still = page.pose == PingoPose.rest;
    final delight = page == PingoPage.invite || page == PingoPage.toss;
    final back = page == PingoPage.room || page == PingoPage.end;
    final settle = Curves.easeOut.transform((t * 2).clamp(0, 1));
    final bounce = still ? 0.0 : math.sin(math.pi * (t * 2).clamp(0, 1));
    final wag = math.sin(8 * math.pi * t) * math.sin(math.pi * t);
    final reach = beat.nudge
        ? (1 - ((t - beat.contact).abs() / .21)).clamp(0.0, 1.0)
        : 0.0;
    final angle = (.12 + .14 * wag) * math.sin(math.pi * t);
    return ExcludeSemantics(
      child: AspectRatio(
        aspectRatio: 760 / 345,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: FittedBox(
            child: SizedBox(
              width: 760,
              height: 345,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _art('park'),
                  Transform.translate(
                    offset: Offset(back ? -30 * settle : 0, -8 * bounce),
                    child: _art(
                      still
                          ? 'haze_calm'
                          : delight
                          ? 'haze_delighted'
                          : 'haze_curious',
                    ),
                  ),
                  if (page.pose == PingoPose.bow) ...[
                    Transform.rotate(
                      alignment: Alignment.topLeft,
                      origin: const Offset(581, 172),
                      angle: angle,
                      child: _art('tail'),
                    ),
                    _art('bow'),
                    Transform.translate(
                      offset: Offset(-26 * reach, reach),
                      child: _art('nudge'),
                    ),
                    Transform.translate(
                      offset: Offset(-9 * reach, 10 * reach),
                      child: Transform.rotate(
                        alignment: Alignment.topLeft,
                        origin: const Offset(469, 210),
                        angle: -.085 * reach,
                        child: _art('doghead'),
                      ),
                    ),
                  ] else
                    Transform.translate(
                      offset: still
                          ? Offset(0, -8 * (1 - settle))
                          : Offset(-48 * (1 - settle), 0),
                      child: _art(page.pose.name),
                    ),
                  Positioned(
                    left: x - 27,
                    top: 298,
                    width: 54,
                    height: 11,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: const Color(0x44266e60),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  Positioned(
                    left: x - 24,
                    top: 257,
                    child: Transform.rotate(
                      angle: (x - 330) / 24,
                      child: ball(48),
                    ),
                  ),
                  if (still) const ColoredBox(color: Color(0x2bffc16e)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
