import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/services/sound_service.dart';
import 'package:haze_bot_app/widgets/teddy.dart';
import 'package:haze_bot_app/widgets/teddy_art.dart';
import 'package:haze_bot_app/widgets/day_scene.dart';

class _Sounds extends SoundService {
  final played = <HazeSound>[];
  @override
  Future<void> cue(HazeSound sound) async => played.add(sound);
}

void main() {
  testWidgets(
    'Teddy waits for a hug, can sit quietly and respects No on the board',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      LocaleSettings.setLocaleSync(AppLocale.en);
      final sounds = _Sounds();
      final robot = RobotFaceCubit(sounds: sounds);
      addTearDown(robot.close);
      await tester.pump();
      robot.setPlaySounds(true);
      robot.enterBoard();
      await tester.pumpWidget(
        TranslationProvider(
          child: MaterialApp(
            home: BlocProvider.value(value: robot, child: const TeddyScreen()),
          ),
        ),
      );
      expect(sounds.played, isEmpty);
      await tester.tap(find.text(t.family.hug));
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));
      expect(tester.widget<TeddyScene>(find.byType(TeddyScene)).hugs, 1);
      expect(sounds.played, [HazeSound.snuggle]);
      await tester.tap(find.text(t.family.quiet));
      await tester.pump();
      await tester.pump(const Duration(minutes: 1));
      expect(find.byType(DayScene), findsOneWidget);
      expect(sounds.played, hasLength(1));
      await tester.tap(find.text(t.family.hug));
      await tester.pump();
      await tester.tap(find.byTooltip(t.board.open));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.text('No'));
      await tester.pump();
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.text(t.family.together), findsOneWidget);
      expect(sounds.played, hasLength(2));
      expect(robot.state.aiMessage, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
