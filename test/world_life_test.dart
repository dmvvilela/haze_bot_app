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

    test('the cast clears Pingo at $size', () {
      final life = WorldLife(layout)..play(WorldMoment.fishing);
      for (int i = 0; i < 150; i++) {
        life.advance(1 / 30);
        expect(life.tip.dx, lessThanOrEqualTo(life.dogX - 79.99));
        expect(life.bobber.dx, lessThan(life.dogX - 70));
        expect((life.tip - life.grip).distance, closeTo(111 * life.rod, .01));
      }
    });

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
  test(
    'watching stays silent, tapping lines up with the first block and the fall',
    () {
      final cues = <(WorldCue, double)>[];
      final life = WorldLife(
        layout,
        onCue: (cue, _, rate) => cues.add((cue, rate)),
      );
      life.advance(180);
      expect(cues, isEmpty);
      life.play(WorldMoment.blocks);
      life.advance(.71);
      expect(cues, isEmpty);
      life.advance(.02);
      expect(cues, [(WorldCue.wood, 1.0)]);
      life.advance(3.9);
      expect(cues.map((c) => c.$2), [1, 1.25, 1.5, 1.875]);
      life.advance(.05);
      expect(cues.last.$1, WorldCue.tumble);
      life.play(WorldMoment.duck);
      life.advance(.39);
      expect(cues.last.$1, WorldCue.splash);
      life.play(WorldMoment.butterfly);
      life.advance(1.2);
      life.play(WorldMoment.hug);
      life.advance(20);
      expect(cues, hasLength(6));
    },
  );

  test('Teddy waits for a drop, rides the swing, then Pingo returns him', () {
    final sounds = <WorldCue>[];
    final life = WorldLife(layout, onCue: (cue, _, _) => sounds.add(cue))
      ..pickUpBear()
      ..moveBear(layout.swing - layout.teddy)
      ..advance(90);
    expect(life.bear, layout.swing);
    expect(life.gaze, isNotNull);
    expect(sounds, isEmpty);
    life.putDownBear();
    expect(life.bear, layout.swing);
    life.advance(2.7);
    expect((life.bear - life.seat).distance, closeTo(29, .01));
    expect(life.seat.dx, isNot(closeTo(layout.swing.dx, 1)));
    expect(sounds, [WorldCue.wood]);
    life.pickUpBear();
    life.moveBear(layout.dog - life.bear);
    life.putDownBear();
    life.advance(3.1);
    expect(life.dogX, lessThan(layout.feet.dx));
    expect(life.bear.dx, lessThan(life.dogX));
    expect(life.expression, RobotExpression.angry);
    life.advance(3);
    expect(life.hug, 1);
    expect(life.bear.dx, closeTo(life.feet.dx - 33, .01));
    expect(life.expression, RobotExpression.love);
    life.advance(3.1);
    expect(life.bear, layout.teddy);
    expect(life.dogX, layout.dog.dx);
    expect(sounds, [
      WorldCue.wood,
      WorldCue.paw,
      ...List.filled(4, WorldCue.step),
    ]);
  });

  test(
    'a missed drop, cancellation or rotation stays quiet and releases Teddy',
    () {
      final sounds = <WorldCue>[];
      final life = WorldLife(layout, onCue: (cue, _, _) => sounds.add(cue))
        ..pickUpBear()
        ..moveBear(const Offset(-10000, -10000));
      expect(life.bear, const Offset(33, 42));
      life.putDownBear();
      life.advance(.6);
      expect(life.bear, layout.teddy);
      life.pickUpBear();
      life.moveBear(layout.swing - life.bear);
      life.putDownBear(cancel: true);
      life.advance(1);
      expect(life.bear, layout.teddy);
      life.pickUpBear();
      life.grab();
      expect(life.held, isFalse);
      life.resize(WorldLayout(const Size(844, 390)));
      expect(life.carrying, isFalse);
      expect(life.bear, life.layout.teddy);
      expect(sounds, isEmpty);
    },
  );

  test('a paw return and softer bounces follow real contact', () {
    final events = <(WorldCue, double)>[];
    final life = WorldLife(
      layout,
      onCue: (cue, gain, _) => events.add((cue, gain)),
    );
    life.play(WorldMoment.fetch);
    life.advance(.3);
    expect(events, isEmpty);
    life.advance(2.5);
    expect(events.first.$1, WorldCue.paw);
    expect(events.last.$1, WorldCue.bounce);
    expect(events.last.$2, lessThan(1));
    events.clear();
    life.grab();
    life.drag(const Offset(0, -280));
    life.advance(6);
    expect(events, isEmpty);
    life.release(Offset.zero);
    life.advance(4);
    expect(events.first.$2, greaterThan(events.last.$2));
    expect(events.length, lessThanOrEqualTo(4));
  });

  test('a reduced motion choice has one cue and no delayed hits', () {
    final events = <WorldCue>[];
    final life = WorldLife(
      layout,
      still: true,
      onCue: (cue, _, _) => events.add(cue),
    );
    for (final moment in [
      WorldMoment.blocks,
      WorldMoment.duck,
      WorldMoment.butterfly,
      WorldMoment.fetch,
    ]) {
      life.play(moment);
      life.advance(16);
    }
    expect(events, [
      WorldCue.wood,
      WorldCue.splash,
      WorldCue.wings,
      WorldCue.paw,
    ]);
  });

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
    // Head art starts near y=147 in the puppy SVG, paws at y=294.
    final crown = layout.dog.dy - (294 - 147) * .49;
    expect(life.block(3).dy + 12, inInclusiveRange(crown, crown + 2));
    expect(life.expression, RobotExpression.winking);
    life.advance(2.5);
    expect(life.dogX, lessThan(layout.dog.dx));
    expect(life.block(3).dx, closeTo(life.dogX - 30 - 9 * life.bump, .01));
    life.advance(1.1);
    for (int i = 0; i < 4; i++) {
      expect(life.block(i), life.tower - Offset(0, i * 23.0));
    }
    expect(life.expression, RobotExpression.excited);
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

  test('the butterfly lands on Haze, escapes a sneeze and flutters home', () {
    final sounds = <WorldCue>[];
    final life = WorldLife(layout, onCue: (cue, _, _) => sounds.add(cue))
      ..play(WorldMoment.butterfly)
      ..advance(2.5);
    expect((life.butterfly - life.face).distance, lessThan(10));
    expect(sounds, [WorldCue.wings]);
    life.advance(1.05);
    expect(life.inhale, greaterThan(.9));
    life.advance(.23);
    expect(life.sneeze, greaterThan(.9));
    expect(sounds, [WorldCue.wings, WorldCue.wings]);
    life.advance(.55);
    expect(life.butterfly.dy, lessThan(life.face.dy - 80));
    life.advance(2.45);
    expect((life.butterfly - layout.flower).distance, lessThan(60));
  });

  test('Haze settles with Pingo on his feet and both get up on their own', () {
    final life = WorldLife(layout)
      ..play(WorldMoment.nap)
      ..advance(3);
    expect(life.asleep, isTrue);
    expect(life.dogX, closeTo(life.feet.dx, 10));
    expect(life.wiggle, greaterThan(0));
    life.advance(4);
    expect(life.expression, RobotExpression.sleepy);
    life.advance(7.1);
    expect(life.resting, isFalse);
    expect(life.dogX, layout.dog.dx);
    expect(life.moment, WorldMoment.watch);
  });

  test('a tug brings up a boot, then a frog peeks out, unless interrupted', () {
    final sounds = <WorldCue>[];
    final life = WorldLife(layout, onCue: (cue, _, _) => sounds.add(cue))
      ..play(WorldMoment.fishing)
      ..advance(1.7);
    expect((life.bobber - life.water).distance, lessThan(3));
    expect(life.boot, 0);
    expect(sounds, [WorldCue.splash]);
    life.advance(3.6);
    expect(life.bobber.dy, lessThan(layout.lawn));
    expect(life.boot, 1);
    expect(life.frog, 0);
    expect(life.expression, RobotExpression.confused);
    life.advance(1.4);
    expect(life.frog, 1);
    expect(sounds, [WorldCue.splash, WorldCue.splash, WorldCue.bounce]);
    life.play(WorldMoment.fishing);
    life.advance(.8);
    life.pickUpBear();
    life.advance(60);
    expect(sounds, hasLength(3));
    expect(life.rod, 0);
  });

  test('the new choices each show a complete still picture', () {
    final sounds = <WorldCue>[];
    final life = WorldLife(
      layout,
      still: true,
      onCue: (cue, _, _) => sounds.add(cue),
    );
    life.play(WorldMoment.ride);
    expect(life.bear, layout.swing - const Offset(0, 29));
    life.play(WorldMoment.chase);
    expect((life.bear - layout.dog).distance, lessThan(80));
    life.play(WorldMoment.nap);
    expect(life.asleep, isTrue);
    life.play(WorldMoment.fishing);
    life.advance(120);
    expect(life.frog, 1);
    expect(sounds, [WorldCue.wood, WorldCue.paw, WorldCue.splash]);
    expect(life.time, 0);
  });

  test('the ambient sequence leaves space and respects never sleep', () {
    for (final awake in [true, false]) {
      final life = WorldLife(layout, neverSleep: awake);
      final seen = <WorldMoment>{};
      for (var i = 0; i < 165; i++) {
        final previous = life.moment;
        life.advance(1);
        if (life.moment != WorldMoment.watch && previous != life.moment) {
          expect(previous, WorldMoment.watch);
          if (seen.length < WorldMoment.values.length - (awake ? 1 : 0)) {
            expect(seen.contains(life.moment), isFalse);
          }
        }
        seen.add(life.moment);
      }
      expect(
        seen,
        WorldMoment.values.where((m) => !awake || m != WorldMoment.nap).toSet(),
      );
    }
  });
}
