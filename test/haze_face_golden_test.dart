import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/aurea/haze_turn.dart';
import 'package:haze_bot_app/models/robot_config.dart';
import 'package:haze_bot_app/widgets/haze_face.dart';

// Renders the Haze V3 face in every expression/state to golden PNGs so the
// design can be reviewed visually. Regenerate with:
//   flutter test --update-goldens test/haze_face_golden_test.dart

const _faceKey = Key('face');

Widget _host(RobotFaceState state) => MaterialApp(
  debugShowCheckedModeBanner: false,
  home: Scaffold(
    backgroundColor: const Color(0xFF17191D),
    body: Center(
      child: RepaintBoundary(
        key: _faceKey,
        child: SizedBox(width: 640, height: 768, child: HazeFace(state: state)),
      ),
    ),
  ),
);

// Advance in small frames so the pose spring settles naturally; stay under
// the first gaze saccade (t = 1.6s) to keep goldens deterministic.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 14; i++) {
    await tester.pump(const Duration(milliseconds: 90));
  }
}

void main() {
  testWidgets('Haze shows distinct reactions in chat with gentle motion', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1050);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final states = [
      const RobotFaceState(isLoadingAI: true),
      for (final reaction in HazeReaction.values)
        RobotFaceState(reaction: reaction),
    ];
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: _faceKey,
          child: ColoredBox(
            color: const Color(0xff0a1018),
            child: Wrap(
              children: [
                for (final state in states)
                  SizedBox(
                    width: 360,
                    height: 350,
                    child: HazeFace(
                      framed: false,
                      state: state.copyWith(
                        config: const RobotConfig(gentleMotion: true),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 30));
    await expectLater(
      find.byKey(_faceKey),
      matchesGoldenFile('goldens/haze_reactions.png'),
    );
  });

  for (final expression in RobotExpression.values) {
    testWidgets('haze face — ${expression.name}', (tester) async {
      tester.view.physicalSize = const Size(900, 1100);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _host(RobotFaceState(config: RobotConfig(expression: expression))),
      );
      await _settle(tester);
      await expectLater(
        find.byKey(_faceKey),
        matchesGoldenFile('goldens/haze_${expression.name}.png'),
      );
    });
  }

  testWidgets('haze face — talking', (tester) async {
    tester.view.physicalSize = const Size(900, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(const RobotFaceState(config: RobotConfig(), isSpeaking: true)),
    );
    await _settle(tester);
    await expectLater(
      find.byKey(_faceKey),
      matchesGoldenFile('goldens/haze_talking.png'),
    );
  });

  testWidgets('haze face — light theme', (tester) async {
    tester.view.physicalSize = const Size(900, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          backgroundColor: const Color(0xFFF5F5F5),
          body: Center(
            child: RepaintBoundary(
              key: _faceKey,
              child: SizedBox(
                width: 640,
                height: 768,
                child: HazeFace(
                  state: RobotFaceState(
                    config: RobotConfig(isDarkTheme: false),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
    await expectLater(
      find.byKey(_faceKey),
      matchesGoldenFile('goldens/haze_light_theme.png'),
    );
  });

  testWidgets('haze face — thinking', (tester) async {
    tester.view.physicalSize = const Size(900, 1100);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      _host(const RobotFaceState(config: RobotConfig(), isLoadingAI: true)),
    );
    await _settle(tester);
    await expectLater(
      find.byKey(_faceKey),
      matchesGoldenFile('goldens/haze_thinking.png'),
    );
  });
}
