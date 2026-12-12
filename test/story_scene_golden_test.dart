import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/models/feeling_story.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/widgets/story_scene.dart';

void main() {
  testWidgets('openings and both endings read with motion disabled', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = ValueKey('stories');
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: Column(
              children: [
                for (final story in FeelingStory.values)
                  Row(
                    children: [
                      for (final action in [null, ...story.actions])
                        Expanded(
                          child: StoryScene(
                            story: story,
                            face: RobotFaceState(
                              config: RobotConfig(
                                expression:
                                    action?.expression ?? story.expression,
                              ),
                            ),
                            action: action,
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('goldens/story_scenes.png'),
    );
  });
}
