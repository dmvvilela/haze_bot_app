import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../cubits/robot_face_cubit.dart';
import '../models/feeling_story.dart';
import 'haze_face.dart';

part 'story_art.dart';

/// A short, silent illustration. Only the local face acts out the story.
class StoryScene extends StatelessWidget {
  const StoryScene({
    super.key,
    required this.story,
    required this.face,
    this.action,
    this.thumbnail = false,
  });

  final FeelingStory story;
  final RobotFaceState face;
  final StoryAction? action;
  final bool thumbnail;

  @override
  Widget build(BuildContext context) {
    final still =
        thumbnail ||
        face.config.gentleMotion ||
        MediaQuery.disableAnimationsOf(context);
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: AspectRatio(
          aspectRatio: 360 / 200,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(thumbnail ? 16 : 26),
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: 360,
                height: 200,
                child: TweenAnimationBuilder<double>(
                  key: ValueKey((story, action, still)),
                  tween: Tween(begin: still ? 1.0 : 0.0, end: 1.0),
                  duration: Duration(
                    milliseconds: still
                        ? 0
                        : action == null
                        ? 1550
                        : 950,
                  ),
                  builder: (_, progress, child) => CustomPaint(
                    painter: _ScenePainter(story, action, progress),
                    child: child,
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: 43,
                        top: 56,
                        width: 104,
                        height: 74,
                        child: TickerMode(
                          enabled: !thumbnail,
                          child: RepaintBoundary(
                            child: HazeFace(state: face, framed: false),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter(this.story, this.action, this.progress);
  final FeelingStory story;
  final StoryAction? action;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final art = _Art(canvas);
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
    art.robot(action, t);
    if (story == FeelingStory.wings) art.butterfly(action, t);
  }

  @override
  bool shouldRepaint(_ScenePainter oldDelegate) =>
      oldDelegate.story != story ||
      oldDelegate.action != action ||
      oldDelegate.progress != progress;
}
