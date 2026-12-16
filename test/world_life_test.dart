import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/haze_world.dart';
import 'package:haze_bot_app/models/robot_config.dart';

void main() {
  for (final size in [
    const Size(320, 568),
    const Size(844, 390),
    const Size(1194, 834),
  ]) {
    final layout = WorldLayout(size);

    test('Pingo sends the ball back unprompted at $size', () {
      final life = WorldLife(layout)..advance(2.6);
      expect(life.moment, WorldMoment.fetch);
      expect(life.velocity.dx, greaterThan(0));
      life.advance(.95);
      expect(life.nudge, greaterThan(0));
      expect(life.velocity.dx, lessThan(0));
      life.advance(2.5);
      expect(life.ball.dx, closeTo(layout.start.dx, 19));
      expect(life.velocity, Offset.zero);
      expect(life.ball.dy, layout.floor);
    });

    test(
      'a catch interrupts play, a fling settles and rotation resets at $size',
      () {
        final life = WorldLife(layout)
          ..advance(2.7)
          ..grab()
          ..drag(const Offset(1500, -2500));
        final held = life.ball;
        life.advance(35);
        expect(life.ball, held);
        expect(held.dx, layout.w - WorldLife.radius);
        expect(held.dy, WorldLife.radius);
        life.release(const Offset(-8500, -3300));
        for (var i = 0; i < 120; i++) {
          life.advance(1 / 30);
          expect(
            life.ball.dx,
            inInclusiveRange(WorldLife.radius, layout.w - WorldLife.radius),
          );
          expect(
            life.ball.dy,
            inInclusiveRange(WorldLife.radius, layout.floor),
          );
        }
        expect(life.velocity, Offset.zero);
        life.grab();
        final rotated = WorldLayout(Size(size.height, size.width));
        life.resize(rotated);
        expect(life.held, isFalse);
        expect(life.ball, rotated.start);
      },
    );
  }

  final layout = WorldLayout(const Size(390, 844));
  test('Pingo reaches the tower, knocks it down and wears the top block', () {
    final life = WorldLife(layout)
      ..play(WorldMoment.blocks)
      ..advance(3.1);
    expect(life.block(3), life.tower - const Offset(0, 69));
    life.advance(1.2);
    expect(life.bump, closeTo(1, .01));
    expect(life.expression, RobotExpression.surprised);
    expect(life.dogX, lessThan(layout.dog.dx));
    life.advance(2.7);
    expect(life.dogX, layout.dog.dx);
    expect(life.block(3).dx, closeTo(layout.dog.dx - 30, .01));
    expect(life.expression, RobotExpression.winking);
    life.advance(2.5);
    expect(life.moment, WorldMoment.watch);
  });
  test(
    'still pictures respond to a choice and never advance by themselves',
    () {
      final life = WorldLife(layout, still: true)..advance(100);
      expect(life.time, 0);
      life.play(WorldMoment.hug);
      expect(life.hug, 1);
      expect(life.expression, RobotExpression.love);
      life.play(WorldMoment.fetch);
      expect(life.ball.dx, layout.paw);
      life.play(WorldMoment.fetch);
      expect(life.ball, layout.start);
      life.play(WorldMoment.butterfly);
      expect(life.landing, 1);
      life.advance(1000);
      expect(life.expression, RobotExpression.surprised);
    },
  );

  test('the ambient sequence leaves space and respects never sleep', () {
    for (final awake in [true, false]) {
      final life = WorldLife(layout, neverSleep: awake);
      final seen = <WorldMoment>{};
      for (var i = 0; i < 120; i++) {
        life.advance(1);
        seen.add(life.moment);
      }
      expect(
        seen,
        WorldMoment.values.where((m) => !awake || m != WorldMoment.nap).toSet(),
      );
    }
  });
}
