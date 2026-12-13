import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/feeling_story.dart';
import 'board_picture.dart';
import 'haze_body.dart';

part 'story_art.dart';

/// A short, silent illustration. Only the local face acts out the story.
class StoryScene extends StatelessWidget {
  const StoryScene({
    super.key,
    required this.story,
    required this.face,
    this.feeling,
    this.action,
    this.thumbnail = false,
  });

  final FeelingStory story;
  final RobotFaceState face;
  final StoryFeeling? feeling;
  final StoryAction? action;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    final still =
        thumbnail ||
        // The action choices follow the event. Keep the blocks on the floor.
        (feeling != null && action == null) ||
        face.config.gentleMotion ||
        MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      key: ValueKey((story, action, still)),
      tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
      duration: Duration(
        milliseconds: still
            ? 0
            : action == null
            ? 1550
            : 950,
      ),
      builder: (_, progress, _) => HazeStage(
        face: face,
        thumbnail: thumbnail,
        painter: _ScenePainter(
          story,
          action,
          progress,
          feeling == StoryFeeling.both && action == null,
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.story, this.action, this.progress, this.mixed);
  final FeelingStory story;
  final StoryAction? action;
  final double progress;
  final bool mixed;

  @override
  void paint(Canvas canvas, Size size) {
    final art = HazeBody(canvas);
    final t = Curves.easeInOut.transform(progress);
    switch (story) {
      case FeelingStory.blocks:
        art.playroom();
        art.blocks(action, progress);
      case FeelingStory.drum:
        if (action == StoryAction.meadow) {
          art.garden();
        } else {
          art.stage();
          art.drum(t, muted: action == StoryAction.earmuffs);
        }
      case FeelingStory.wings:
        art.garden();
    }
    final reach = action == StoryAction.close ? t : 0.0;
    art.robot(
      right: Offset(141 + 26 * reach, 144 - 18 * reach),
      rightTurn: -.43 + reach,
      cushion: action == StoryAction.rest ? t : null,
      earmuffs: action == StoryAction.earmuffs ? t : null,
    );
    if (story == FeelingStory.wings) art.butterfly(action, t);
    if (mixed) {
      art.dot(127, 43, 3, cream);
      art.dot(135, 38, 5, cream);
      art.box(139, 5, 72, 40, 20, cream);
      art.box(142, 8, 66, 34, 17, ink);
      final pictures = story.feelings.keys.map((f) => f.picture).nonNulls;
      for (final (index, picture) in pictures.indexed) {
        art.at(145.0 + index * 30, 10, 0, () {
          BoardPicture(picture).paint(canvas, const Size.square(30));
        });
      }
    }
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) =>
      oldDelegate.story != story ||
      oldDelegate.action != action ||
      oldDelegate.mixed != mixed ||
      oldDelegate.progress != progress;
}
