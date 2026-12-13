import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import '../test/adult_helper.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:haze_bot_app/cubits/robot_face_cubit.dart';
import 'package:haze_bot_app/i18n/strings.g.dart';
import 'package:haze_bot_app/main.dart';
import 'package:haze_bot_app/models/feeling_story.dart';
import 'package:haze_bot_app/services/sound_service.dart';

/// Run on a fresh iPad simulator with test_driver/integration_test.dart.
/// Screenshots are local and never include saved family cards.
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('iPad handoff, Teddy, words, check-in and stories', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    LocaleSettings.setLocaleSync(AppLocale.en);
    final cuePlayer = AudioPlayer();
    final robot = RobotFaceCubit(sounds: SoundService(cuePlayer: cuePlayer));
    var completed = 0;
    final subscription = cuePlayer.onPlayerComplete.listen((_) => completed++);
    addTearDown(subscription.cancel);
    addTearDown(robot.close);
    await tester.pumpWidget(
      TranslationProvider(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          home: BlocProvider.value(
            value: robot,
            child: const RobotFaceScreen(),
          ),
        ),
      ),
    );

    Future<void> settle([int frames = 9]) async {
      for (var i = 0; i < frames; i++) {
        await tester.pump(const Duration(milliseconds: 80));
      }
    }

    Future<void> shot(String name) async {
      final size = tester.view.physicalSize;
      final orientation = size.width > size.height ? 'landscape' : 'portrait';
      await binding.takeScreenshot('build/kids-preview/$orientation/$name');
    }

    Future<void> tap(Finder finder) async {
      await tester.ensureVisible(finder);
      await tester.tap(finder);
      await settle();
    }

    Future<void> back() async {
      await tester.pageBack();
      await settle();
    }

    await settle(18);
    await tap(find.text(t.family.kids));
    expect(find.text(t.family.touch), findsNothing);
    await shot('setup');
    await tap(find.text(t.family.soft));
    expect(robot.state.config.playSounds, isTrue);
    await settle();
    expect(completed, 1, reason: 'The sound preview should play once');
    await tap(find.text(t.family.start));
    expect(await WakelockPlus.enabled, isTrue);
    await shot('home');
    await settle(12);
    await tap(find.text(t.family.teddy));
    await settle(12);
    await tap(find.text(t.family.hug));
    await settle(12);
    await shot('hug');
    expect(completed, 2, reason: 'Teddy should play one short sound');
    await tap(find.text(t.family.quiet));
    await shot('quiet');
    await settle(14);
    await back();

    await tap(find.text(t.board.open));
    await tap(find.text('Happy'));
    await shot('words');
    await tap(find.text(t.board.mine));
    expect(find.text(t.family.empty), findsOneWidget);
    expect(find.text(t.cards.add), findsNothing);
    await back();
    await tap(find.text(t.day.title));
    expect(find.byTooltip(t.day.family), findsNothing);
    expect(find.text(t.day.skip), findsOneWidget);
    await shot('day');
    expect(completed, 2, reason: 'Quiet, the board and check-in stay silent');
    await back();
    await tap(find.text(t.stories.title));
    expect(find.text(t.game.play), findsNothing);
    await shot('shelf');
    await tap(find.text(FeelingStory.blocks.title.text('en-US')));
    await shot('story');
    await tap(find.byTooltip(t.stories.previous));
    await back();
    await tester.longPress(find.text(t.family.adults));
    await settle();
    await solveGate(tester);
    await tap(find.text(t.family.exit));
    expect(await WakelockPlus.enabled, isFalse);
    expect(find.text(t.family.kids), findsOneWidget);
  });
}
