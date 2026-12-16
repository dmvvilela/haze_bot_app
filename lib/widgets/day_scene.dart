import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/board_word.dart';
import '../models/day_plan.dart';
import '../models/haze_look.dart';
import '../models/robot_config.dart';
import 'board_picture.dart';
import 'haze_body.dart';
import 'teddy_art.dart';

part 'day_art.dart';
part 'day_reaction.dart';

/// Each tap moves Haze to one new pose. The child's progress lives in DayPlan
/// and is independent of this short demonstration.
enum DemoBeat { ready, trying, finish }

class DayScene extends StatelessWidget {
  const DayScene({
    super.key,
    required this.task,
    required this.face,
    this.voiceLevel,
    this.unmeteredSpeech,
    required this.look,
    this.beat = DemoBeat.ready,
    this.gesture,
  });

  /// A gesture takes precedence over the task. With neither, Haze rests.
  final DayGesture? gesture;
  final DayTask? task;
  final RobotFaceState face;
  final ValueListenable<double>? voiceLevel;
  final ValueListenable<bool>? unmeteredSpeech;
  final HazeLook look;
  final DemoBeat beat;

  RobotExpression get _expression => switch ((task, beat)) {
    (null, _) => RobotExpression.sleepy,
    (_, DemoBeat.ready) => RobotExpression.happy,
    (DayTask.shoes, DemoBeat.trying) => RobotExpression.confused,
    (DayTask.teeth || DayTask.clothes, DemoBeat.trying) =>
      RobotExpression.surprised,
    (DayTask.breakfast, DemoBeat.trying) => RobotExpression.happy,
    (_, DemoBeat.trying) => RobotExpression.excited,
    (DayTask.teeth || DayTask.bag, _) => RobotExpression.winking,
    _ => RobotExpression.happy,
  };

  @override
  Widget build(BuildContext context) {
    final still =
        face.config.gentleMotion || MediaQuery.disableAnimationsOf(context);
    if (gesture case final move?) {
      return _dayReaction(this, move, still);
    }
    final resting = task == null;
    final target = resting ? 1.0 : beat.index.toDouble();
    final acting = face.copyWith(
      config: face.config.copyWith(expression: _expression),
      reaction: beat == DemoBeat.ready ? face.reaction : null,
    );
    final origin = task == null ? const Offset(85, -4) : const Offset(15, 0);
    return TweenAnimationBuilder<double>(
      // Replay starts with the original objects in place, never in reverse.
      key: ValueKey((task, beat, still)),
      tween: Tween(
        begin: still ? target : math.max(0.0, target - 1),
        end: target,
      ),
      duration: still || (!resting && beat == DemoBeat.ready)
          ? Duration.zero
          : const Duration(milliseconds: 1700),
      builder: (_, frame, _) => HazeStage(
        face: acting,
        headDip: resting ? _nod(frame) : 0,
        voiceLevel: voiceLevel,
        unmeteredSpeech: unmeteredSpeech,
        look: look,
        origin: origin,
        painter: _DayPainter(task, frame, origin),
        foreground: _DayPainter(task, frame, origin, front: true),
      ),
    );
  }
}

class _DayPainter extends CustomPainter {
  const _DayPainter(this.task, this.frame, this.origin, {this.front = false});
  final DayTask? task;
  final double frame;
  final Offset origin;
  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final art = _RoutineArt(canvas, frame);
    if (!front) art.room(task);
    art.at(origin.dx, origin.dy, 0, () {
      switch (task) {
        case DayTask.shoes:
          art.shoes(front);
        case DayTask.teeth:
          art.teeth(front);
        case DayTask.bag:
          art.bag(front);
        case DayTask.clothes:
          art.clothes(front);
        case DayTask.breakfast:
          art.breakfast(front);
        case DayTask.tidy:
          art.tidy(front);
        case null:
          art.rest(front);
      }
    });
  }

  @override
  bool shouldRepaint(_DayPainter oldDelegate) =>
      oldDelegate.task != task ||
      oldDelegate.frame != frame ||
      oldDelegate.origin != origin ||
      oldDelegate.front != front;
}
