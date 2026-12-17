import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/models/haze_world.dart';

import '../tool/render_episode.dart' show musicBreaks;
import '../tool/shorts/episode.dart';

void main() {
  test('music breaks must fit the cut and are optional for older scripts', () {
    expect(musicBreaks({}, 16), isEmpty);
    expect(
      musicBreaks({
        'musicBreaks': [
          [4.52, 5.7],
        ],
      }, 16),
      isNotEmpty,
    );
    for (final invalid in [
      [-1, 2],
      [2, 2],
      [4, 3],
      [1, 17],
      [1],
      ['1', 2],
    ]) {
      expect(
        () => musicBreaks({
          'musicBreaks': [invalid],
        }, 16),
        throwsFormatException,
      );
    }
  });

  test(
    'the Teddy cut has two languages, four live footsteps and 15 seconds',
    () {
      final data = File(
        'tool/episodes/Haze-Bot-02-The-Great-Teddy-Robbery.json',
      ).readAsStringSync();
      final episode = Episode(jsonDecode(data));
      expect(episode.length, 15 * fps);
      expect(episode.titles.last['style'], 'brand');
      expect(episode.titles.last['out'], 15);
      final steps = <int>[];
      var offset = 0;
      for (final shot in episode.shots) {
        var recording = false;
        var i = 0;
        final life =
            WorldLife(
                garden,
                onCue: (cue, _, _) {
                  if (recording && shot.contacts && cue == WorldCue.step) {
                    steps.add(offset + i);
                  }
                },
              )
              ..play(shot.moment)
              ..advance(shot.start);
        recording = true;
        if (shot.carry != null) life.pickUpBear();
        for (i = 1; i < shot.moving; i++) {
          life.advance(shot.step);
          if (!life.carrying) expect(life.moment, shot.moment);
        }
        offset += shot.length;
      }
      expect(steps, hasLength(4));
      expect(steps, everyElement(inInclusiveRange(frames(4.8), frames(6.2))));
    },
  );

  const chase = {
    'action': 'chase',
    'seconds': 1.5,
    'from': 2,
    'to': 3,
    'hold': .5,
    'camera': [0, 0, 245],
    'follow': 'bear',
  };

  test('camera tracks Teddy across a cut and stays on the garden', () {
    final shot = Shot(chase);
    expect(shot.length, 45);
    expect(shot.moving, 30);
    expect(shot.start + (shot.moving - 1) * shot.step, closeTo(3, 1e-6));
    final life = WorldLife(garden)
      ..play(shot.moment)
      ..advance(shot.start);
    for (var i = 0; i < shot.moving; i++) {
      final rect = shot.view(life, i / shot.moving);
      expect(rect.width / rect.height, closeTo(9 / 16, 1e-6));
      expect(rect.left, greaterThanOrEqualTo(0));
      expect(rect.right, lessThanOrEqualTo(garden.w));
      expect(rect.bottom, lessThanOrEqualTo(garden.h));
      expect(rect.contains(life.bear), isTrue);
      life.advance(shot.step);
    }
  });

  test('the staged drag uses the same drop as a child playing', () {
    final shot = Shot({
      'action': 'ride',
      'carryTo': 'pingo',
      'seconds': 1,
      'camera': [0, 0, 160],
    });
    final life = WorldLife(garden)
      ..play(shot.moment)
      ..advance(2.2)
      ..pickUpBear();
    final start = life.bear;
    shot.moveTeddy(life, start, 0);
    expect(life.bear, start);
    shot.moveTeddy(life, start, .5);
    expect(life.bear.dy, lessThan(Offset.lerp(start, garden.dog, .5)!.dy));
    shot.moveTeddy(life, start, 1);
    life.putDownBear();
    expect(life.moment, WorldMoment.chase);
  });

  test(
    'catch bad timing, framing and missing translations before rendering',
    () {
      for (final shot in [
        {...chase, 'hold': 1.5},
        {...chase, 'to': 1},
        {
          ...chase,
          'camera': [100, 250, 400],
        },
      ]) {
        expect(() => Shot(shot), throwsFormatException);
      }
      for (final title in [
        {'in': .1, 'out': 1.5, 'en': 'Hey!'},
        {'in': 1, 'out': 2, 'style': 'brand'},
      ]) {
        expect(
          () => Episode({
            'shots': [chase],
            'titles': [title],
          }),
          throwsFormatException,
        );
      }
    },
  );
}
