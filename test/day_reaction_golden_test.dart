import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/models/board_word.dart';
import 'package:haze_bot_app/models/haze_look.dart';
import 'package:haze_bot_app/widgets/day_scene.dart';
import 'package:haze_bot_app/widgets/haze_body.dart';

void main() {
  testWidgets(
    'every check-in, not sure, a win and a break have distinct still poses',
    (tester) async {
      tester.view.physicalSize = const Size(1080, 600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const key = ValueKey('reactions');
      final poses = <(DayGesture?, HazeReaction)>[
        for (final word in BoardWord.values.where(
          (w) => w.group == BoardGroup.feelings,
        ))
          (DayGesture.forFeeling(word), word.reaction),
        (DayGesture.wonder, HazeReaction.curious),
        (DayGesture.dance, HazeReaction.proud),
        (null, HazeReaction.peaceful),
      ];
      expect(poses.map((e) => e.$1).toSet(), hasLength(9));
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: RepaintBoundary(
              key: key,
              child: Wrap(
                children: [
                  for (final (gesture, reaction) in poses)
                    SizedBox(
                      width: 360,
                      height: 200,
                      child: DayScene(
                        task: null,
                        gesture: gesture,
                        face: RobotFaceState(reaction: reaction),
                        look: const HazeLook(),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 120));
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('goldens/day_reactions.png'),
      );
    },
  );

  testWidgets(
    'a stretch yawns once, then settles, and gentle motion skips the yawn',
    (tester) async {
      Future<void> show(bool gentle) => tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: DayScene(
              task: null,
              gesture: DayGesture.stretch,
              face: const RobotFaceState(
                reaction: HazeReaction.peaceful,
              ).copyWith.config(gentleMotion: gentle),
              look: const HazeLook(),
            ),
          ),
        ),
      );
      HazeStage stage() => tester.widget<HazeStage>(find.byType(HazeStage));
      await show(false);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(stage().yawning, isTrue);
      await tester.pump(const Duration(seconds: 3));
      expect(stage().yawning, isFalse);
      final tilt = stage().headTilt;
      await show(true);
      await tester.pump(const Duration(milliseconds: 1100));
      expect(stage().yawning, isFalse);
      expect(stage().headTilt, tilt);
    },
  );
}
