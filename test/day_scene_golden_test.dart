import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/models/day_plan.dart';
import 'package:haze_bot_app/models/haze_look.dart';
import 'package:haze_bot_app/widgets/day_scene.dart';

void main() {
  testWidgets('each demonstration has three readable still pictures', (
    tester,
  ) async {
    tester.view.physicalSize = Size(1080, DayTask.values.length * 200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    const key = ValueKey('routines');
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: RepaintBoundary(
            key: key,
            child: Column(
              children: [
                for (final task in DayTask.values)
                  Row(
                    children: [
                      for (final beat in DemoBeat.values)
                        Expanded(
                          child: DayScene(
                            task: task,
                            beat: beat,
                            face: const RobotFaceState(),
                            look: const HazeLook(),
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
      matchesGoldenFile('goldens/routine_scenes.png'),
    );
  });
}
